#ifndef _MAIN_H_
#define _MAIN_H_

// Contains entry points exposed from application.

void init();
void update();
void render();
void onExit();
void onSuspend();
void onResume();
void onRegisterForNotifications(const void* tokenData, int tokenSize);
void processOptions();
bool isLargeScreenMode();
bool isIPadMode();

//#define CAPTURE
#define BUILD_NUMBER "1"
//#define LITE

#endif
