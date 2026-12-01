#ifndef __FBS_PLUGOUT_PIPEWIRE__
#define __FBS_PLUGOUT_PIPEWIRE__

'  ######################
' # plug-pipewire.bi #
'######################
' Copyright 2026 by the fbsound contributors

#include once "fbstypes.bi"

#ifndef NO_PLUG_PIPEWIRE

#inclib "pipewire-0.3"

' Only the constants, structures and functions used by plug-pipewire.bas.
' Values are taken from pipewire-0.3/pipewire/*.h and spa-0.2/spa/*.h.

const as ulong PW_ID_ANY = &hffffffff
const as long  PW_DIRECTION_OUTPUT = 1 ' SPA_DIRECTION_OUTPUT
const as ulong PW_VERSION_STREAM_EVENTS = 2

const as long PW_STREAM_STATE_PAUSED    = 2
const as long PW_STREAM_STATE_STREAMING = 3

const as ulong PW_STREAM_FLAG_AUTOCONNECT = 1 shl 0
const as ulong PW_STREAM_FLAG_INACTIVE    = 1 shl 1
const as ulong PW_STREAM_FLAG_MAP_BUFFERS = 1 shl 2

' spa/utils/type.h
const as ulong SPA_TYPE_Id     = 3
const as ulong SPA_TYPE_Int    = 4
const as ulong SPA_TYPE_Array  = 13
const as ulong SPA_TYPE_Object = 15
const as ulong SPA_TYPE_OBJECT_Format = &h40000 + 3

' spa/param/param.h, format.h and audio/raw.h
const as ulong SPA_PARAM_EnumFormat    = 3
const as ulong SPA_MEDIA_TYPE_audio    = 1
const as ulong SPA_MEDIA_SUBTYPE_raw   = 1
const as ulong SPA_AUDIO_FORMAT_S16_LE = &h100 + 3
const as ulong SPA_FORMAT_mediaType     = 1
const as ulong SPA_FORMAT_mediaSubtype  = 2
const as ulong SPA_FORMAT_AUDIO_format   = &h10000 + 1
const as ulong SPA_FORMAT_AUDIO_rate     = &h10000 + 3
const as ulong SPA_FORMAT_AUDIO_channels = &h10000 + 4
const as ulong SPA_FORMAT_AUDIO_position = &h10000 + 5

' spa/param/audio/raw.h
const as ulong SPA_AUDIO_CHANNEL_UNKNOWN = 0
const as ulong SPA_AUDIO_CHANNEL_NA      = 1
const as ulong SPA_AUDIO_CHANNEL_MONO    = 2
const as ulong SPA_AUDIO_CHANNEL_FL      = 3
const as ulong SPA_AUDIO_CHANNEL_FR      = 4

' spa buffer/pod structures (for the audio data exchanged with the stream)
type spa_pod
  as ulong size
  as ulong kind ' spa_type
end type

type spa_pod_object_body
  as ulong kind ' spa_type
  as ulong id   ' spa_param_type
end type

type spa_pod_object
  as spa_pod pod
  as spa_pod_object_body body
end type

type spa_pod_id
  as spa_pod pod
  as ulong   value
  as long    padding
end type

type spa_pod_int
  as spa_pod pod
  as long    value
  as long    padding
end type

type spa_pod_array_body
  as spa_pod child
end type

type spa_pod_array
  as spa_pod pod
  as spa_pod_array_body body
end type

' a pod property header followed by its value (what the builder emits)
type spa_pod_prop_id
  as ulong key
  as ulong flags
  as spa_pod_id value
end type

type spa_pod_prop_int
  as ulong key
  as ulong flags
  as spa_pod_int value
end type

type spa_chunk
  as ulong offset
  as ulong size
  as long  stride
  as long  flags
end type

type spa_data
  as ulong       dtype ' spa_data_type
  as ulong       flags
  as longint     fd
  as ulong       mapoffset
  as ulong       maxsize
  as any ptr     data
  as spa_chunk ptr chunk
end type

type spa_buffer
  as ulong       n_metas
  as ulong       n_datas
  as any ptr     metas
  as spa_data ptr datas
end type

type pw_buffer
  as spa_buffer ptr buffer
  as any ptr       user_data
  as ulongint      size
  as ulongint      requested
  as ulongint      time
end type

' one field per stream callback, in the C struct order
type pw_stream_events
  as ulong   version
  as ulong   padding
  as any ptr destroy
  as any ptr state_changed
  as any ptr control_info
  as any ptr io_changed
  as any ptr param_changed
  as any ptr add_buffer
  as any ptr remove_buffer
  as any ptr process
  as any ptr drained
  as any ptr command
  as any ptr trigger_done
end type

type pw_loop         as any
type pw_thread_loop  as any
type pw_stream       as any
type pw_properties   as any

extern "c"

' core
declare sub pw_init ( _
  byval argc as long ptr, _
  byval argv as any ptr ptr)

declare sub pw_deinit ()

' thread loop
declare function pw_thread_loop_new ( _
  byval name as const zstring ptr, _
  byval props as const any ptr) as pw_thread_loop ptr

declare function pw_thread_loop_start ( _
  byval loop as pw_thread_loop ptr) as long

declare sub pw_thread_loop_stop ( _
  byval loop as pw_thread_loop ptr)

declare function pw_thread_loop_get_loop ( _
  byval loop as pw_thread_loop ptr) as pw_loop ptr

declare sub pw_thread_loop_lock ( _
  byval loop as pw_thread_loop ptr)

declare sub pw_thread_loop_unlock ( _
  byval loop as pw_thread_loop ptr)

declare function pw_thread_loop_timed_wait ( _
  byval loop as pw_thread_loop ptr, _
  byval timeout as long) as long

declare sub pw_thread_loop_destroy ( _
  byval loop as pw_thread_loop ptr)

' properties
declare function pw_properties_new ( _
  byval key as const zstring ptr, _
  byval value as const zstring ptr, _
  byval sentinel as const zstring ptr=NULL) as pw_properties ptr

' stream
declare function pw_stream_new_simple ( _
  byval loop as pw_loop ptr, _
  byval name as const zstring ptr, _
  byval props as pw_properties ptr, _
  byval events as const pw_stream_events ptr, _
  byval data as any ptr) as pw_stream ptr

declare function pw_stream_connect ( _
  byval stream as pw_stream ptr, _
  byval direction as long, _
  byval target_id as ulong, _
  byval flags as ulong, _
  byval params as const any ptr ptr, _
  byval n_params as ulong) as long

declare function pw_stream_set_active ( _
  byval stream as pw_stream ptr, _
  byval active as boolean) as long

declare function pw_stream_get_state ( _
  byval stream as pw_stream ptr, _
  byval error as const zstring ptr ptr) as long

declare function pw_stream_dequeue_buffer ( _
  byval stream as pw_stream ptr) as pw_buffer ptr

declare function pw_stream_queue_buffer ( _
  byval stream as pw_stream ptr, _
  byval buffer as pw_buffer ptr) as long

declare function pw_stream_disconnect ( _
  byval stream as pw_stream ptr) as long

declare sub pw_stream_destroy ( _
  byval stream as pw_stream ptr)

' used to copy the mixed samples into the PipeWire buffer
declare function memcpy ( _
  byval dst as any ptr, _
  byval src as const any ptr, _
  byval n as uinteger) as any ptr

end extern

#endif ' NO_PLUG_PIPEWIRE

#endif '__FBS_PLUGOUT_PIPEWIRE__
