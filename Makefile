export THEOS_DEVICE_IP = localhost
ARCHS = armv7 arm64

ifeq ($(THEOS_CURRENT_ARCH),armv7)
	TARGET = iphone:clang:10.3:6.0
else
	TARGET = iphone:clang:14.5:7.0
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = RadialRingLegacy

RadialRingLegacy_FILES = Tweak.xm
RadialRingLegacy_CFLAGS = -fobjc-arc -fno-modules -fno-exceptions -Wno-deprecated-declarations -Wno-deprecated-module-dot-map -Wno-unguarded-availability-new
RadialRingLegacy_FRAMEWORKS = UIKit QuartzCore CoreGraphics Foundation
RadialRingLegacy_LIBRARIES = objc

ifeq ($(THEOS_CURRENT_ARCH),armv7)
	RadialRingLegacy_LDFLAGS = -Wl,-ld_classic -Wl,-undefined,dynamic_lookup -Wl,-w
else
	RadialRingLegacy_LDFLAGS = -Wl,-ld_classic
endif

include $(THEOS_MAKE_PATH)/tweak.mk
