#ifndef _FRONTENDMODE_H_
#define _FRONTENDMODE_H_

#include "base.h"
#include "appmode.h"
#include "singleton.h"
#include "HTTPConnection.h"
#include "reference.h"
#include "button.h"
#include <vector>
#include "guicontrols.h"




class FrontEndMode : public AppMode, public Singleton<FrontEndMode>
{

public:


	FrontEndMode();
	virtual ~FrontEndMode();

	virtual void 	init();
	virtual void 	update();
	virtual void 	render();

protected:

	WeakReference<Button>		mYesButton;
	WeakReference<ScrollView>	mScrollView;
	WeakReference<Window>		mWindow;
	WeakReference<Slider>		mSlider;
	WeakReference<SelectBox>	mSelect;
	WeakReference<SelectBox>	mAgeSelect;
};


#endif

