#ifndef __DUMB_BI__
#define __DUMB_BI__

'  ###########
' # dumb.bi #
'###########
' Generated from DUMB 2.0.3 (/usr/include/dumb.h) with fbfrog -1to1 -incdir .
' and shaped to fbsound conventions.

#include once "crt/long.bi"
#include once "crt/stdio.bi"
#include once "fbsound/fbstypes.bi"

#ifndef NO_MOD

#inclib "dumb"

extern "c"

/'  _______         ____    __         ___    ___
 * \    _  \       \    /  \  /       \   \  /   /       '   '  '
 *  |  | \  \       |  |    ||         |   \/   |         .      .
 *  |  |  |  |      |  |    ||         ||\  /|  |
 *  |  |  |  |      |  |    ||         || \/ |  |         '  '  '
 *  |  |  |  |      |  |    ||         ||    |  |         .      .
 *  |  |_/  /        \  \__//          ||    |  |
 * /_______/ynamic    \____/niversal  /__\  /____\usic   /|  .  . ibliotheque
 *                                                      /  \
 *                                                     / .  \
 * dumb.h - The user header file for DUMB.            / / \  \
 *                                                   | <  /   \_
 * Include this file in any of your files in         |  \/ /\   /
 * which you wish to use the DUMB functions           \_  /  > /
 * and variables.                                       | \ / /
 *                                                      |  ' /
 * Allegro users, you will probably want aldumb.h.       \__/
 '/
#define DUMB_H
/'
 * When you bump major, minor, or patch, bump both the number and the string.
 * When you bump major or minor version, bump them in CMakeLists.txt, too.
 '/
const DUMB_MAJOR_VERSION = 2
const DUMB_MINOR_VERSION = 0
const DUMB_REVISION_VERSION = 2
#define DUMB_VERSION_STR "2.0.2"
const DUMB_VERSION = ((DUMB_MAJOR_VERSION * 10000) + (DUMB_MINOR_VERSION * 100)) + DUMB_REVISION_VERSION
#define DUMB_NAME "DUMB v" DUMB_VERSION_STR
#define DUMB_ID(a, b, c, d) culng(culng(culng(culng(culng(a) shl 24) or culng(culng(b) shl 16)) or culng(culng(c) shl 8)) or culng(d))
/' Basic Sample Type. Normal range is -0x800000 to 0x7FFFFF. '/
type sample_t as long
/' Library Clean-up Management '/
declare function dumb_atexit(byval proc as sub()) as long
declare sub dumb_exit()
/' File Input Functions '/
/' dumb_off_t must be 64-bit. '/
type dumb_off_t as longint
/'
 * ssize_t is defined in POSIX to hold either a size_t or an error.
 * We will use dumb_ssize_t on all platforms for (either size_t or error) in
 * all getnc-type functions. See DUMBFILE_SYSTEM.md for that function's spec.
 '/
type dumb_ssize_t as integer
/'
 * DUMB provides an abstraction over files, to work with memory-mapped files,
 * files on disk, files read into memory by other libraries in their own
 * custom formats, ...
 *
 * Register your own file-handling functions as callbacks via this struct.
 * DUMB 2.0 doesn't use long anymore. The 64-bit dumb_*_t are defined above.
 *
 * See DUMBFILE_SYSTEM.md in project's root for a complete spec.
 '/


/' Opaque types '/
type DUMBFILE as DUMBFILE_
type DUH as DUH_
type DUH_SIGRENDERER as DUH_SIGRENDERER_
type DUMB_IT_SIGDATA as DUMB_IT_SIGDATA_
type DUMB_IT_SIGRENDERER as DUMB_IT_SIGRENDERER_
type DUMB_CLICK_REMOVER as DUMB_CLICK_REMOVER_
type DUMBFILE_SYSTEM
	/' open '/
	/' Open filename. Returned file may be of any custom type. '/
	open as function(byval filename as const zstring ptr) as any ptr
	/' skip '/
	/' Ignore the next n bytes in file f. Returns 0 on succes, -1 on error. '/
	skip as function(byval f as any ptr, byval n as dumb_off_t) as long
	/' getc '/
	/' Read the next byte. Returns byte as unsigned, or -1 on error. '/
	getc as function(byval f as any ptr) as long
	/' getnc '/
	/' Read n bytes into buffer ptr. Returns number of bytes read or -1. '/
	getnc as function(byval ptr as zstring ptr, byval n as uinteger, byval f as any ptr) as dumb_ssize_t
	/' close '/
	/' Called when DUMB is done with the file. User code may do anything. '/
	close as sub(byval f as any ptr)
	/' seek '/
	/' Jump to offset in bytes from beginning. Returns 0 if OK, -1 on error. '/
	seek as function(byval f as any ptr, byval offset as dumb_off_t) as long
	/' get_size '/
	/' Returns the size in bytes of the file. '/
	get_size as function(byval f as any ptr) as dumb_off_t
end type

declare sub register_dumbfile_system(byval dfs as const DUMBFILE_SYSTEM ptr)
declare function dumbfile_open(byval filename as const zstring ptr) as DUMBFILE ptr
declare function dumbfile_open_ex(byval file as any ptr, byval dfs as const DUMBFILE_SYSTEM ptr) as DUMBFILE ptr
declare function dumbfile_pos(byval f as DUMBFILE ptr) as dumb_off_t
declare function dumbfile_skip(byval f as DUMBFILE ptr, byval n as dumb_off_t) as long

const DFS_SEEK_SET = 0
const DFS_SEEK_CUR = 1
const DFS_SEEK_END = 2

declare function dumbfile_seek(byval f as DUMBFILE ptr, byval n as dumb_off_t, byval origin as long) as long
declare function dumbfile_get_size(byval f as DUMBFILE ptr) as dumb_off_t
declare function dumbfile_getc(byval f as DUMBFILE ptr) as long
declare function dumbfile_igetw(byval f as DUMBFILE ptr) as long
declare function dumbfile_mgetw(byval f as DUMBFILE ptr) as long
declare function dumbfile_igetl(byval f as DUMBFILE ptr) as clong
declare function dumbfile_mgetl(byval f as DUMBFILE ptr) as clong
declare function dumbfile_cgetul(byval f as DUMBFILE ptr) as culong
declare function dumbfile_cgetsl(byval f as DUMBFILE ptr) as clong
declare function dumbfile_getnc(byval ptr as zstring ptr, byval n as uinteger, byval f as DUMBFILE ptr) as dumb_ssize_t
declare function dumbfile_error(byval f as DUMBFILE ptr) as long
declare function dumbfile_close(byval f as DUMBFILE ptr) as long
/' stdio File Input Module '/
declare sub dumb_register_stdfiles()
declare function dumbfile_open_stdfile(byval p as FILE ptr) as DUMBFILE ptr
/' Memory File Input Module '/
declare function dumbfile_open_memory(byval data as const zstring ptr, byval size as uinteger) as DUMBFILE ptr
/' DUH Management '/
#define DUH_SIGNATURE DUMB_ID(asc("D"), asc("U"), asc("H"), asc("!"))
declare sub unload_duh(byval duh as DUH ptr)
declare function load_duh(byval filename as const zstring ptr) as DUH ptr
declare function read_duh(byval f as DUMBFILE ptr) as DUH ptr
declare function duh_get_length(byval duh as DUH ptr) as dumb_off_t
declare function duh_get_tag(byval duh as DUH ptr, byval key as const zstring ptr) as const zstring ptr
declare function duh_get_tag_iterator_size(byval duh as DUH ptr) as long
declare function duh_get_tag_iterator_get(byval duh as DUH ptr, byval key as const zstring ptr ptr, byval tag as const zstring ptr ptr, byval i as long) as long
/' Signal Rendering Functions '/
declare function duh_start_sigrenderer(byval duh as DUH ptr, byval sig as long, byval n_channels as long, byval pos as clong) as DUH_SIGRENDERER ptr
type DUH_SIGRENDERER_SAMPLE_ANALYSER_CALLBACK as sub(byval data as any ptr, byval samples as const sample_t const ptr ptr, byval n_channels as long, byval length as clong)
declare sub duh_sigrenderer_set_sample_analyser_callback(byval sigrenderer as DUH_SIGRENDERER ptr, byval callback as DUH_SIGRENDERER_SAMPLE_ANALYSER_CALLBACK, byval data as any ptr)
declare function duh_sigrenderer_get_n_channels(byval sigrenderer as DUH_SIGRENDERER ptr) as long
declare function duh_sigrenderer_get_position(byval sigrenderer as DUH_SIGRENDERER ptr) as clong
declare sub duh_sigrenderer_set_sigparam(byval sigrenderer as DUH_SIGRENDERER ptr, byval id as ubyte, byval value as clong)
declare function duh_sigrenderer_generate_samples(byval sigrenderer as DUH_SIGRENDERER ptr, byval volume as single, byval delta as single, byval size as clong, byval samples as sample_t ptr ptr) as clong
declare sub duh_sigrenderer_get_current_sample(byval sigrenderer as DUH_SIGRENDERER ptr, byval volume as single, byval samples as sample_t ptr)
declare sub duh_end_sigrenderer(byval sigrenderer as DUH_SIGRENDERER ptr)
/' DUH Rendering Functions '/
/' For packed integers: 8, 16, 24-bit wide.
 * Intermediary buffer sig_samples must be freed with destroy_sample_buffer()
 * in the end of the rendering loop.
 '/
declare function duh_render_int(byval sigrenderer as DUH_SIGRENDERER ptr, byval sig_samples as sample_t ptr ptr ptr, byval sig_samples_size as clong ptr, byval bits as long, byval unsign as long, byval volume as single, byval delta as single, byval size as clong, byval sptr as any ptr) as clong
/' For floats: 32, 64-bit wide.
 * Intermediary buffer sig_samples must be freed with destroy_sample_buffer()
 * in the end of the rendering loop.
 '/
declare function duh_render_float(byval sigrenderer as DUH_SIGRENDERER ptr, byval sig_samples as sample_t ptr ptr ptr, byval sig_samples_size as clong ptr, byval bits as long, byval volume as single, byval delta as single, byval size as clong, byval sptr as any ptr) as clong
/' DEPRECATED since 2.0.0. Please use duh_render_int or duh_render_float. '/
declare function duh_render(byval sigrenderer as DUH_SIGRENDERER ptr, byval bits as long, byval unsign as long, byval volume as single, byval delta as single, byval size as clong, byval sptr as any ptr) as clong
/' Impulse Tracker Support '/
extern dumb_it_max_to_mix as long
declare function duh_get_it_sigdata(byval duh as DUH ptr) as DUMB_IT_SIGDATA ptr
declare function duh_encapsulate_it_sigrenderer(byval it_sigrenderer as DUMB_IT_SIGRENDERER ptr, byval n_channels as long, byval pos as clong) as DUH_SIGRENDERER ptr
declare function duh_get_it_sigrenderer(byval sigrenderer as DUH_SIGRENDERER ptr) as DUMB_IT_SIGRENDERER ptr
declare function dumb_it_trim_silent_patterns(byval duh as DUH ptr) as long
type dumb_scan_callback as function(byval as any ptr, byval as long, byval as clong) as long
declare function dumb_it_scan_for_playable_orders(byval sigdata as DUMB_IT_SIGDATA ptr, byval callback as dumb_scan_callback, byval callback_data as any ptr) as long
declare function dumb_it_start_at_order(byval duh as DUH ptr, byval n_channels as long, byval startorder as long) as DUH_SIGRENDERER ptr

enum
	DUMB_IT_RAMP_NONE = 0
	DUMB_IT_RAMP_ONOFF_ONLY = 1
	DUMB_IT_RAMP_FULL = 2
end enum

declare sub dumb_it_set_ramp_style(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval ramp_style as long)
declare sub dumb_it_set_loop_callback(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval callback as function(byval data as any ptr) as long, byval data as any ptr)
declare sub dumb_it_set_xm_speed_zero_callback(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval callback as function(byval data as any ptr) as long, byval data as any ptr)
declare sub dumb_it_set_midi_callback(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval callback as function(byval data as any ptr, byval channel as long, byval midi_byte as ubyte) as long, byval data as any ptr)
declare sub dumb_it_set_global_volume_zero_callback(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval callback as function(byval data as any ptr) as long, byval data as any ptr)
declare function dumb_it_callback_terminate(byval data as any ptr) as long
declare function dumb_it_callback_midi_block(byval data as any ptr, byval channel as long, byval midi_byte as ubyte) as long
/' dumb_*_mod*: restrict_ - OR these together '/

enum
	DUMB_MOD_RESTRICT_NO_15_SAMPLE = 1 shl 0
	/' Don't load 15 sample files,
	                                                  which have no identifying
	                                                  signature '/
	DUMB_MOD_RESTRICT_OLD_PATTERN_COUNT = 1 shl 1 /' Use old pattern counting method '/
end enum

declare function dumb_load_it(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_xm(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_s3m(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_stm(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_mod(byval filename as const zstring ptr, byval restrict_ as long) as DUH ptr
declare function dumb_load_ptm(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_669(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_psm(byval filename as const zstring ptr, byval subsong as long) as DUH ptr
declare function dumb_load_old_psm(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_mtm(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_riff(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_asy(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_amf(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_okt(byval filename as const zstring ptr) as DUH ptr
declare function dumb_read_it(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_xm(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_s3m(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_stm(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_mod(byval f as DUMBFILE ptr, byval restrict_ as long) as DUH ptr
declare function dumb_read_ptm(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_669(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_psm(byval f as DUMBFILE ptr, byval subsong as long) as DUH ptr
declare function dumb_read_old_psm(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_mtm(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_riff(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_asy(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_amf(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_okt(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_load_it_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_xm_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_s3m_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_stm_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_mod_quick(byval filename as const zstring ptr, byval restrict_ as long) as DUH ptr
declare function dumb_load_ptm_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_669_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_psm_quick(byval filename as const zstring ptr, byval subsong as long) as DUH ptr
declare function dumb_load_old_psm_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_mtm_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_riff_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_asy_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_amf_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_load_okt_quick(byval filename as const zstring ptr) as DUH ptr
declare function dumb_read_it_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_xm_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_s3m_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_stm_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_mod_quick(byval f as DUMBFILE ptr, byval restrict_ as long) as DUH ptr
declare function dumb_read_ptm_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_669_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_psm_quick(byval f as DUMBFILE ptr, byval subsong as long) as DUH ptr
declare function dumb_read_old_psm_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_mtm_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_riff_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_asy_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_amf_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_okt_quick(byval f as DUMBFILE ptr) as DUH ptr
declare function dumb_read_any_quick(byval f as DUMBFILE ptr, byval restrict_ as long, byval subsong as long) as DUH ptr
declare function dumb_read_any(byval f as DUMBFILE ptr, byval restrict_ as long, byval subsong as long) as DUH ptr
declare function dumb_load_any_quick(byval filename as const zstring ptr, byval restrict_ as long, byval subsong as long) as DUH ptr
declare function dumb_load_any(byval filename as const zstring ptr, byval restrict_ as long, byval subsong as long) as DUH ptr
declare function dumb_it_build_checkpoints(byval sigdata as DUMB_IT_SIGDATA ptr, byval startorder as long) as clong
declare sub dumb_it_do_initial_runthrough(byval duh as DUH ptr)
declare function dumb_get_psm_subsong_count(byval f as DUMBFILE ptr) as long
declare function dumb_it_sd_get_song_message(byval sd as DUMB_IT_SIGDATA ptr) as const ubyte ptr
declare function dumb_it_sd_get_n_orders(byval sd as DUMB_IT_SIGDATA ptr) as long
declare function dumb_it_sd_get_n_samples(byval sd as DUMB_IT_SIGDATA ptr) as long
declare function dumb_it_sd_get_n_instruments(byval sd as DUMB_IT_SIGDATA ptr) as long
declare function dumb_it_sd_get_sample_name(byval sd as DUMB_IT_SIGDATA ptr, byval i as long) as const ubyte ptr
declare function dumb_it_sd_get_sample_filename(byval sd as DUMB_IT_SIGDATA ptr, byval i as long) as const ubyte ptr
declare function dumb_it_sd_get_instrument_name(byval sd as DUMB_IT_SIGDATA ptr, byval i as long) as const ubyte ptr
declare function dumb_it_sd_get_instrument_filename(byval sd as DUMB_IT_SIGDATA ptr, byval i as long) as const ubyte ptr
declare function dumb_it_sd_get_initial_global_volume(byval sd as DUMB_IT_SIGDATA ptr) as long
declare sub dumb_it_sd_set_initial_global_volume(byval sd as DUMB_IT_SIGDATA ptr, byval gv as long)
declare function dumb_it_sd_get_mixing_volume(byval sd as DUMB_IT_SIGDATA ptr) as long
declare sub dumb_it_sd_set_mixing_volume(byval sd as DUMB_IT_SIGDATA ptr, byval mv as long)
declare function dumb_it_sd_get_initial_speed(byval sd as DUMB_IT_SIGDATA ptr) as long
declare sub dumb_it_sd_set_initial_speed(byval sd as DUMB_IT_SIGDATA ptr, byval speed as long)
declare function dumb_it_sd_get_initial_tempo(byval sd as DUMB_IT_SIGDATA ptr) as long
declare sub dumb_it_sd_set_initial_tempo(byval sd as DUMB_IT_SIGDATA ptr, byval tempo as long)
declare function dumb_it_sd_get_initial_channel_volume(byval sd as DUMB_IT_SIGDATA ptr, byval channel as long) as long
declare sub dumb_it_sd_set_initial_channel_volume(byval sd as DUMB_IT_SIGDATA ptr, byval channel as long, byval volume as long)
declare function dumb_it_sr_get_current_order(byval sr as DUMB_IT_SIGRENDERER ptr) as long
declare function dumb_it_sr_get_current_row(byval sr as DUMB_IT_SIGRENDERER ptr) as long
declare function dumb_it_sr_get_global_volume(byval sr as DUMB_IT_SIGRENDERER ptr) as long
declare sub dumb_it_sr_set_global_volume(byval sr as DUMB_IT_SIGRENDERER ptr, byval gv as long)
declare function dumb_it_sr_get_tempo(byval sr as DUMB_IT_SIGRENDERER ptr) as long
declare sub dumb_it_sr_set_tempo(byval sr as DUMB_IT_SIGRENDERER ptr, byval tempo as long)
declare function dumb_it_sr_get_speed(byval sr as DUMB_IT_SIGRENDERER ptr) as long
declare sub dumb_it_sr_set_speed(byval sr as DUMB_IT_SIGRENDERER ptr, byval speed as long)

const DUMB_IT_N_CHANNELS = 64
const DUMB_IT_N_NNA_CHANNELS = 192
const DUMB_IT_TOTAL_CHANNELS = DUMB_IT_N_CHANNELS + DUMB_IT_N_NNA_CHANNELS
/' Channels passed to any of these functions are 0-based '/

declare function dumb_it_sr_get_channel_volume(byval sr as DUMB_IT_SIGRENDERER ptr, byval channel as long) as long
declare sub dumb_it_sr_set_channel_volume(byval sr as DUMB_IT_SIGRENDERER ptr, byval channel as long, byval volume as long)
declare function dumb_it_sr_get_channel_muted(byval sr as DUMB_IT_SIGRENDERER ptr, byval channel as long) as long
declare sub dumb_it_sr_set_channel_muted(byval sr as DUMB_IT_SIGRENDERER ptr, byval channel as long, byval muted as long)

type DUMB_IT_CHANNEL_STATE
	channel as long /' 0-based; meaningful for NNA channels '/
	sample as long /' 1-based; 0 if nothing playing, then other fields undef '/
	freq as long /' in Hz '/
	volume as single /' 1.0 maximum; affected by ALL factors, inc. mixing vol '/
	pan as ubyte /' 0-64, 100 for surround '/
	subpan as byte /' use (pan + subpan/256.0f) or ((pan<<8)+subpan) '/
	filter_cutoff as ubyte /' 0-127    cutoff=127 AND resonance=0 '/
	filter_subcutoff as ubyte /' 0-255      -> no filters (subcutoff '/
	filter_resonance as ubyte /' 0-127        always 0 in this case) '/
	/' subcutoff only changes from zero if filter envelopes are in use. The
	     * calculation (filter_cutoff + filter_subcutoff/256.0f) gives a more
	     * accurate filter cutoff measurement as a float. It would often be more
	     * useful to use a scaled int such as ((cutoff<<8) + subcutoff).
	     '/
end type

/' Values of 64 or more will access NNA channels here. '/
declare sub dumb_it_sr_get_channel_state(byval sr as DUMB_IT_SIGRENDERER ptr, byval channel as long, byval state as DUMB_IT_CHANNEL_STATE ptr)
/' Signal Design Helper Values '/
/' Use pow(DUMB_SEMITONE_BASE, n) to get the 'delta' value to transpose up by
 * n semitones. To transpose down, use negative n.
 '/
const DUMB_SEMITONE_BASE = 1.059463094359295309843105314939748495817
/' Use pow(DUMB_QUARTERTONE_BASE, n) to get the 'delta' value to transpose up
 * by n quartertones. To transpose down, use negative n.
 '/
const DUMB_QUARTERTONE_BASE = 1.029302236643492074463779317738953977823
/' Use pow(DUMB_PITCH_BASE, n) to get the 'delta' value to transpose up by n
 * units. In this case, 256 units represent one semitone; 3072 units
 * represent one octave. These units are used by the sequence signal (SEQU).
 '/
const DUMB_PITCH_BASE = 1.000225659305069791926712241547647863626
/' Signal Design Function Types '/
type sigdata_t as any
type sigrenderer_t as any
type DUH_LOAD_SIGDATA as function(byval duh as DUH ptr, byval file as DUMBFILE ptr) as sigdata_t ptr
type DUH_START_SIGRENDERER as function(byval duh as DUH ptr, byval sigdata as sigdata_t ptr, byval n_channels as long, byval pos as clong) as sigrenderer_t ptr
type DUH_SIGRENDERER_SET_SIGPARAM as sub(byval sigrenderer as sigrenderer_t ptr, byval id as ubyte, byval value as clong)
type DUH_SIGRENDERER_GENERATE_SAMPLES as function(byval sigrenderer as sigrenderer_t ptr, byval volume as single, byval delta as single, byval size as clong, byval samples as sample_t ptr ptr) as clong
type DUH_SIGRENDERER_GET_CURRENT_SAMPLE as sub(byval sigrenderer as sigrenderer_t ptr, byval volume as single, byval samples as sample_t ptr)
type DUH_SIGRENDERER_GET_POSITION as function(byval sigrenderer as sigrenderer_t ptr) as clong
type DUH_END_SIGRENDERER as sub(byval sigrenderer as sigrenderer_t ptr)
type DUH_UNLOAD_SIGDATA as sub(byval sigdata as sigdata_t ptr)
/' Signal Design Function Registration '/

type DUH_SIGTYPE_DESC
	as clong type
	load_sigdata as DUH_LOAD_SIGDATA
	start_sigrenderer as DUH_START_SIGRENDERER
	sigrenderer_set_sigparam as DUH_SIGRENDERER_SET_SIGPARAM
	sigrenderer_generate_samples as DUH_SIGRENDERER_GENERATE_SAMPLES
	sigrenderer_get_current_sample as DUH_SIGRENDERER_GET_CURRENT_SAMPLE
	sigrenderer_get_position as DUH_SIGRENDERER_GET_POSITION
	end_sigrenderer as DUH_END_SIGRENDERER
	unload_sigdata as DUH_UNLOAD_SIGDATA
end type

declare sub dumb_register_sigtype(byval desc as DUH_SIGTYPE_DESC ptr)
declare function duh_add_signal(byval duh as DUH ptr, byval desc as DUH_SIGTYPE_DESC ptr, byval sigdata as sigdata_t ptr) as long
' Decide where to put these functions; new heading?
declare function duh_get_raw_sigdata(byval duh as DUH ptr, byval sig as long, byval type as clong) as sigdata_t ptr
declare function duh_encapsulate_raw_sigrenderer(byval vsigrenderer as sigrenderer_t ptr, byval desc as DUH_SIGTYPE_DESC ptr, byval n_channels as long, byval pos as clong) as DUH_SIGRENDERER ptr
declare function duh_get_raw_sigrenderer(byval sigrenderer as DUH_SIGRENDERER ptr, byval type as clong) as sigrenderer_t ptr
/' Standard Signal Types '/
' void dumb_register_sigtype_sample(void);
/' Sample Buffer Allocation Helpers '/
declare function allocate_sample_buffer(byval n_channels as long, byval length as clong) as sample_t ptr ptr
declare sub destroy_sample_buffer(byval samples as sample_t ptr ptr)
/' Silencing Helper '/
declare sub dumb_silence(byval samples as sample_t ptr, byval length as clong)
/' Click Removal Helpers '/
declare function dumb_create_click_remover() as DUMB_CLICK_REMOVER ptr
declare sub dumb_record_click(byval cr as DUMB_CLICK_REMOVER ptr, byval pos as clong, byval step as sample_t)
declare sub dumb_remove_clicks(byval cr as DUMB_CLICK_REMOVER ptr, byval samples as sample_t ptr, byval length as clong, byval step as long, byval halflife as single)
declare function dumb_click_remover_get_offset(byval cr as DUMB_CLICK_REMOVER ptr) as sample_t
declare sub dumb_destroy_click_remover(byval cr as DUMB_CLICK_REMOVER ptr)
declare function dumb_create_click_remover_array(byval n as long) as DUMB_CLICK_REMOVER ptr ptr
declare sub dumb_record_click_array(byval n as long, byval cr as DUMB_CLICK_REMOVER ptr ptr, byval pos as clong, byval step as sample_t ptr)
declare sub dumb_record_click_negative_array(byval n as long, byval cr as DUMB_CLICK_REMOVER ptr ptr, byval pos as clong, byval step as sample_t ptr)
declare sub dumb_remove_clicks_array(byval n as long, byval cr as DUMB_CLICK_REMOVER ptr ptr, byval samples as sample_t ptr ptr, byval length as clong, byval halflife as single)
declare sub dumb_click_remover_get_offset_array(byval n as long, byval cr as DUMB_CLICK_REMOVER ptr ptr, byval offset as sample_t ptr)
declare sub dumb_destroy_click_remover_array(byval n as long, byval cr as DUMB_CLICK_REMOVER ptr ptr)
/' Resampling Helpers '/

const DUMB_RQ_ALIASING = 0
const DUMB_RQ_BLEP = 1
const DUMB_RQ_LINEAR = 2
const DUMB_RQ_BLAM = 3
const DUMB_RQ_CUBIC = 4
const DUMB_RQ_FIR = 5
const DUMB_RQ_N_LEVELS = 6
extern dumb_resampling_quality as long /' This specifies the default '/
declare sub dumb_it_set_resampling_quality(byval sigrenderer as DUMB_IT_SIGRENDERER ptr, byval quality as long)
/' This overrides it '/
type DUMB_RESAMPLER as DUMB_RESAMPLER_
type DUMB_RESAMPLE_PICKUP as sub(byval resampler as DUMB_RESAMPLER ptr, byval data as any ptr)

union DUMB_RESAMPLER_x
	x24(0 to (3 * 2) - 1) as sample_t
	x16(0 to (3 * 2) - 1) as short
	x8(0 to (3 * 2) - 1) as byte
end union

type DUMB_RESAMPLER_
	src as any ptr
	pos as clong
	subpos as long
	start as clong
	as clong end
	dir as long
	pickup as DUMB_RESAMPLE_PICKUP
	pickup_data as any ptr
	quality as long
	/' Everything below this point is internal: do not use. '/
	x as DUMB_RESAMPLER_x
	overshot as long
	fir_resampler_ratio as double
	fir_resampler(0 to 1) as any ptr
end type

type DUMB_VOLUME_RAMP_INFO
	volume as single
	delta as single
	target as single
	mix as single
	declick_stage as ubyte
end type

declare sub dumb_reset_resampler(byval resampler as DUMB_RESAMPLER ptr, byval src as sample_t ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long)
declare function dumb_start_resampler(byval src as sample_t ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long) as DUMB_RESAMPLER ptr
declare function dumb_resample_1_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_1_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_2_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_2_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare sub dumb_resample_get_current_sample_1_1(byval resampler as DUMB_RESAMPLER ptr, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_1_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_2_1(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_2_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_end_resampler(byval resampler as DUMB_RESAMPLER ptr)
declare sub dumb_reset_resampler_16(byval resampler as DUMB_RESAMPLER ptr, byval src as short ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long)
declare function dumb_start_resampler_16(byval src as short ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long) as DUMB_RESAMPLER ptr
declare function dumb_resample_16_1_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_16_1_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_16_2_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_16_2_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare sub dumb_resample_get_current_sample_16_1_1(byval resampler as DUMB_RESAMPLER ptr, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_16_1_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_16_2_1(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_16_2_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_end_resampler_16(byval resampler as DUMB_RESAMPLER ptr)
declare sub dumb_reset_resampler_8(byval resampler as DUMB_RESAMPLER ptr, byval src as byte ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long)
declare function dumb_start_resampler_8(byval src as byte ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long) as DUMB_RESAMPLER ptr
declare function dumb_resample_8_1_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_8_1_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_8_2_1(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_8_2_2(byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare sub dumb_resample_get_current_sample_8_1_1(byval resampler as DUMB_RESAMPLER ptr, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_8_1_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_8_2_1(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_8_2_2(byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_end_resampler_8(byval resampler as DUMB_RESAMPLER ptr)
declare sub dumb_reset_resampler_n(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval src as any ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long)
declare function dumb_start_resampler_n(byval n as long, byval src as any ptr, byval src_channels as long, byval pos as clong, byval start as clong, byval end as clong, byval quality as long) as DUMB_RESAMPLER ptr
declare function dumb_resample_n_1_1(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_n_1_2(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_n_2_1(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare function dumb_resample_n_2_2(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval dst as sample_t ptr, byval dst_size as clong, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval delta as single) as clong
declare sub dumb_resample_get_current_sample_n_1_1(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval volume as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_n_1_2(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_n_2_1(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_resample_get_current_sample_n_2_2(byval n as long, byval resampler as DUMB_RESAMPLER ptr, byval volume_left as DUMB_VOLUME_RAMP_INFO ptr, byval volume_right as DUMB_VOLUME_RAMP_INFO ptr, byval dst as sample_t ptr)
declare sub dumb_end_resampler_n(byval n as long, byval resampler as DUMB_RESAMPLER ptr)
/' This sets the default panning separation for hard panned formats,
   or for formats with default panning information. This must be set
   before using any readers or loaders, and is not really thread safe. '/

extern dumb_it_default_panning_separation as long /' in percent, default 25 '/
/' DUH Construction '/
declare function make_duh(byval length as dumb_off_t, byval n_tags as long, byval tag as const zstring const ptr ptr, byval n_signals as long, byval desc as DUH_SIGTYPE_DESC ptr ptr, byval sigdata as sigdata_t ptr ptr) as DUH ptr
declare sub duh_set_length(byval duh as DUH ptr, byval length as dumb_off_t)

end extern

#endif ' NO_MOD

#endif ' __DUMB_BI__
