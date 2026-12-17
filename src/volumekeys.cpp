#include "volumekeys.h"

#include <QDebug>
#include <QDir>
#include <QFile>
#include <QSocketNotifier>

#include <cerrno>
#include <fcntl.h>
#include <linux/input.h>
#include <sys/ioctl.h>
#include <unistd.h>

static bool hasKey(const unsigned char* keys, int key)
{
    return keys[key / 8] & (1 << (key % 8));
}

VolumeKeys::VolumeKeys(QObject* parent)
    : QObject(parent)
{
    const QDir inputDir("/dev/input");
    const QStringList names = inputDir.entryList({ "event*" }, QDir::System);
    for (const QString& name : names) {
        const int fd = open(QFile::encodeName(inputDir.filePath(name)).constData(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
        if (fd < 0) {
            qWarning() << "Can't read" << name << qt_error_string(errno);
            continue;
        }
        unsigned char keys[KEY_MAX / 8 + 1] = { 0 };
        if (ioctl(fd, EVIOCGBIT(EV_KEY, sizeof(keys)), keys) >= 0
            && (hasKey(keys, KEY_VOLUMEUP) || hasKey(keys, KEY_VOLUMEDOWN))) {
            watch(fd);
        } else {
            close(fd);
        }
    }
}

VolumeKeys::~VolumeKeys()
{
    // The notifiers must not outlive their file descriptors
    qDeleteAll(findChildren<QSocketNotifier*>());
    for (int fd : std::as_const(m_fds)) {
        close(fd);
    }
}

bool VolumeKeys::available() const
{
    return !m_fds.isEmpty();
}

void VolumeKeys::watch(int fd)
{
    m_fds.append(fd);
    QSocketNotifier* notifier = new QSocketNotifier(fd, QSocketNotifier::Read, this);
    connect(notifier, &QSocketNotifier::activated, this, [this, notifier]() { readEvents(notifier); });
}

void VolumeKeys::readEvents(QSocketNotifier* notifier)
{
    input_event event;
    ssize_t size;
    while ((size = read(notifier->socket(), &event, sizeof(event))) == sizeof(event)) {
        // 1 is a press, 0 a release, 2 a repeat
        if (event.type != EV_KEY || event.value != 1) {
            continue;
        }
        if (event.code == KEY_VOLUMEUP) {
            emit upPressed();
        } else if (event.code == KEY_VOLUMEDOWN) {
            emit downPressed();
        }
    }
    // The device is gone: without this the notifier would fire again and again
    if (size == 0 || (size < 0 && errno != EAGAIN && errno != EINTR)) {
        notifier->setEnabled(false);
    }
}
