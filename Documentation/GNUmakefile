# Copyright (C) 2026 Free Software Foundation, Inc.
# SPDX-License-Identifier: LGPL-2.0-or-later
#
# Author: Gregory Casamento <greg.casamento@gmail.com>
#
# This file is part of GNUstep.

ifeq ($(GNUSTEP_MAKEFILES),)
 GNUSTEP_MAKEFILES := $(shell gnustep-config --variable=GNUSTEP_MAKEFILES)
endif
ifeq ($(GNUSTEP_MAKEFILES),)
 $(error You need to set GNUSTEP_MAKEFILES before generating documentation!)
endif

include $(GNUSTEP_MAKEFILES)/common.make

VERSION = 0.1
PACKAGE_NAME = AVFoundation
DOCUMENT_NAME = AVFoundation

# Keep generated files separate from the hand-written framework introduction.
AVFoundation_AGSDOC_LOCAL_DIR = AVFoundation
AVFoundation_AGSDOC_INSTALL_BUNDLE = Reference
AVFoundation_DOC_INSTALL_DIR = Developer/AVFoundation

# Include new public headers automatically, excluding private backend hooks.
AVFoundation_AGSDOC_FILES = AVFoundation.gsdoc \
  $(filter-out %Private.h,$(wildcard ../AVFoundation/*.h))

AVFoundation_AGSDOC_FLAGS = \
  -MakeFrames NO \
  -HeaderDirectory ../AVFoundation \
  -SourceDirectory ../AVFoundation \
  -Declared AVFoundation \
  -IndexFile AVFoundation \
  -ConstantsTemplate TypesAndConstants \
  -FunctionsTemplate Functions \
  -MacrosTemplate Functions \
  -TypedefsTemplate TypesAndConstants \
  -VariablesTemplate TypesAndConstants \
  -Up AVFoundation

include $(GNUSTEP_MAKEFILES)/documentation.make
