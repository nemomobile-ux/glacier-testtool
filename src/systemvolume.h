#ifndef SYSTEMVOLUME_H
#define SYSTEMVOLUME_H

#include <QObject>

#include <pulse/context.h>
#include <pulse/glib-mainloop.h>
#include <pulse/introspect.h>
#include <pulse/subscribe.h>

// The volume of the default output of PulseAudio, the one that lipstick changes
class SystemVolume : public QObject {
    Q_OBJECT
    // In percent, -1 without a connection
    Q_PROPERTY(int volume READ volume NOTIFY volumeChanged)

public:
    explicit SystemVolume(QObject* parent = nullptr);
    ~SystemVolume() override;

    int volume() const;

signals:
    void volumeChanged();

private:
    static void stateCallback(pa_context* context, void* userdata);
    static void subscribeCallback(pa_context* context, pa_subscription_event_type_t type, uint32_t index, void* userdata);
    static void sinkInfoCallback(pa_context* context, const pa_sink_info* info, int eol, void* userdata);

    void requestVolume();
    void setVolume(int volume);

    pa_glib_mainloop* m_mainloop;
    pa_context* m_context;
    int m_volume;
};

#endif
