'  ##########################
' # plug-pipewire.bas #
'##########################
' Copyright 2026 by the fbsound contributors

#include once "fbsound/fbs-config.bi"
#include once "fbsound/fbstypes.bi"

#ifndef NO_PLUG_PIPEWIRE

#include once "fbsound/plug.bi"
#include once "fbsound/plug-static.bi"
#include once "fbsound/plug-pipewire.bi"

#if __FB_OUT_DLL__ = 0
namespace fbsound.plug_pipewire
	extern "c"
		extern required as long
		dim shared required as long
	end extern
end namespace

namespace fbsound.plug_pipewire
#endif

#define MAX_BUFFERS 256
#define POD_BUFFER_SIZE 256
#define PROBE_SECONDS 5

type PIPEWIRE
  as FBS_PLUG          Plug
  as pw_thread_loop ptr hLoop
  as pw_stream ptr     hStream
  as zstring * 128     LastError
  as integer           BufferCounter
  as integer           BufferOffset
  as boolean           Running
end type

dim shared _Me as PIPEWIRE
dim shared _Events as pw_stream_events
dim shared _ProbeEvents as pw_stream_events

FBS_MODULE_CDTOR_SCOPE _
sub _plug_pipewire_init cdecl () FBS_MODULE_CTOR
  dprint("_plug_pipewire_init() module constructor")
  _Me.Plug.Plugname="PipeWire"
end sub

FBS_MODULE_CDTOR_SCOPE _
sub _plug_pipewire_exit cdecl () FBS_MODULE_DTOR
  dprint("_plug_pipewire_exit() module destructor")
end sub

' Build a fixed S16 raw-audio format POD directly. The bytes are the same as
' spa_pod_builder_add_object() would produce for these properties.
private _
sub SetIdProp(byval pod as any ptr, byref offset as integer, _
              byval key as ulong, byval value as ulong)
  dim as spa_pod_prop_id ptr p = cptr(spa_pod_prop_id ptr, _
                                      cptr(ubyte ptr,pod)+offset)
  p->key=key
  p->flags=0
  p->value.pod.size=sizeof(ulong)
  p->value.pod.kind=SPA_TYPE_Id
  p->value.value=value
  p->value.padding=0
  offset+=sizeof(spa_pod_prop_id)
  cptr(spa_pod_object ptr,pod)->pod.size+=sizeof(spa_pod_prop_id)
end sub

private _
sub SetIntProp(byval pod as any ptr, byref offset as integer, _
               byval key as ulong, byval value as long)
  dim as spa_pod_prop_int ptr p = cptr(spa_pod_prop_int ptr, _
                                       cptr(ubyte ptr,pod)+offset)
  p->key=key
  p->flags=0
  p->value.pod.size=sizeof(long)
  p->value.pod.kind=SPA_TYPE_Int
  p->value.value=value
  p->value.padding=0
  offset+=sizeof(spa_pod_prop_int)
  cptr(spa_pod_object ptr,pod)->pod.size+=sizeof(spa_pod_prop_int)
end sub

private _
sub SetIdArrayProp(byval pod as any ptr, byref offset as integer, _
                   byval key as ulong, byval values as ulong ptr, _
                   byval count as integer)
  dim as ulong ptr p = cptr(ulong ptr, cptr(ubyte ptr,pod)+offset)
  dim as integer bodySize = sizeof(spa_pod_array_body) + count*sizeof(ulong)
  dim as integer paddedBodySize = (bodySize + 7) and (not 7)
  dim as integer propSize = 8 + sizeof(spa_pod) + paddedBodySize
  ' prop header
  p[0]=key
  p[1]=0
  ' array pod
  p[2]=bodySize
  p[3]=SPA_TYPE_Array
  ' array body child
  p[4]=sizeof(ulong)
  p[5]=SPA_TYPE_Id
  ' values
  for i as integer=0 to count-1
    p[6+i]=values[i]
  next
  ' padding
  dim as integer padCount = (paddedBodySize-bodySize) \ sizeof(ulong)
  for i as integer=0 to padCount-1
    p[6+count+i]=0
  next
  offset+=propSize
  cptr(spa_pod_object ptr,pod)->pod.size+=propSize
end sub

private _
sub BuildFormat(byval pod as any ptr, byval rate as long, byval channels as long)
  dim as spa_pod_object ptr o = cptr(spa_pod_object ptr,pod)
  dim as ulong chPos(0 to 1)
  dim as integer posCount
  o->pod.size=sizeof(spa_pod_object_body)
  o->pod.kind=SPA_TYPE_Object
  o->body.kind=SPA_TYPE_OBJECT_Format
  o->body.id=SPA_PARAM_EnumFormat
  dim as integer offset=sizeof(spa_pod_object)
  SetIdProp  pod,offset,SPA_FORMAT_mediaType   ,SPA_MEDIA_TYPE_audio
  SetIdProp  pod,offset,SPA_FORMAT_mediaSubtype,SPA_MEDIA_SUBTYPE_raw
  SetIdProp  pod,offset,SPA_FORMAT_AUDIO_format ,SPA_AUDIO_FORMAT_S16_LE
  SetIntProp pod,offset,SPA_FORMAT_AUDIO_rate    ,rate
  SetIntProp pod,offset,SPA_FORMAT_AUDIO_channels,channels
  if channels=1 then
    chPos(0)=SPA_AUDIO_CHANNEL_MONO
    posCount=1
  else
    chPos(0)=SPA_AUDIO_CHANNEL_FL
    chPos(1)=SPA_AUDIO_CHANNEL_FR
    posCount=channels
  end if
  SetIdArrayProp pod,offset,SPA_FORMAT_AUDIO_position,@chPos(0),posCount
end sub

private _
sub FillNext()
  _Me.BufferCounter+=1
  if _Me.BufferCounter=_Me.Plug.nBuffers then _Me.BufferCounter=0
  _Me.Plug.lpCurentBuffer=_Me.Plug.lpBuffers[_Me.BufferCounter]
  _Me.Plug.FillBuffer(@_Me.Plug)
  _Me.BufferOffset=0
end sub

' Called by the PipeWire loop with the loop lock held.
private _
sub OnProcess cdecl (byval unused as any ptr)
  dim as pw_buffer ptr pb
  dim as spa_data ptr ad
  dim as ubyte ptr dst,src
  dim as long nBytes,n,done

  if _Me.hStream=NULL then exit sub
  if _Me.Plug.Framesize<=0 or _Me.Plug.Buffersize<=0 then exit sub
  pb=pw_stream_dequeue_buffer(_Me.hStream)
  if pb=NULL then exit sub
  if pb->buffer=NULL then exit sub
  if pb->buffer->n_datas=0 then exit sub
  ad=pb->buffer->datas
  if ad=NULL orelse ad->data=NULL orelse ad->chunk=NULL then exit sub

  nBytes=ad->maxsize
  ' for playback, requested is the number of frames the graph needs now
  if pb->requested>0 then
    nBytes=pb->requested*_Me.Plug.Framesize
    if nBytes>ad->maxsize then nBytes=ad->maxsize
  end if
  if _Me.Running=false then nBytes=0

  ad->chunk->offset=0
  ad->chunk->stride=_Me.Plug.Framesize
  dst=cptr(ubyte ptr,ad->data)
  while done<nBytes
    if _Me.Plug.FillBuffer=NULL then exit while
    if _Me.BufferOffset>=_Me.Plug.Buffersize then FillNext()
    src=cptr(ubyte ptr,_Me.Plug.lpCurentBuffer)+_Me.BufferOffset
    n=_Me.Plug.Buffersize-_Me.BufferOffset
    if n>nBytes-done then n=nBytes-done
    memcpy dst+done,src,n
    done+=n
    _Me.BufferOffset+=n
  wend

  ad->chunk->size=done
  pb->size=done\_Me.Plug.Framesize
  pw_stream_queue_buffer(_Me.hStream,pb)
end sub

private _
sub SetupEvents()
  _Events.version=PW_VERSION_STREAM_EVENTS
  _Events.process=cptr(any ptr,procptr(OnProcess))
  _ProbeEvents.version=PW_VERSION_STREAM_EVENTS
end sub

private _
sub CloseStream()
  if _Me.hStream<>NULL then
    pw_thread_loop_lock(_Me.hLoop)
    pw_stream_disconnect _Me.hStream
    pw_stream_destroy _Me.hStream
    _Me.hStream=NULL
    pw_thread_loop_unlock(_Me.hLoop)
  end if
  if _Me.hLoop<>NULL then
    pw_thread_loop_stop _Me.hLoop
    pw_thread_loop_destroy _Me.hLoop
    _Me.hLoop=NULL
  end if
end sub

private _
sub FreeBuffers()
  dim as integer i
  if _Me.Plug.lpBuffers=NULL then exit sub
  for i=0 to _Me.Plug.nBuffers-1
    if _Me.Plug.lpBuffers[i]<>NULL then
      deallocate _Me.Plug.lpBuffers[i]
      _Me.Plug.lpBuffers[i]=NULL
    end if
  next
  deallocate _Me.Plug.lpBuffers
  _Me.Plug.lpBuffers=NULL
  _Me.Plug.lpCurentBuffer=NULL
end sub

function _
plug_error() as string export
  dim tmp as string
  tmp=_Me.LastError
  return tmp
end function

function _
plug_isany(byref Plug as FBS_PLUG) as boolean export
  dim as pw_thread_loop ptr lp
  dim as pw_properties ptr props
  dim as pw_stream ptr stream
  dim as ubyte podBuffer(POD_BUFFER_SIZE-1)
  dim as any ptr params(0 to 0)
  dim as boolean ok=false
  dim as long state
  dprint("pipewire:plug_isany()")
  _Me.LastError=""
  Plug.Plugname=_Me.Plug.Plugname
  Plug.DeviceName="default"

  SetupEvents()
  pw_init NULL,NULL
  lp=pw_thread_loop_new("fbsound-probe",NULL)
  if lp=NULL then
    _Me.LastError="pipewire: error can't create thread loop!"
    dprint(_Me.LastError)
    pw_deinit()
    return false
  end if
  if pw_thread_loop_start(lp)<0 then
    _Me.LastError="pipewire: error can't start thread loop!"
    dprint(_Me.LastError)
    pw_thread_loop_destroy lp
    pw_deinit()
    return false
  end if

  pw_thread_loop_lock lp
  props=pw_properties_new("node.name","fbsound-probe",NULL)
  BuildFormat @podBuffer(0),44100,2
  params(0)=@podBuffer(0)
  stream=pw_stream_new_simple(pw_thread_loop_get_loop(lp),"fbsound-probe", _
                              props,@_ProbeEvents,NULL)
  if stream<>NULL then
    pw_stream_connect stream,PW_DIRECTION_OUTPUT,PW_ID_ANY, _
      PW_STREAM_FLAG_AUTOCONNECT or PW_STREAM_FLAG_INACTIVE or PW_STREAM_FLAG_MAP_BUFFERS, _
      @params(0),1
    for i as integer=0 to PROBE_SECONDS-1
      state=pw_stream_get_state(stream,NULL)
      if state>=PW_STREAM_STATE_PAUSED then
        ok=true
        exit for
      end if
      pw_thread_loop_timed_wait lp,1
    next
    if state<>PW_STREAM_STATE_PAUSED and state<>PW_STREAM_STATE_STREAMING then
      _Me.LastError="pipewire: warning: no running PipeWire server found."
    end if
    pw_stream_disconnect stream
    pw_stream_destroy stream
  else
    _Me.LastError="pipewire: error can't create probe stream!"
  end if
  pw_thread_loop_unlock lp

  pw_thread_loop_stop lp
  pw_thread_loop_destroy lp
  pw_deinit()
  if ok=false then
    dprint(_Me.LastError)
  end if
  dprint("pipewire:plug_isany~")
  return ok
end function

function _
plug_start() as boolean export
  dim as long ret
  dprint("pipewire:plug_start()")
  if _Me.hStream=NULL then
    _Me.LastError="pipewire: error no stream!"
    dprint(_Me.LastError)
    return false
  end if
  if _Me.Running then
    _Me.LastError="pipewire: warning stream is running."
    dprint(_Me.LastError)
    return false
  end if
  pw_thread_loop_lock _Me.hLoop
  ret=pw_stream_set_active(_Me.hStream,true)
  pw_thread_loop_unlock _Me.hLoop
  if ret<0 then
    _Me.LastError="pipewire: error can't activate stream!"
    dprint(_Me.LastError)
    return false
  end if
  _Me.Running=true
  dprint("pipewire:plug_start~")
  return true
end function

function _
plug_stop() as boolean export
  dprint("pipewire:plug_stop()")
  if _Me.hStream=NULL then
    _Me.LastError="pipewire: warning no open stream."
    dprint(_Me.LastError)
    return true
  end if
  _Me.Running=false
  pw_thread_loop_lock _Me.hLoop
  pw_stream_set_active _Me.hStream,false
  pw_thread_loop_unlock _Me.hLoop
  dprint("pipewire:plug_stop~")
  return true
end function

function _
plug_exit() as boolean export
  dprint("pipewire:plug_exit()")
  if _Me.hStream=NULL and _Me.hLoop=NULL then
    _Me.LastError="pipewire: warning no open stream."
    dprint(_Me.LastError)
    return true
  end if
  if _Me.Running then plug_stop()
  CloseStream()
  FreeBuffers()
  pw_deinit()
  dprint("pipewire:plug_exit~")
  return true
end function

function _
plug_init(byref Plug as FBS_PLUG) as boolean export
  dim as pw_properties ptr props
  dim as ubyte podBuffer(POD_BUFFER_SIZE-1)
  dim as any ptr params(0 to 0)
  dim as long ret
  dim as integer i
  dprint("pipewire:plug_init()")
  _Me.LastError=""
  if _Me.hLoop<>NULL or _Me.hStream<>NULL then
    _Me.LastError="pipewire: error stream is open!"
    dprint(_Me.LastError)
    return false
  end if

  ' PipeWire connects to the default sink; DeviceIndex is not used.
  if Plug.DeviceName="" then Plug.DeviceName="default"
  dprint("pipewire:device " & Plug.DeviceName)

  ' PipeWire does the conversion, we always feed signed 16 bit interleaved.
  Plug.Fmt.nBits=16
  Plug.Fmt.signed=true
  if Plug.Fmt.nRate<6000   then Plug.Fmt.nRate=6000
  if Plug.Fmt.nRate>96000  then Plug.Fmt.nRate=96000
  if Plug.Fmt.nChannels<1  then Plug.Fmt.nChannels=1
  if Plug.Fmt.nChannels>2  then Plug.Fmt.nChannels=2
  Plug.Framesize=(Plug.Fmt.nBits shr 3) shl (Plug.Fmt.nChannels-1)

  if Plug.nBuffers<1 then
    Plug.nBuffers=1
  elseif Plug.nBuffers>MAX_BUFFERS then
    Plug.nBuffers=MAX_BUFFERS
  end if
  Plug.Buffersize=Plug.nFrames*Plug.Framesize
  if Plug.Buffersize<=0 then
    _Me.LastError="pipewire: error invalid buffer setup!"
    dprint(_Me.LastError)
    return false
  end if

  Plug.lpBuffers=callocate(Plug.nBuffers*sizeof(any ptr))
  if Plug.lpBuffers=NULL then
    _Me.LastError="pipewire: error can't allocate buffer list!"
    dprint(_Me.LastError)
    return false
  end if
  ' FreeBuffers() uses _Me so partial allocations are released on failure too
  _Me.Plug.lpBuffers=Plug.lpBuffers
  _Me.Plug.nBuffers=Plug.nBuffers
  for i=0 to Plug.nBuffers-1
    Plug.lpBuffers[i]=callocate(Plug.Buffersize)
    if Plug.lpBuffers[i]=NULL then
      _Me.LastError="pipewire: error can't allocate buffer " & i & "!"
      dprint(_Me.LastError)
      _Me.Plug.nBuffers=i
      Plug.nBuffers=i
      FreeBuffers()
      Plug.lpBuffers=NULL
      return false
    end if
  next

  _Me.Plug.Fmt         =Plug.Fmt
  _Me.Plug.nFrames     =Plug.nFrames
  _Me.Plug.nBuffers    =Plug.nBuffers
  _Me.Plug.Framesize   =Plug.Framesize
  _Me.Plug.Buffersize  =Plug.Buffersize
  _Me.Plug.DeviceName  =Plug.DeviceName
  _Me.Plug.lpBuffers   =Plug.lpBuffers
  _Me.Plug.lpCurentBuffer=Plug.lpBuffers[0]
  _Me.Plug.FillBuffer  =Plug.FillBuffer
  _Me.BufferCounter    =0
  _Me.BufferOffset     =_Me.Plug.Buffersize ' fill on the first process call
  _Me.Running          =false

  dprint("pipewire: nRate      : " & _Me.Plug.Fmt.nRate)
  dprint("pipewire: nBits      : " & _Me.Plug.Fmt.nBits)
  dprint("pipewire: nChannels  : " & _Me.Plug.Fmt.nChannels)
  dprint("pipewire: nBuffers   : " & _Me.Plug.nBuffers)
  dprint("pipewire: nFrames    : " & _Me.Plug.nFrames)
  dprint("pipewire: nFramesize : " & _Me.Plug.Framesize)
  dprint("pipewire: nBuffersize: " & _Me.Plug.Buffersize)

  SetupEvents()
  pw_init NULL,NULL
  _Me.hLoop=pw_thread_loop_new("fbsound",NULL)
  if _Me.hLoop=NULL then
    _Me.LastError="pipewire: error can't create thread loop!"
    dprint(_Me.LastError)
    FreeBuffers()
    pw_deinit()
    return false
  end if
  if pw_thread_loop_start(_Me.hLoop)<0 then
    _Me.LastError="pipewire: error can't start thread loop!"
    dprint(_Me.LastError)
    pw_thread_loop_destroy _Me.hLoop
    _Me.hLoop=NULL
    FreeBuffers()
    pw_deinit()
    return false
  end if

  pw_thread_loop_lock _Me.hLoop
  props=pw_properties_new("node.name","fbsound",NULL)
  BuildFormat @podBuffer(0),_Me.Plug.Fmt.nRate,_Me.Plug.Fmt.nChannels
  params(0)=@podBuffer(0)
  _Me.hStream=pw_stream_new_simple(pw_thread_loop_get_loop(_Me.hLoop), _
                                   "fbsound",props,@_Events,NULL)
  if _Me.hStream=NULL then
    pw_thread_loop_unlock _Me.hLoop
    _Me.LastError="pipewire: error can't create stream!"
    dprint(_Me.LastError)
    CloseStream()
    FreeBuffers()
    pw_deinit()
    return false
  end if
  ret=pw_stream_connect(_Me.hStream,PW_DIRECTION_OUTPUT,PW_ID_ANY, _
      PW_STREAM_FLAG_AUTOCONNECT or PW_STREAM_FLAG_INACTIVE or PW_STREAM_FLAG_MAP_BUFFERS, _
      @params(0),1)
  pw_thread_loop_unlock _Me.hLoop
  if ret<0 then
    _Me.LastError="pipewire: error can't connect stream!"
    dprint(_Me.LastError)
    CloseStream()
    FreeBuffers()
    pw_deinit()
    return false
  end if

  dprint("pipewire:plug_init~")
  return true
end function

#if __FB_OUT_DLL__ = 0
private _
function plug_filler_pipewire cdecl( byref p as FBS_PLUG ) as boolean
	dprint( __FUNCTION__ )
	p.Plugname = "PipeWire"
	p.plug_init  = procptr(plug_init)
	p.plug_start = procptr(plug_start)
	p.plug_stop  = procptr(plug_stop)
	p.plug_exit  = procptr(plug_exit)
	p.plug_error = procptr(plug_error)
	return true
end function

public _
sub ctor_plug_pipewire_init cdecl () FBS_MODULE_REGISTER_CDTOR
	static ctx as fbsound.cdtor.cdtor_struct = _
		( _
			procptr(_plug_pipewire_init), _
			procptr(_plug_pipewire_exit), _
			@"plug_pipewire", _
			fbsound.cdtor.MODULE_PLUGIN1, _
			procptr(plug_filler_pipewire) _
		)
	dprint( __FUNCTION__ )
	fbsound.cdtor.register( @ctx )
end sub
#endif

#if __FB_OUT_DLL__ = 0
end namespace ' fbsound.plug_pipewire
#endif

#endif ' NO_PLUG_PIPEWIRE
