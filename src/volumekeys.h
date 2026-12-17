#ifndef VOLUMEKEYS_H
#define VOLUMEKEYS_H

#include <QList>
#include <QObject>

class QSocketNotifier;

// Reads the volume buttons directly from the kernel (evdev), before lipstick and resourced see them
class VolumeKeys : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool available READ available CONSTANT)

public:
    explicit VolumeKeys(QObject* parent = nullptr);
    ~VolumeKeys() override;

    // True if an input device with volume buttons can be read
    bool available() const;

    // Reads input events from the open, non-blocking file descriptor and takes ownership of it
    void watch(int fd);

signals:
    void upPressed();
    void downPressed();

private:
    void readEvents(QSocketNotifier* notifier);

    QList<int> m_fds;
};

#endif
