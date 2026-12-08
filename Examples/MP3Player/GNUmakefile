ifeq ($(GNUSTEP_MAKEFILES),)
GNUSTEP_MAKEFILES := $(shell gnustep-config --variable=GNUSTEP_MAKEFILES)
endif
include $(GNUSTEP_MAKEFILES)/common.make
APP_NAME = MP3Player
MP3Player_OBJC_FILES = main.m
MP3Player_APPLICATION_ICON = MP3Player.png
MP3Player_RESOURCE_FILES = MP3Player.png
ADDITIONAL_OBJCFLAGS += -I../..
LOCAL_AV_LIBRARY = $(abspath ../../AVFoundation/AVFoundation.framework/Versions/0)
ADDITIONAL_GUI_LIBS += -L$(LOCAL_AV_LIBRARY) -lAVFoundation
ADDITIONAL_LDFLAGS += -Wl,-rpath,$(LOCAL_AV_LIBRARY)
include $(GNUSTEP_MAKEFILES)/application.make
