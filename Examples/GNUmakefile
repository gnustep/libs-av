ifeq ($(GNUSTEP_MAKEFILES),)
GNUSTEP_MAKEFILES := $(shell gnustep-config --variable=GNUSTEP_MAKEFILES)
endif
include $(GNUSTEP_MAKEFILES)/common.make
SUBPROJECTS = VideoPlayer MIDIPlayer MP3Player
include $(GNUSTEP_MAKEFILES)/aggregate.make
