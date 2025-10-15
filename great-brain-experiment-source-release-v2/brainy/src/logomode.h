#ifndef _LOGOMODE_H_
#define _LOGOMODE_H_

#include "base.h"
#include "appmode.h"
#include "singleton.h"
#include "graphics.h"
#include "timer.h"

class LogoMode : public AppMode, public Singleton<LogoMode>
{

public:


	LogoMode();
	virtual ~LogoMode();

	virtual void 	init();
	virtual void 	update();
	virtual void 	render();

protected:
	Texture*		mLogoTexture;
	bool			mStartedFadeOut;
	bool			mLoaded;
	Timer			mTimer;

};



#endif
