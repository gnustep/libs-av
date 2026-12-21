ifeq ($(GNUSTEP_MAKEFILES),)
GNUSTEP_MAKEFILES := $(shell gnustep-config --variable=GNUSTEP_MAKEFILES)
endif
include $(GNUSTEP_MAKEFILES)/common.make
APP_NAME = AVPlayer
AVPlayer_OBJC_FILES = main.m
AVPlayer_APPLICATION_ICON = AVPlayer.png
AVPlayer_RESOURCE_FILES = AVPlayer.png
ADDITIONAL_OBJCFLAGS += -I../..
LOCAL_AV_LIBRARY = $(abspath ../../AVFoundation/AVFoundation.framework/Versions/0)
ADDITIONAL_GUI_LIBS += -L$(LOCAL_AV_LIBRARY) -lAVFoundation
ADDITIONAL_LDFLAGS += -Wl,-rpath,$(LOCAL_AV_LIBRARY)
include $(GNUSTEP_MAKEFILES)/application.make
