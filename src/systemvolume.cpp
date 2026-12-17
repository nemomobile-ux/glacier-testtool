#include "systemvolume.h"

#include <pulse/operation.h>
#include <pulse/volume.h>

// Qt runs the GLib main loop, so all callbacks come in the main thread
SystemVolume::SystemVolume(QObject* parent)
    : QObject(parent)
    , m_mainloop(pa_glib_mainloop_new(nullptr))
    , m_context(pa_context_new(pa_glib_mainloop_get_api(m_mainloop), "glacier-testtool"))
    , m_volume(-1)
{
    pa_context_set_state_callback(m_context, stateCallback, this);
    pa_context_set_subscribe_callback(m_context, subscribeCallback, this);
    pa_context_connect(m_context, nullptr, PA_CONTEXT_NOAUTOSPAWN, nullptr);
}

SystemVolume::~SystemVolume()
{
    pa_context_set_state_callback(m_context, nullptr, nullptr);
    pa_context_set_subscribe_callback(m_context, nullptr, nullptr);
    // Cancels the open requests too
    pa_context_disconnect(m_context);
    pa_context_unref(m_context);
    pa_glib_mainloop_free(m_mainloop);
}

int SystemVolume::volume() const
{
    return m_volume;
}

void SystemVolume::setVolume(int volume)
{
    if (m_volume != volume) {
        m_volume = volume;
        emit volumeChanged();
    }
}

void SystemVolume::requestVolume()
{
    pa_operation* operation = pa_context_get_sink_info_by_name(m_context, "@DEFAULT_SINK@", sinkInfoCallback, this);
    if (operation) {
        pa_operation_unref(operation);
    }
}

void SystemVolume::stateCallback(pa_context* context, void* userdata)
{
    SystemVolume* self = static_cast<SystemVolume*>(userdata);
    const pa_context_state_t state = pa_context_get_state(context);
    if (state == PA_CONTEXT_READY) {
        pa_operation* operation = pa_context_subscribe(context, PA_SUBSCRIPTION_MASK_SINK, nullptr, nullptr);
        if (operation) {
            pa_operation_unref(operation);
        }
        self->requestVolume();
    } else if (state == PA_CONTEXT_FAILED || state == PA_CONTEXT_TERMINATED) {
        self->setVolume(-1);
    }
}

void SystemVolume::subscribeCallback(pa_context*, pa_subscription_event_type_t, uint32_t, void* userdata)
{
    static_cast<SystemVolume*>(userdata)->requestVolume();
}

void SystemVolume::sinkInfoCallback(pa_context*, const pa_sink_info* info, int eol, void* userdata)
{
    if (eol == 0 && info) {
        const pa_volume_t average = pa_cvolume_avg(&info->volume);
        static_cast<SystemVolume*>(userdata)->setVolume(qRound(average * 100.0 / PA_VOLUME_NORM));
    }
}
