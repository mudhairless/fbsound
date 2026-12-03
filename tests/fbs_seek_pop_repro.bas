'  ############################
' # fbs_seek_pop_repro.bas #
'############################
'
' Repro for the seek-pop bug: changing play position while playing
' replaces the waveform mid-stream with no fade/ramp, producing a
' sample-to-sample step. This test captures master output and measures
' that step. It does not fix anything.
'
' Phases:
'   CONTROL    - 2s playback, no seeks
'   SEEK       - 3s, 8 frame-aligned seeks while playing
'   PAUSEDSEEK - pause, seek, unpause, measure first buffer after resume

#include "tests-common.bi"

#ifndef NULL
#define NULL cptr(any ptr, 0)
#endif

const SRATE      = 44100
const NCHANNELS  = 1
const REQ_FRAMES  = 2048
const WAVE_SAMPLES = SRATE          ' 1 second, looped for the whole run
const CAP_SECONDS  = 10
const CAP_SAMPLES  = SRATE * CAP_SECONDS
const AMP          = 12000.0
const FREQ         = 440.0
const PI2          = 6.28318530717958647693
const THRESHOLD    = 3000

dim shared as FBS_SAMPLE ptr gCap = NULL
dim shared as integer gCapSamples = 0
dim shared as integer gWriteIdx = 0

sub MasterCapture(byval pBuf as FBS_SAMPLE ptr, _
                  byval nChans as integer, _
                  byval nSamp  as integer)
  dim as integer i = gWriteIdx
  dim as integer n = nSamp
  if gCap = NULL then exit sub
  if i >= gCapSamples then exit sub
  if i + n > gCapSamples then n = gCapSamples - i
  for j as integer = 0 to n - 1
    gCap[i + j] = pBuf[j]
  next
  gWriteIdx = i + n
end sub

function MaxDelta(byval i0 as integer, byval i1 as integer) as integer
  dim as integer m = 0
  if i0 < 1 then i0 = 1
  if i1 > gWriteIdx then i1 = gWriteIdx
  for i as integer = i0 to i1 - 1
    dim as integer d = abs(cint(gCap[i]) - cint(gCap[i - 1]))
    if d > m then m = d
  next
  return m
end function

function CountSpikes(byval i0 as integer, byval i1 as integer, byval thr as integer) as integer
  dim as integer c = 0
  if i0 < 1 then i0 = 1
  if i1 > gWriteIdx then i1 = gWriteIdx
  for i as integer = i0 to i1 - 1
    dim as integer d = abs(cint(gCap[i]) - cint(gCap[i - 1]))
    if d > thr then c += 1
  next
  return c
end function

sub WaitForSamples(byval targetIdx as integer, byval timeoutMs as integer)
  dim as double t0 = timer
  while gWriteIdx < targetIdx
    sleep 5, 1
    if (timer - t0) * 1000.0 > timeoutMs then exit while
  wend
end sub

'
' main
'
chdir(exepath())
fbs_Set_PlugPath(FBSOUND_DLL_PATH)

gCap = callocate(CAP_SAMPLES + 1, sizeof(FBS_SAMPLE))
gCapSamples = CAP_SAMPLES

if gCap = NULL then
  print "CONTROL maxdelta=0"
  print "SEEK maxdelta=0 spikes=0"
  print "PAUSEDSEEK maxdelta=0"
  print "NOT REPRODUCED"
  end 0
end if

dim as boolean ok = fbs_Init(SRATE, NCHANNELS, 3, REQ_FRAMES)
if ok = false then
  print "error: FBS_Init() " & FBS_Get_PlugError()
  print "CONTROL maxdelta=0"
  print "SEEK maxdelta=0 spikes=0"
  print "PAUSEDSEEK maxdelta=0"
  print "NOT REPRODUCED"
  deallocate(gCap)
  end 0
end if

dim as integer nFrames = FBS_Get_PlugFrames()
if nFrames < 1 then nFrames = REQ_FRAMES

dim as integer hWave = 0, hSound = 0
dim as FBS_SAMPLE ptr pSamples = NULL

ok = fbs_Create_Wave(WAVE_SAMPLES, @hWave, @pSamples)
if ok = false then
  print "error: FBS_Create_Wave()"
  print "CONTROL maxdelta=0"
  print "SEEK maxdelta=0 spikes=0"
  print "PAUSEDSEEK maxdelta=0"
  print "NOT REPRODUCED"
  deallocate(gCap)
  end 0
end if

dim as double w = 0.0
dim as double wstep = PI2 * FREQ / SRATE
for i as integer = 0 to WAVE_SAMPLES - 1
  pSamples[i] = cint(sin(w) * AMP)
  w += wstep
next

ok = fbs_Create_Sound(hWave, @hSound)
if ok = false then
  print "error: FBS_Create_Sound()"
  print "CONTROL maxdelta=0"
  print "SEEK maxdelta=0 spikes=0"
  print "PAUSEDSEEK maxdelta=0"
  print "NOT REPRODUCED"
  deallocate(gCap)
  end 0
end if

dim as short ptr lpWaveStart = NULL, lpWaveEnd = NULL
dim as integer nCh = 0
fbs_Get_WavePointers(hWave, @lpWaveStart, @lpWaveEnd, @nCh)
dim as integer nWaveFrames = lpWaveEnd - lpWaveStart
if nCh > 1 then nWaveFrames \= nCh
if nWaveFrames < 1 then nWaveFrames = WAVE_SAMPLES

fbs_Set_MasterCallback(@MasterCapture)
fbs_Enable_MasterCallback()

ok = fbs_Play_Sound(hSound, -1)
if ok = false then
  print "error: FBS_Play_Sound()"
  print "CONTROL maxdelta=0"
  print "SEEK maxdelta=0 spikes=0"
  print "PAUSEDSEEK maxdelta=0"
  print "NOT REPRODUCED"
  fbs_Disable_MasterCallback()
  deallocate(gCap)
  end 0
end if

' wait for playback to start
dim as double t0 = timer
while fbs_Get_PlayingSounds() = 0
  sleep 10, 1
  if (timer - t0) * 1000.0 > 2000.0 then exit while
wend
' let playback settle
WaitForSamples(gWriteIdx + SRATE \ 10, 1000)

' --- CONTROL: 2 seconds, no seeks ---
dim as integer controlStart = gWriteIdx
WaitForSamples(controlStart + SRATE * 2, 4000)
dim as integer controlEnd = gWriteIdx
dim as integer controlMax = MaxDelta(controlStart + 1, controlEnd)
print "CONTROL maxdelta=" & str(controlMax)

' --- SEEK while playing: 3 seconds, 8 seeks ---
dim as double seekFracs(0 to 7) = {0.13, 0.71, 0.37, 0.93, 0.55, 0.21, 0.83, 0.47}
dim as integer seekStart = gWriteIdx
dim as double seekFrac = 0.0
dim as integer frameOff = 0
dim as short ptr pTarget = NULL
for seekIdx as integer = 0 to 7
  seekFrac = seekFracs(seekIdx)
  frameOff = cint(seekFrac * cdbl(nWaveFrames - 1))
  if frameOff < 0 then frameOff = 0
  if frameOff >= nWaveFrames then frameOff = nWaveFrames - 1
  pTarget = lpWaveStart + frameOff
  fbs_Set_SoundPointers(hSound, NULL, pTarget, NULL)
  sleep 375, 1
next seekIdx
WaitForSamples(gWriteIdx + SRATE \ 10, 1000)
dim as integer seekEnd = gWriteIdx
dim as integer seekMax = MaxDelta(seekStart + 1, seekEnd)
dim as integer seekSpikes = CountSpikes(seekStart + 1, seekEnd, THRESHOLD)
print "SEEK maxdelta=" & str(seekMax) & " spikes=" & str(seekSpikes)

' --- SEEK while paused: pause, seek to 0.71, wait, unpause, measure first buffer ---
fbs_Set_SoundPaused(hSound, true)
sleep 100, 1
dim as integer pausedFrameOff = cint(0.71 * (nWaveFrames - 1))
if pausedFrameOff < 0 then pausedFrameOff = 0
if pausedFrameOff >= nWaveFrames then pausedFrameOff = nWaveFrames - 1
dim as short ptr pPausedTarget = lpWaveStart + pausedFrameOff
fbs_Set_SoundPointers(hSound, NULL, pPausedTarget, NULL)
sleep 100, 1

dim as integer resumeIdx = gWriteIdx
fbs_Set_SoundPaused(hSound, false)
WaitForSamples(resumeIdx + nFrames, 2000)
dim as integer pausedMax = MaxDelta(resumeIdx + 1, resumeIdx + nFrames)
print "PAUSEDSEEK maxdelta=" & str(pausedMax)

if (seekSpikes >= 1) and (controlMax < THRESHOLD) then
  print "REPRODUCED"
else
  print "NOT REPRODUCED"
end if

fbs_Disable_MasterCallback()
fbs_Set_SoundPaused(hSound, true)
fbs_Destroy_Sound(@hSound)
fbs_Destroy_Wave(@hWave)
deallocate(gCap)
end 0
