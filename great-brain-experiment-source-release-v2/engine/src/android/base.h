#ifndef _BASE_H_
#define _BASE_H_

#include <stdio.h>
#include <stdlib.h>
#include <string>

// OpenGL ES headers here!
#include <GLES/gl.h>
#include <GLES/glext.h>

// Android headers
#include <android/log.h>

#include "vector2.h"

// By sheer coincidence, Android SDK uses the same platform
// markers as me, so check if it's already defined before defining
#ifndef __ANDROID__
#define __ANDROID__
#endif

// These don't need to match when building on other platforms, all that matters is the the values
// for each platform are different
#define WINDOWS 0
#define MAC 1
#define IPHONE 2
#define CYGWIN 4
#define ANDROID_OS 5
#define PLATFORM ANDROID_OS

#define  LOG_TAG    "White Bat Engine"
#define  LOGI(...)  __android_log_print(ANDROID_LOG_INFO,LOG_TAG,__VA_ARGS__)
#define  LOGE(...)  __android_log_print(ANDROID_LOG_ERROR,LOG_TAG,__VA_ARGS__)

#define ASSERT_MSG(cond, msg) if (!(cond)) { debugPrintf("Assertion failed at %d in file %s: %s\n", __LINE__, __FILE__, msg); exit(1); }
#define ASSERT(cond) if (!(cond)) { debugPrintf("Assertion failed at %d in file %s\n", __LINE__, __FILE__); exit(1); }
//#define debugPrintf(...) LOGI(__VA_ARGS__)
#define ASSERT_M(cond, ...) if (!(cond)) { \
	debugPrintf("Assertion failed at %d in file %s\n", __LINE__, __FILE__);  \
	debugPrintf(__VA_ARGS__); exit(1); \
	}
#define debugPrintf(...) LOGI(__VA_ARGS__)


//#define FRAME_SKIP_OPTION

#define ABS(x) ((x) > 0? (x): -(x))

#ifndef MIN
#define MIN(a, b) ((a) < (b)? (a): (b))
#endif

#ifndef MAX
#define MAX(a, b) ((a) > (b)? (a): (b))
#endif

// Some handy types
typedef unsigned char u8;
typedef signed char s8;
typedef unsigned short int u16;
typedef signed short int s16;
typedef unsigned int u32;
typedef signed int s32;


namespace Base
{
	enum ePathType
	{
		PATH_TYPE_DATA = 0,
		PATH_TYPE_TEXTURE,

		PATH_TYPE_COUNT
	};

	enum eEvent
	{
		EVENT_NONE = 0,
		EVENT_INTERRUPTION_START,
		EVENT_INTERRUPTION_END,
		EVENT_QUIT_TO_OS
	};
	
	enum eKeyCode
	{
		KEY_BACK_BUTTON = 256
	};

		
	enum eTouchStage
	{
		TOUCH_STAGE_NONE = 0,
		TOUCH_STAGE_PRESSED,
		TOUCH_STAGE_HELD,
		TOUCH_STAGE_RELEASED
	};
	
    struct TouchInfo
	{
		int         touchId;
		Vec2        pos;
		eTouchStage stage;

		// private
		bool		touching;
		int			frame;
    };
	


	void init(int argc, char** argv);
	void setScreenSize(int width, int height);
	void setPhysicalScreenSize(int width, int height);

	void setGameDataPath(char* path, ePathType pathType);
	void setUserDataPath(char* path);

	void setFrameSkip(int skip); // only 1 or 2 supported
	int getFrameSkip();

	void endFrame();
	bool quitRequested();
	void terminate(int errorCode);

	bool isOptionEnabled(char* name);

	int getScreenWidth();
	int getScreenHeight();

	// FIXME: Do these:
	int getScreenOffsetX();
	int getScreenOffsetY();

	int getVirtualScreenWidth();
	int getVirtualScreenHeight();

	float getPixelScale();

	void setupProjection();

	void setVirtualScreenSize(int width, int height);
	int getVirtualOffsetX();
	int getVirtualOffsetY();
	
	inline std::string getCommandLineOption(std::string name) { return ""; }
    inline void setFullScreenEnable(bool en) { }

	const char* getDeviceName();


	void setWindowTitle(const char* title);


    // Input
    bool isTouchDown();       ///< Is the player touching now?
    bool isTouchPressed();    ///< Did the player start touching this frame?
    bool isTouchReleased();   ///< Did the player release this frame?

    int getTouchX();          ///< The finger X pos (while down)
    int getTouchY();          ///< The finger Y pos (while down)

	// On Android these get you the Android back button and others
	bool getKeyPressed(int key);
	bool getKeyHeld(int key);
	bool getKeyReleased(int key);

	// New style multi-touch code
	int getTouchCount();
	TouchInfo* getTouches();

	int getMillis();


	// Private function called from Java
	void setKeyState(int keyCode, bool state);
	void setCurrentTime(int timeMs);
	
	
    // Files

	char* getFilePath(const char* fname, char* result, ePathType pathType = PATH_TYPE_DATA);
    FILE* fileOpen(const char* file, bool text = false, ePathType pathType = PATH_TYPE_DATA);
    FILE* fileOpenUserData(const char* file, bool text = false, bool forWriting = false);
    bool deleteUserData(const char* filename);

    int read(FILE* handle, int size, unsigned char* data);
    int write(FILE* handle, int size, unsigned char* data);
    int write(FILE* handle, int size, void* data);

    int close(FILE* handle);

    inline void textEntryStart(int x, int y) { }
    inline void textEntryFinish() { }
    void textEntryGetText(char* name, int maxLength);

    void startMusic(int track, bool loop = true);
    void stopMusic();
    void setMusicEnable(bool en);
    void setSoundEnable(bool en);

    bool isSoundEnabled();
    bool isMusicEnabled();


    // Openfeint
    void initSocial();
    void unlockSocialAchievement(const char* acheivementId);
    void launchSocialDashboard();
    void submitSocialHighScore(const char* leaderboardId, int score);

	// Events
	eEvent getEvent();
	void clearEvent();
	
	// Private function called by Java
	void addEvent(Base::eEvent event);
	

    // Open link in browser
    void openURL(char* url);


    // private
    void callStaticJavaMethod(char* className, char* functionName, char* signature, void* parameter);
    void setTouch(int x, int y, bool touch, int pointerId);

    // Android only
    void initOpenGL();		// Use to reinit after the game is placed in background
	void initDeviceName();
    
    // Graphics
    inline bool isNonPO2Supported() { return false; /* FIXME: Implement this */ }

		
	// Exit
	bool quitRequested();
	void requestExitToOS();

	// Popup announcements, currently used only for GREE achievements/leaderboards
	void setAnnouncementString(const char* announcement);
	const char* getAnnouncementString();
	void clearAnnouncementString();


	// Push notifications

    // A callback which is called when notification registration suceeeds or fails
    typedef void(*NotificationRegistrationCallback)(const void* tokenData, int tokenSize);

	// Notifications functions to be called from app
    void registerForNotifications(NotificationRegistrationCallback reg);
    std::string getReceivedNotificationData();
    void clearReceivedNotificationData();

	// Private
	void gcmRegistrationFinished(bool success, const char* token);
	void setPushNotificationData(const char* data);
	void setMovisensXSData(char* question, char* config, bool required);
    void getMovisesXSData(std::string& question, std::string& config, bool& required);
    std::string getMovisensXSConfigParameter(std::string param);
    void setMovisensXSResult(std::string& result);


	// Location services (fake)
	inline bool isLocationAvailable() { return false; }
	inline bool startLocationCollection() { return false; }
	inline void stopLocationCollection() { }
	inline bool isLocationCaptured() { return false; }
	inline Vec2 getDeviceLocation() { return Vec2(0.002f, 52.0f); }

	// Message box
	void showModalMessageDialog(const char* title, const char* message, const char* buttonText);

}


#endif

