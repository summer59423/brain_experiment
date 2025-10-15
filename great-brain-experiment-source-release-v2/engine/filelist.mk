
SRCS_SDL_PORT := src/sdl/base.o src/sdl/sound.o src/glee/GLee.o

SRCS_ANDROID_PORT = src/android/gl_code.o src/android/base.o src/android/sound.o  src/android/jnifunction.o\
					src/android/sample.o

SRCS_SYS := src/system/graphics.o src/system/appmode.o src/system/inifile.o \
			src/system/particle.o src/system/touchbutton.o src/system/vector2.o\
			src/system/inputcapture.o src/system/random.o src/system/resourcemanager.o\
			src/system/tilemap.o src/system/entitymanager.o src/system/fade.o src/system/button.o\
			src/system/rect2.o src/system/textmanager.o src/system/actions.o src/system/timer.o\
			src/system/textwindow.o src/system/httpconnection.o src/system/socialshare.o src/system/vertexbuffer.o
			
SRCS_BOX2D := src/Box2D/Collision/b2BroadPhase.o \
	src/Box2D/Collision/b2CollideCircle.o \
	src/Box2D/Collision/b2CollidePolygon.o \
	src/Box2D/Collision/b2Collision.o \
	src/Box2D/Collision/b2Distance.o \
	src/Box2D/Collision/b2DynamicTree.o \
	src/Box2D/Collision/b2TimeOfImpact.o \
	src/Box2D/Collision/Shapes/b2CircleShape.o \
	src/Box2D/Collision/Shapes/b2PolygonShape.o \
	src/Box2D/Common/b2BlockAllocator.o \
	src/Box2D/Common/b2Math.o \
	src/Box2D/Common/b2Settings.o \
	src/Box2D/Common/b2StackAllocator.o \
	src/Box2D/Dynamics/b2Body.o \
	src/Box2D/Dynamics/b2ContactManager.o \
	src/Box2D/Dynamics/b2Fixture.o \
	src/Box2D/Dynamics/b2Island.o \
	src/Box2D/Dynamics/b2World.o \
	src/Box2D/Dynamics/b2WorldCallbacks.o \
	src/Box2D/Dynamics/Contacts/b2CircleContact.o \
	src/Box2D/Dynamics/Contacts/b2Contact.o \
	src/Box2D/Dynamics/Contacts/b2ContactSolver.o \
	src/Box2D/Dynamics/Contacts/b2PolygonAndCircleContact.o \
	src/Box2D/Dynamics/Contacts/b2PolygonContact.o \
	src/Box2D/Dynamics/Contacts/b2TOISolver.o \
	src/Box2D/Dynamics/Joints/b2DistanceJoint.o \
	src/Box2D/Dynamics/Joints/b2FrictionJoint.o \
	src/Box2D/Dynamics/Joints/b2GearJoint.o \
	src/Box2D/Dynamics/Joints/b2Joint.o \
	src/Box2D/Dynamics/Joints/b2LineJoint.o \
	src/Box2D/Dynamics/Joints/b2MouseJoint.o \
	src/Box2D/Dynamics/Joints/b2PrismaticJoint.o \
	src/Box2D/Dynamics/Joints/b2PulleyJoint.o \
	src/Box2D/Dynamics/Joints/b2RevoluteJoint.o \
	src/Box2D/Dynamics/Joints/b2WeldJoint.o
			
SRCS_TINYXML := src/tinyxml/tinyxml.o \
 				src/tinyxml/tinyxmlparser.o \
 				src/tinyxml/tinyxmlerror.o \
 				src/tinyxml/tinystr.o
 				
SRCS_LIBPNG := 	src/libpng/png.o \
				src/libpng/pngerror.o \
				src/libpng/pngget.o \
				src/libpng/pngmem.o \
				src/libpng/pngpread.o \
				src/libpng/pngread.o \
				src/libpng/pngrio.o \
				src/libpng/pngset.o \
				src/libpng/pngtrans.o \
				src/libpng/pngwio.o \
				src/libpng/pngwrite.o \
				src/libpng/pngwtran.o \
				src/libpng/pngrtran.o \
				src/libpng/pngrutil.o \
				src/libpng/pngwutil.o 
	

 
INCLUDE += -I$(ENGINE_PATH)src/system -I$(ENGINE_PATH)src -I$(ENGINE_PATH)src/libpng
INCLUDE_SDL := -I$(ENGINE_PATH)src/sdl -I$(ENGINE_PATH)src/glee
INCLUDE_ANDROID := -I$(ENGINE_PATH)src/android

# Prefix $(ENGINE_PATH) to all source file names
SRCS_ANDROID_PORT := $(SRCS_ANDROID_PORT:%.o=$(ENGINE_PATH)%.o) 
SRCS_SDL_PORT := $(SRCS_SDL_PORT:%.o=$(ENGINE_PATH)%.o) 
SRCS_SYS := $(SRCS_SYS:%.o=$(ENGINE_PATH)%.o)
SRCS_BOX2D := $(SRCS_BOX2D:%.o=$(ENGINE_PATH)%.o)
SRCS_TINYXML := $(SRCS_TINYXML:%.o=$(ENGINE_PATH)%.o)
SRCS_LIBPNG := $(SRCS_LIBPNG:%.o=$(ENGINE_PATH)%.o)

 