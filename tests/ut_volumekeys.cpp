#include <QSignalSpy>
#include <QTest>

#include <fcntl.h>
#include <linux/input.h>
#include <unistd.h>

#include "volumekeys.h"

class Ut_VolumeKeys : public QObject {
    Q_OBJECT

private slots:
    void init();
    void cleanup();
    void reportsPressesOnly();
    void stopsWhenDeviceIsGone();

private:
    void sendKey(int code, int value);

    int m_writeEnd = -1;
    VolumeKeys* m_keys = nullptr;
};

void Ut_VolumeKeys::init()
{
    // A pipe takes the place of the input device
    int fds[2];
    QCOMPARE(pipe2(fds, O_NONBLOCK | O_CLOEXEC), 0);
    m_writeEnd = fds[1];
    m_keys = new VolumeKeys;
    m_keys->watch(fds[0]);
}

void Ut_VolumeKeys::cleanup()
{
    delete m_keys;
    if (m_writeEnd >= 0) {
        close(m_writeEnd);
    }
}

void Ut_VolumeKeys::sendKey(int code, int value)
{
    input_event event = input_event();
    event.type = EV_KEY;
    event.code = code;
    event.value = value;
    QCOMPARE(write(m_writeEnd, &event, sizeof(event)), ssize_t(sizeof(event)));
}

void Ut_VolumeKeys::reportsPressesOnly()
{
    QVERIFY(m_keys->available());
    QSignalSpy up(m_keys, &VolumeKeys::upPressed);
    QSignalSpy down(m_keys, &VolumeKeys::downPressed);
    sendKey(KEY_VOLUMEUP, 1);
    sendKey(KEY_VOLUMEUP, 2);
    sendKey(KEY_VOLUMEUP, 0);
    sendKey(KEY_POWER, 1);
    sendKey(KEY_VOLUMEDOWN, 1);
    QTRY_COMPARE(down.count(), 1);
    QCOMPARE(up.count(), 1);
}

void Ut_VolumeKeys::stopsWhenDeviceIsGone()
{
    QSignalSpy up(m_keys, &VolumeKeys::upPressed);
    close(m_writeEnd);
    m_writeEnd = -1;
    QTest::qWait(50);
    QCOMPARE(up.count(), 0);
}

QTEST_GUILESS_MAIN(Ut_VolumeKeys)
#include "ut_volumekeys.moc"
