# libcsidlight (vendored)

Vendored copy of Hermit's **cSID-light** SID emulator engine, taken from the
ESP32-SIDPlayer project's `src/sid-api/` directory and adapted for use by
fbsound.

## Provenance

- **Upstream engine**: cSID-light by Hermit (Mihaly Horvath), 2017
  - http://hermit.sidrip.com
- **Source taken from**: https://github.com/Radi-m/ESP32-SIDPlayer/tree/master/src/sid-api
- **Commit**: `36d761f04ffab50820b8a7a6d444f31f824745e4` ("MEMORY_ALLOCATION_LOGIC==4 correction", 2023-03-08)
- **Files**: `libcsid.h`, `libcsidlight.cpp`, `precalc.h`, `sidmemory.h`, `SIDConfig.h`

## License

The upstream cSID-light source states:

> License: WTF - Do what the fuck you want with this code, but please mention me as its original author.

Author attribution is preserved in `libcsidlight.cpp` and here.

## Adaptations for fbsound

The ESP32-SIDPlayer copy had been modified for that project; the following
changes were made in this vendored copy to match fbsound's recovered
`inc/csid/libcsidlight.bi` binding and build requirements:

1. **Removed project-specific `SIDConfig.h` dependency from the public header**.
   `libcsid.h` no longer includes `SIDConfig.h`; `SIDConfig.h` is kept in this
   directory with the upstream defaults (`MEMORY_ALLOCATION_LOGIC=3`,
   `MAX_DATA_LEN=65536`) and included by `libcsidlight.cpp`.

2. **Added `extern "C"` linkage**. The public API functions are declared with
   `extern "C"` guards in `libcsid.h` and defined as `extern "C"` in
   `libcsidlight.cpp` so FreeBASIC can link against unmangled `libcsid_*`
   symbols. Internal helpers were made `static` to avoid symbol collisions.

3. **Restored `libcsid_load` 3-argument form**. The ESP32 copy changed load to
   `libcsid_load(buffer, bufferlen)` plus a separate `libcsid_play(tune_index)`.
   fbsound's binding expects the original
   `int libcsid_load(unsigned char *buffer, int bufferlen, int subtune)`, which
   clamps the requested subtune, starts playback, and returns the total tune
   count.

4. **Bridged `libcsid_render` to fbsound's buffer format**. The ESP32 copy
   exposed `void libcsid_render(unsigned short *output, int numsamples)` producing
   mono 16-bit samples. The vendored wrapper provides
   `void libcsid_render(void *buffer, int nChannels, int nBytes)` filling
   `nBytes` of interleaved 16-bit little-endian output. The third argument is a
   byte count, matching fbsound's internal `Buffersize` definition
   (`FrameSize * Frames`, where `FrameSize = nChannels * bytesPerSample`). Mono
   renders directly into the buffer (`play(buffer, nBytes)`); stereo/multi renders
   `nBytes / (nChannels * 2)` mono samples to scratch and duplicates each sample
   across channels.

5. **Minor cleanup**. Fixed the `MEMORY_ALLOCATION_LOGIC==4` init shadow bug
   present in the upstream copy, added a forward declaration for
   `libcsid_play`, and kept `libcsid_free`/`libcsid_play` as extra `extern "C"`
   symbols (not used by the fbsound binding).
