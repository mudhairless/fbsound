# build options:
#   FBC            name of the fbc compiler
#   CMD_MKDIR      command for making directories
#   CMD_RM         command for removing files and directories
#   CMD_ECHO       command for printing text
#   FBCFLAGS       for options passed to fbc compiler
#   DEBUG=1        generate debug information
#   TARGET=win32   build for win32 x86
#   TARGET=win64   build for win32 x86_64
#   TARGET=lin32   build for linux x86
#   TARGET=lin64   build for linux x86_64
#   SHARED=1       build as shared libraries, and set the usage for tests
#
# compile options that control building of tests
#   -d FBSOUND_USE_DYNAMIC
#   -d FBSOUND_USE_STATIC
#

# Shell commands run on the host while fbc does the cross compiling to TARGET.
# Detect the host once so this makefile works from Windows (cmd.exe, MSYS,
# Git Bash) and from Linux, regardless of TARGET.
ifeq ($(OS),Windows_NT)
    HOST_OS := windows
else
    HOST_OS := $(shell uname -s 2>/dev/null)
    ifneq (,$(filter MINGW% MSYS% CYGWIN%,$(HOST_OS)))
        HOST_OS := windows
    else
        HOST_OS := unix
    endif
endif

FBC = fbc
ifeq ($(HOST_OS),windows)
    CMD_MKDIR = mkdir.exe
    CMD_RM    = rm.exe
    CMD_ECHO  = @printf.exe "%s\r\n"
else
    CMD_MKDIR = mkdir
    CMD_RM    = rm
    CMD_ECHO  = @echo
endif

FBCFLAGS += -w pedantic -mt -gen gcc -asm intel
PICFLAGS :=
CXX ?= g++
AR ?= ar

-include config.mk

# Every build artifact depends on config.mk so changing local options
# rebuilds everything instead of leaving objects built with stale flags.
CONFIG_MK := $(wildcard config.mk)

ifdef DEBUG
    FBCFLAGS += -g
endif

SRCDIR := ./src
LIBDIR := ./lib/$(TARGET)
BINDIR := ./bin/$(TARGET)
INCDIR := ./inc
TSTDIR := ./tests
CSIDDIR := ./third_party/csid

ifeq ($(TARGET),win32)
    FBCFLAGS += -target win32 -arch 686
    TARGET_OS := win32
    TARGET_CPU := x86
    BITS := 32
else ifeq ($(TARGET),win64)
    FBCFLAGS += -target win64 -arch x86_64
    TARGET_OS := win32
    TARGET_CPU := x86_64
    BITS := 64
else ifeq ($(TARGET),lin32)
    FBCFLAGS += -target linux -arch 686
    TARGET_OS := linux
    TARGET_CPU := x86
    BITS := 32
else ifeq ($(TARGET),lin64)
    FBCFLAGS += -target linux -arch x86_64
    PICFLAGS := -pic
    TARGET_OS := linux
    TARGET_CPU := x86_64
    BITS := 64
else
    $(error need TARGET=win32|win64|lin32|lin64)
endif

FBCFLAGS += -i $(INCDIR)

INC_HDRS := $(wildcard $(INCDIR)/*.bi)
INC_HDRS += $(wildcard $(INCDIR)/fbsound/*.bi)
SRC_HDRS := $(wildcard $(SRCDIR)/*.bi)
TST_HDRS := $(wildcard $(TSTDIR)/*.bi)
BUILD_DEPS := $(INC_HDRS) $(SRC_HDRS) $(CONFIG_MK)

COMMON_LIBS := $(LIBDIR)/libfbscpu.a $(LIBDIR)/libfbsdsp.a

# Everything that can be produced for this TARGET, so clean also removes
# artifacts left behind after switching between static and shared builds.
ALL_TARGETS := $(COMMON_LIBS) $(LIBDIR)/libfbsound.a $(LIBDIR)/libcsid.a
ifeq ($(TARGET_OS),win32)
    ALL_TARGETS += \
        $(BINDIR)/fbsound-$(BITS).dll \
        $(BINDIR)/fbsound-ds-$(BITS).dll \
        $(BINDIR)/fbsound-mm-$(BITS).dll
else ifeq ($(TARGET_OS),linux)
    ALL_TARGETS += \
        $(BINDIR)/libfbsound-$(BITS).so \
        $(BINDIR)/libfbsound-pipewire-$(BITS).so \
        $(BINDIR)/libfbsound-alsa-$(BITS).so
endif

TARGETS :=

ifeq ($(TARGET_OS),win32)
    ifdef SHARED
        FBCFLAGS += -d FBSOUND_USE_DYNAMIC
        LIB_TARGETS := \
            $(BINDIR)/fbsound-$(BITS).dll \
            $(BINDIR)/fbsound-ds-$(BITS).dll \
            $(BINDIR)/fbsound-mm-$(BITS).dll
    else
        FBCFLAGS += -d FBSOUND_USE_STATIC
        SRC_SRCS := \
            $(SRCDIR)/fbsound.bas \
            $(SRCDIR)/plug-static.bas \
            $(SRCDIR)/plug-mm.bas \
            $(SRCDIR)/plug-ds.bas
    endif
else ifeq ($(TARGET_OS),linux)
    ifdef SHARED
        FBCFLAGS += -d FBSOUND_USE_DYNAMIC
        LIB_TARGETS := \
            $(BINDIR)/libfbsound-$(BITS).so \
            $(BINDIR)/libfbsound-pipewire-$(BITS).so \
            $(BINDIR)/libfbsound-alsa-$(BITS).so
    else
        FBCFLAGS += -d FBSOUND_USE_STATIC
        SRC_SRCS := \
            $(SRCDIR)/fbsound.bas \
            $(SRCDIR)/plug-static.bas \
            $(SRCDIR)/plug-pipewire.bas \
            $(SRCDIR)/plug-alsa.bas
    endif
endif

TARGETS := $(COMMON_LIBS) $(LIB_TARGETS) $(LIBDIR)/libcsid.a
ifndef SHARED
    TARGETS += $(LIBDIR)/libfbsound.a
endif

# Native executable naming follows the target OS: Windows uses .exe, while
# Linux executables are normally left without an extension.
ifeq ($(TARGET_OS),win32)
    EXE_EXT := .exe
else
    EXE_EXT :=
endif

ALL_TEST_SRCS := $(wildcard $(TSTDIR)/*.bas)

# Tests that call APIs hidden by a NO_* option can't compile with that
# option set, so leave them out of the tests target.
TEST_FEATURE_API := \
    NO_MP3=fbs_[a-z0-9_]*mp3 \
    NO_MOD=fbs_[a-z0-9_]*mod \
    NO_SID=fbs_[a-z0-9_]*sid \
    NO_OGG=fbs_[a-z0-9_]*ogg \
    NO_3D=fbs_[a-z0-9_]*3d \
    NO_DSP=fbs_[a-z0-9_]*masterfilter \
    NO_CALLBACK=fbs_[a-z0-9_]*callback \
    NO_PITCHSHIFT=fbs_[a-z0-9_]*pitchshift \
    NOPITCHSHIFT=fbs_[a-z0-9_]*pitchshift

DISABLED_OPTIONS := $(filter NO_%,$(subst -d ,,$(FBCFLAGS)))

SKIP_TESTS :=
$(foreach pair,$(TEST_FEATURE_API),$(eval \
    $(if $(filter $(firstword $(subst =, ,$(pair))),$(DISABLED_OPTIONS)), \
        SKIP_TESTS += $(shell grep -liE '$(word 2,$(subst =, ,$(pair)))' $(ALL_TEST_SRCS) 2>/dev/null))))

TEST_SRCS := $(filter-out $(SKIP_TESTS),$(ALL_TEST_SRCS))
TEST_EXES := $(patsubst %.bas,%$(EXE_EXT),$(TEST_SRCS))
# clean covers every test, including the ones skipped by the current options.
TEST_EXES_ALL := $(sort \
                 $(patsubst %.bas,%.exe,$(ALL_TEST_SRCS)) \
                 $(patsubst %.bas,%,$(ALL_TEST_SRCS)))

.PHONY : build
build : $(TARGETS)

.PHONY : tests
tests : build $(TEST_EXES)

$(LIBDIR) $(BINDIR) :
	$(CMD_MKDIR) -p $@

$(LIBDIR)/libfbscpu.a : $(SRCDIR)/fbscpu.bas $(BUILD_DEPS) | $(LIBDIR)
	$(FBC) $(FBCFLAGS) -lib $< -x $@

$(LIBDIR)/libfbsdsp.a : $(SRCDIR)/fbsdsp.bas $(BUILD_DEPS) | $(LIBDIR)
	$(FBC) $(FBCFLAGS) -lib $< -x $@

$(LIBDIR)/libfbsound.a : $(SRC_SRCS) $(BUILD_DEPS) | $(LIBDIR)
	$(FBC) $(FBCFLAGS) -lib $(SRC_SRCS) -x $@

ifeq ($(TARGET_OS),win32)
$(BINDIR)/fbsound-$(BITS).dll : $(SRCDIR)/fbsound.bas $(BUILD_DEPS) $(COMMON_LIBS) $(LIBDIR)/libcsid.a | $(BINDIR)
	$(FBC) $(FBCFLAGS) -dll $< -p $(LIBDIR) -x $@

$(BINDIR)/fbsound-ds-$(BITS).dll : $(SRCDIR)/plug-ds.bas $(CONFIG_MK) | $(BINDIR)
	$(FBC) $(FBCFLAGS) -dll $< -p $(LIBDIR) -x $@

$(BINDIR)/fbsound-mm-$(BITS).dll : $(SRCDIR)/plug-mm.bas $(CONFIG_MK) | $(BINDIR)
	$(FBC) $(FBCFLAGS) -dll $< -p $(LIBDIR) -x $@
else ifeq ($(TARGET_OS),linux)
$(BINDIR)/libfbsound-$(BITS).so : $(SRCDIR)/fbsound.bas $(BUILD_DEPS) $(COMMON_LIBS) $(LIBDIR)/libcsid.a | $(BINDIR)
	$(FBC) $(FBCFLAGS) $(PICFLAGS) -dylib $< -p $(LIBDIR) -x $@

$(BINDIR)/libfbsound-pipewire-$(BITS).so : $(SRCDIR)/plug-pipewire.bas $(BUILD_DEPS) | $(BINDIR)
	$(FBC) $(FBCFLAGS) $(PICFLAGS) -dylib $< -p $(LIBDIR) -x $@

$(BINDIR)/libfbsound-alsa-$(BITS).so : $(SRCDIR)/plug-alsa.bas $(CONFIG_MK) | $(BINDIR)
	$(FBC) $(FBCFLAGS) $(PICFLAGS) -dylib $< -p $(LIBDIR) -x $@
endif


ifeq ($(TARGET_OS),linux)
$(LIBDIR)/libcsidlight.o : $(CSIDDIR)/libcsidlight.cpp $(CSIDDIR)/libcsid.h $(CSIDDIR)/precalc.h $(CSIDDIR)/sidmemory.h $(CSIDDIR)/SIDConfig.h $(CONFIG_MK) | $(LIBDIR)
	$(CXX) -O2 -fno-exceptions -fno-rtti -fPIC -c $< -o $@
else ifeq ($(TARGET_OS),win32)
$(LIBDIR)/libcsidlight.o : $(CSIDDIR)/libcsidlight.cpp $(CSIDDIR)/libcsid.h $(CSIDDIR)/precalc.h $(CSIDDIR)/sidmemory.h $(CSIDDIR)/SIDConfig.h $(CONFIG_MK) | $(LIBDIR)
	$(CXX) -O2 -fno-exceptions -fno-rtti -c $< -o $@
endif

$(LIBDIR)/libcsid.a : $(LIBDIR)/libcsidlight.o | $(LIBDIR)
	$(AR) rcs $@ $<

$(TSTDIR)/%$(EXE_EXT): $(TSTDIR)/%.bas $(TST_HDRS) $(CONFIG_MK) $(LIBDIR)/libcsid.a
	$(FBC) $(FBCFLAGS) $< -x $@

.PHONY : clean
clean : clean-build clean-tests

.PHONY : clean-build
clean-build :
	$(CMD_RM) -f $(ALL_TARGETS) $(LIBDIR)/libcsidlight.o

.PHONY : clean-tests
clean-tests :
	$(CMD_RM) -f $(TEST_EXES_ALL)
