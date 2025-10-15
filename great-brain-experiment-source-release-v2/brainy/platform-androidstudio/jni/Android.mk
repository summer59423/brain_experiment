# This is the main build script for The Great Brain Experiment

LOCAL_PATH:= $(call my-dir)

TARGET_ARCH := arm
APP_PLATFORM := android-26

ENGINE_PATH := ../../../engine/
GAME_PATH := ../../

# Some warnings are turned off here. Fixing them will come later.
WARNINGS := -Wno-nonportable-include-path -Wno-write-strings -Wno-switch

include $(CLEAR_VARS)

# Build libpng static library

APP_OPTIM := release
LOCAL_CFLAGS :=

APP_STL := c++_static


LOCAL_MODULE    := libpng141
LOCAL_C_INCLUDES := 
LOCAL_SRC_FILES :=	png.c \
	pngerror.c \
	pngget.c \
	pngmem.c \
	pngpread.c \
	pngread.c \
	pngrio.c \
	pngrtran.c \
	pngrutil.c \
	pngset.c \
	pngtrans.c \
	pngwio.c \
	pngwrite.c \
	pngwtran.c \
	pngwutil.c 
LOCAL_SRC_FILES := $(LOCAL_SRC_FILES:%=$(ENGINE_PATH)/src/libpng/%)
	
LOCAL_LDLIBS := -lz

include $(BUILD_STATIC_LIBRARY)

# End libpng static library

include $(CLEAR_VARS)

include $(ENGINE_PATH)filelist.mk

# Uncomment this line to use engine source. Comment it out to use prebuilt .a file.
#BUILD_ENGINE_FROM_SOURCE := 1

ifdef BUILD_ENGINE_FROM_SOURCE
###
# Build Engine Static Library
###
# This section builds the engine to a library .a file from source, when sources are available.
# When they are not, the second below this links in the binary library version.
# Once the library is linked, it must be copied manually into the engine in the /lib/<arch>/ folder
# before you can use the prebuilt option.

APP_PATH :=
APP_OPTIM := release

LOCAL_CPP_EXTENSION := .mm

SRCS :=	$(SRCS_ANDROID_PORT) $(SRCS_SYS)

# Switch from object files to source file names.  SDL build requires
# object names and generates source names, Android build system is
# the other way round.
SRCS := $(SRCS:%.o=%.mm)

LOCAL_MODULE    := libwhitebatengine
LOCAL_C_INCLUDES :=
LOCAL_SRC_FILES := $(SRCS)
ALL_INCLUDES := $(INCLUDE) $(INCLUDE_ANDROID)
LOCAL_CFLAGS    := -Wfatal-errors -x c++ $(ALL_INCLUDES) -O3 $(WARNINGS)
LOCAL_MODULE_PATH := $(ENGINE_PATH)/lib

LOCAL_STATIC_LIBRARIES := libpng141

include $(BUILD_STATIC_LIBRARY)

# End Build Engine Static Library
else
###
# Link Prebuilt Engine Static Library
###
# This section links the prebuilt .a file when engine sources are not available.

LOCAL_MODULE        := libwhitebatengine
LOCAL_SRC_FILES     := $(ENGINE_PATH)/lib/$(TARGET_ARCH_ABI)/libwhitebatengine.a
include $(PREBUILT_STATIC_LIBRARY)

endif

include $(CLEAR_VARS)


APP_STL := c++_static

APP_PATH := 

LOCAL_CPP_EXTENSION := .mm

include $(GAME_PATH)filelist.mk

SRCS_GAME := $(SRCS_GAME:%.o=$(GAME_PATH)%.o) 
INCLUDE_GAME := $(INCLUDE_GAME:-I%=-I$(GAME_PATH)%)
LOCAL_MODULE_PATH := ../frenzyAndroid/src/main/jniLibs
SRCS :=  $(SRCS_GAME) $(SRCS_TINYXML)

# Switch from object files to source file names.  SDL build requires
# object names and generates source names, Android build system is
# the other way round.
SRCS := $(SRCS:%.o=%.mm)

ALL_INCLUDES := $(INCLUDE) $(INCLUDE_ANDROID) $(INCLUDE_GAME)

APP_OPTIM := release

LOCAL_SRC_FILES := $(SRCS)
LOCAL_MODULE    := libgl2jni
LOCAL_CFLAGS    := -Wfatal-errors -x c++ $(ALL_INCLUDES) -O3 $(WARNINGS)
LOCAL_LDLIBS    := -llog -lz -lGLESv1_CM
LOCAL_MODULE_PATH := ../frenzyAndroid/src/main/jniLibs

LOCAL_STATIC_LIBRARIES := libpng141 c++_shared
LOCAL_WHOLE_STATIC_LIBRARIES := libwhitebatengine

include $(BUILD_SHARED_LIBRARY)
