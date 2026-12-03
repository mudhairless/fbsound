#ifndef LIBCSID_H
#define LIBCSID_H

#ifdef __cplusplus
extern "C" {
#endif

#define SIDMODEL_8580 8580
#define SIDMODEL_6581 6581

#define DEFAULT_SAMPLERATE 44100
#define DEFAULT_SIDMODEL SIDMODEL_6581

void libcsid_init(int samplerate, int sidmodel);

int  libcsid_load(unsigned char *buffer, int bufferlen, int subtune);

const char *libcsid_getauthor(void);
const char *libcsid_getinfo(void);
const char *libcsid_gettitle(void);

void libcsid_render(void *buffer, int nChannels, int nFrames);

#ifdef __cplusplus
}
#endif

#endif /* LIBCSID_H */
