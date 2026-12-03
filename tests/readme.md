# fbsound tests

These are manual test programs. Most of them open audio, graphics, or both and wait for a key press before exiting.

## Build

From the repository root:

```sh
make TARGET=lin64 tests
```

Other targets are `win32`, `win64`, and `lin32`. Use `config.mk` or `FBCFLAGS` for local options, for example:

```sh
FBCFLAGS += -d NO_MP3
FBCFLAGS += -d NO_OGG
FBCFLAGS += -d NO_MOD
FBCFLAGS += -d NO_SID
```

## Running

Run tests from the `tests/` directory so relative data paths resolve:

```sh
cd tests
./fbs_init
```

## Feature dependencies

The makefile skips tests whose source matches disabled APIs:

| Build option | Skips tests that call |
| --- | --- |
| `NO_MP3` | `fbs_*mp3*` |
| `NO_OGG` | `fbs_*ogg*` |
| `NO_MOD` | `fbs_*mod*` |
| `NO_SID` | `fbs_*sid*` |
| `NO_3D` | `fbs_*3d*` |
| `NO_DSP` | `fbs_*masterfilter*` |
| `NO_CALLBACK` | `fbs_*callback*` |
| `NO_PITCHSHIFT` / `NOPITCHSHIFT` | `fbs_*pitchshift*` |

Some tests also need data files from `data/`, a graphics screen, or a working audio output device.

## Tests

| Test | Dependencies | What to expect |
| --- | --- | --- |
| `fbs_create_wave.bas` | Audio output, graphics | Creates a sine wave in memory, shows start/end sample waveforms, and plays the wave in a loop until a key is pressed. |
| `fbs_destroy_wave.bas` | Audio output, MP3, OGG, MOD, `data/` media files | Scans `data/` for files, loads WAV/MP3/OGG/MOD/IT/XM/S3M when supported, previews each for about 3 seconds, destroys the wave after playback, and exits on Esc or after the list. Skipped by makefile when `NO_MP3`, `NO_OGG`, or `NO_MOD` is set because it calls those loader APIs. |
| `fbs_get_length.bas` | Audio output, `data/fbsloop44.wav` | Prints wave length and sound length before and during playback. Wave length stays independent of speed/loops; sound length reflects speed and loops. Waits for a key. |
| `fbs_get_play_xyz.bas` | Audio output, MP3, `data/rnb_loop.mp3` | Plays the MP3 16 times. `s` toggles status printing, `p` starts another playback, Esc quits. Status shows play time, played samples, and played bytes. |
| `fbs_get_playingsounds_mp3.bas` | Audio output, MP3, `data/legends.mp3`, graphics | Decodes and plays the MP3 while rendering an animated Mandelbrot view. Ends when Esc is pressed. |
| `fbs_get_playingsounds_mp3stream.bas` | Audio output, MP3 stream, `data/legends.mp3`, graphics | Streams the MP3 while rendering an animated Mandelbrot view. Ends when Esc is pressed. |
| `fbs_get_playingsounds_ogg.bas` | Audio output, OGG, `data/legends.ogg`, graphics | Decodes and plays the OGG while rendering an animated Mandelbrot view. Exits on Esc or when playback ends. |
| `fbs_get_soundpointers_mp3.bas` | Audio output, MP3, callback, `data/legends.mp3`, graphics | Shows MP3 load progress, then displays live left/right sample buffers while the sound plays. Esc quits. |
| `fbs_get_soundposition.bas` | Audio output, MP3, `data/fox.mp3`, graphics | Plays `fox.mp3` and draws a moving bar for sound position. When position reaches the end it restarts playback. Any key quits. |
| `fbs_get_streambuffer_mp3stream.bas` | Audio output, MP3 stream, `data/legends.mp3`, graphics | Shows live MP3 stream buffer waveforms and simple level bars while streaming. Esc quits. |
| `fbs_init.bas` | Audio output | Initializes fbsound and prints plug/device/buffer information. On failure prints the plug error. Waits for a key. |
| `fbs_init_44_22_khz.bas` | Audio output, MP3, `data/fox.mp3`, `data/rnb_loop.mp3` | Initializes at 44.1 kHz, plays `fox.mp3` for 9 seconds, stops/exits, reinitializes at 22.05 kHz, then plays `rnb_loop.mp3` endlessly until a key is pressed. |
| `fbs_init_second_plugin.bas` | Audio output, at least two plug-ins available | Tries to initialize the second plug-in and prints its settings. If unavailable, prints the plug error. Waits for a key. |
| `fbs_load_and_destroy_wav.bas` | Audio output, `data/atem.wav` | Repeatedly loads, plays, waits for end, and destroys the same WAV until a key is pressed. |
| `fbs_load_and_play_wav.bas` | Audio output, `data/fbsloop44.wav` | Loads and plays a WAV loop. `p` starts another 4-loop playback, Esc quits. |
| `fbs_load_and_reloading_mp3stream.bas` | Audio output, MP3 stream, `data/atem.mp3` | Repeatedly creates, plays, and waits for an MP3 stream to finish until a key is pressed. |
| `fbs_load_it.bas` | Audio output, MOD, `data/nstalgia.it` | Loads and plays an IT module, prints its length, and waits for end or key. |
| `fbs_load_mod.bas` | Audio output, MOD, `data/jimi.mod` | Loads and plays a MOD file, prints its length, and waits for end or key. |
| `fbs_load_mp3file_mixer.bas` | Audio output, MP3, `data/mixertest1.mp3` to `mixertest10.mp3` | Loads 10 MP3 files, then plays random sounds with random speed/loops until Esc or all sounds finish. Prints active sound count. |
| `fbs_load_oggfile.bas` | Audio output, OGG, `data/legends.ogg` | Decodes an OGG file, prints decode time, plays it, and waits for end or key. |
| `fbs_load_s3m.bas` | Audio output, MOD, `data/flshdanc.s3m` | Loads and plays an S3M module, prints its length, and waits for end or key. |
| `fbs_load_xm.bas` | Audio output, MOD, `data/skidmaks2.xm` | Loads and plays an XM module, prints its length, and waits for end or key. |
| `fbs_pause_rewind_sound.bas` | Audio output, OGG, `data/legends.ogg` | Plays an OGG for 5 seconds, pauses and rewinds it, restarts playback, then waits for a key. |
| `fbs_play_mp3_stream.bas` | Audio output, MP3 stream, `data/legends.mp3` | Starts MP3 streaming playback. On key press it fades out the stream volume and exits. |
| `fbs_play_sid_stream.bas` | Audio output, SID, `data/comic_bakery.sid` | Starts SID stream playback and prints SID title/author/info. On key press it fades out and exits. |
| `fbs_seek_pop_repro.bas` | Audio output, callback | Generates a mono 440 Hz sine wave, captures master output through the master callback, and measures max sample-to-sample delta during control playback, repeated seeks while playing, and seek-while-paused resume. Prints `CONTROL`, `SEEK`, `PAUSEDSEEK` verdict numbers and `REPRODUCED`/`NOT REPRODUCED`. Self-terminating; exit code 0. |
| `fbs_set_get_pointers.bas` | Audio output, `data/fbsloop44.wav` | Sets custom sound start/play/end pointers and plays a selected region 4 times. Waits for playback end or key. |
| `fbs_set_loadcallback_mod.bas` | Audio output, MOD, callback, `data/jimi.mod` | Shows load progress through a load callback while loading a MOD file, then plays it. Waits for a key. |
| `fbs_set_loadcallback_mp3.bas` | Audio output, MP3, callback, `data/legends.mp3` | Shows MP3 load progress through a load callback, then plays the decoded wave. Waits for a key. |
| `fbs_set_loadcallback_ogg.bas` | Audio output, OGG, callback, `data/legends.ogg` | Shows OGG load progress through a load callback, then plays it. Waits for a key. |
| `fbs_set_mastercallback.bas` | Audio output, MP3, callback, `data/rnb_loop.mp3`, graphics | Plays an MP3 loop and draws master buffer samples. `c` toggles the master callback, Esc quits. |
| `fbs_set_masterfilter.bas` | Audio output, MP3, DSP/master filter, `data/fox.mp3`, graphics | Plays `fox.mp3` through master filter 0. Mouse X changes filter frequency, mouse Y changes volume. Esc quits. |
| `fbs_set_mp3streamcallback.bas` | Audio output, MP3 stream, callback, `data/legends.mp3`, graphics | Plays an MP3 stream and draws stream buffer samples. `c` toggles callback, `d` toggles a simple delay effect, Esc quits. |
| `fbs_set_mp3streamcallback2.bas` | Audio output, MP3 stream, callback, `data/legends.mp3` | Plays an MP3 stream with a simple stereo expander callback. `x` toggles the effect, Esc fades out and quits. |
| `fbs_set_sidstreamcallback.bas` | Audio output, SID, callback, `data/comic_bakery.sid`, graphics | Plays a SID stream and draws samples through a stream callback. Key press fades out and exits. |
| `fbs_set_soundcallback.bas` | Audio output, MP3, callback, `data/rnb_loop.mp3` or `data/atem.mp3`, graphics | Plays an MP3 endlessly and draws sound buffer samples. Space toggles a phase-shift callback effect, Esc quits. |
| `fbs_set_sound_paused_muted.bas` | Audio output, `data/fbsloop44.wav` | Plays a WAV 16 times. `p` toggles pause, `m` toggles mute, Esc quits. |
| `fbs_set_soundspeed.bas` | Audio output, MP3, `data/rnb_loop.mp3`, graphics | Plays an MP3 loop. Mouse X changes playback speed over a wide range; any key quits. |
| `fbs_set_soundspeed2.bas` | Audio output, `data/fbsloop44.wav`, graphics | Plays a WAV loop. Mouse X changes pan, mouse Y changes speed, left button toggles pause, right button toggles mute, any key quits. |
| `fbs_soundobject_3d_set_cone.bas` | Audio output, 3D, `data/pcar.wav`, graphics | Moves a 3D sound source with a cone and updates volume/pan from 3D positions. Any key quits. |
| `fbs_soundobject_3d_set_maxrange.bas` | Audio output, 3D, `data/pcar.wav`, graphics | Moves a 3D sound source around a listener with a max range and updates volume/pan. Any key quits. |
| `fbs_soundobject_3d_set_position.bas` | Audio output, 3D, `data/pcar.wav`, graphics | Moves a 3D sound source position and updates volume/pan. Any key quits. |
| `fbs_stream_mp3_preview.bas` | Audio output, MP3 stream, `data/*.mp3` | Scans `data/` for MP3 files and streams a short preview of each. Esc skips/quits. |
| `fbs_stream_sid_preview.bas` | Audio output, SID, `data/comic_bakery.sid` | Plays the first SID tune, then previews additional tunes for 3 seconds each if present. Waits for a key at the end. |
| `fbs_with_gfx.bas` | Audio output, MP3 stream, `data/legends.mp3`, graphics | Renders a CPU terrain effect while streaming an MP3. Cursor keys move/turn, Esc quits. |
| `on_the_fly.bas` | Audio output, callback, graphics | Generates audio in a master callback (random notes) and draws the waveform. Esc quits. |
| `oop_test01.bas` | Audio output, MOD, `data/jimi.mod`, OOP header | OOP example: loads a MOD sample buffer, plays it, prints length, waits for a key. |
| `oop_test02.bas` | Audio output, MOD, `data/jimi.mod`, OOP header | OOP example: sets sound volume, plays MOD, prints length, waits for a key. |
| `oop_test03.bas` | Audio output, MP3, `data/fox.mp3`, OOP header | OOP example: plays MP3 and modulates pan until playback ends or a key is pressed. |
| `oop_test04.bas` | Audio output, MP3, `data/fox.mp3`, OOP header | OOP example: plays MP3 and modulates device volume until playback ends or a key is pressed. |

## Notes

- `fbs_init_second_plugin.bas` is only meaningful when more than one output plug-in is available.
- With `NO_MOD`, `NO_MP3`, or `NO_SID` enabled, related tests may be skipped by the makefile or, for OOP tests that load those formats, load no playable sample.
- Many tests are long-running or interactive by design; there is no automated pass/fail harness.
