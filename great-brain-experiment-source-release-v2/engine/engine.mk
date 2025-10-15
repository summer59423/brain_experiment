


CC := g++

-include $(ENGINE_PATH)/filelist.mk 



SRCS := $(SRCS_SDL_PORT) $(SRCS_SYS) $(SRCS_GAME)

LDPATH :=

# Mistake, the line below seems to be overwritten? 
CFLAGS := -I/usr/include -I/usr/local/include -mno-cygwin \
	-Dmain=SDL_main -mno-cygwin -DPLATFORM=$(PLATFORM)
	
	

ifeq ($(USE_BOX2D),1)
	SRCS += $(SRCS_BOX2D)
	CFLAGS_DEFS += -DUSE_BOX2D
endif

ifeq ($(USE_TINYXML),1)
	SRCS += $(SRCS_TINYXML)
	CFLAGS_DEFS += -DUSE_TINYXML
endif

OBJECTS := $(SRCS:%.o=$(BUILDDIR)%.o) 
DEPENDENCIES := $(SRCS:%.o=$(BUILDDIR)%.d)




ifeq ($(PLATFORM),LINUX)
	LDFLAGS := -lm -lGL -lz -lpng -lglut -lSDL -lstdc++
	CFLAGS := $(INCLUDE_GAME)
endif

ifeq ($(PLATFORM),CYGWIN)
	LDFLAGS := -L/usr/local/lib -lz -lpng -lSDL -lSDLmain -lglu32 -lopengl32
	CFLAGS := $(INCLUDE_GAME) -DWIN32
endif

ifeq ($(PLATFORM),MINGW)

# OK:
#	LDFLAGS := -L/usr/local/lib -mno-cygwin -lz -lpng -lmingw32 -lSDLmain -lSDL -lglu32 -lopengl32


	LDFLAGS := -L/usr/local/lib -L./libpng -mno-cygwin -lpng12.dll -lz -lmingw32 -lSDLmain -lSDL -lglu32 -lopengl32

#	LDFLAGS := -mno-cygwin -lmingw32 -lSDLmain -lz -lpng -lSDL -lglu32 -lopengl32
	CFLAGS += -I/usr/include/mingw -I./libpng/libpng12 $(INCLUDE_GAME) -D_GLIBCXX_USE_C99_CHECK
	
	
endif

ifeq ($(BUILD),DEBUG)
	CFLAGS += -g -O0
endif

ifeq ($(BUILD),RELEASE)
	CFLAGS += -O2
endif 

CFLAGS += -Wreturn-type -D__SDL__ $(USER_CFLAGS) $(CFLAGS_DEFS)

all:	$(SRCS)
	@echo Linking $(OUTPUT).exe...
	@g++ -o $(OUTPUT) $(OBJECTS) $(LDFLAGS)
	@echo Finished Building. Platform: $(PLATFORM). Build: $(BUILD).

clean:
	rm $(OBJECTS) $(DEPENDENCIES)
	rmdir build

-include $(DEPENDENCIES)

%.o:	%.cpp
	@echo Building $(notdir $<)...
	@mkdir -p $(dir $(BUILDDIR)$@)
	$(CC) -MD -c -o $(BUILDDIR)$@ $< $(CFLAGS) $(INCLUDE) $(INCLUDE_SDL)
	
%.o:	%.mm
	@echo Building $(notdir $<)...
	@mkdir -p $(dir $(BUILDDIR)$@)
	$(CC) -MD -x c++ -c -o $(BUILDDIR)$@ $< $(CFLAGS) $(INCLUDE) $(INCLUDE_SDL)
	


 