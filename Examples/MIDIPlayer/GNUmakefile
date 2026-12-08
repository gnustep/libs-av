ifeq ($(GNUSTEP_MAKEFILES),)
GNUSTEP_MAKEFILES := $(shell gnustep-config --variable=GNUSTEP_MAKEFILES)
endif
include $(GNUSTEP_MAKEFILES)/common.make
APP_NAME = MIDIPlayer
MIDIPlayer_OBJC_FILES = main.m
MIDIPlayer_APPLICATION_ICON = MIDIPlayer.png
MIDIPlayer_RESOURCE_FILES = MIDIPlayer.png
ADDITIONAL_OBJCFLAGS += -I../..
LOCAL_AV_LIBRARY = $(abspath ../../AVFoundation/AVFoundation.framework/Versions/0)
ADDITIONAL_GUI_LIBS += -L$(LOCAL_AV_LIBRARY) -lAVFoundation
ADDITIONAL_LDFLAGS += -Wl,-rpath,$(LOCAL_AV_LIBRARY)
SDL_LIBS := $(shell pkg-config --libs sdl2 2>/dev/null)
ifneq ($(SDL_LIBS),)
ADDITIONAL_OBJCFLAGS += $(shell pkg-config --cflags sdl2) -DHAVE_SDL=1
ADDITIONAL_GUI_LIBS += $(SDL_LIBS)
endif
include $(GNUSTEP_MAKEFILES)/application.make
