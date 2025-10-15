#ifndef _RHWINDOW_H_
#define _RHWINDOW_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include "timer.h"
#include "gamebase.h"
#include "rhgame.h"
#include "guicontrols.h"
#include <vector>

class TiXmlNode;


class RHHappinessWindow : public TransitionWindow
{
	ENTITY_IMPL(RHHappinessWindow, TransitionWindow, 310);


public:
	static const int EVENT_TYPE_FINISHED = 500;

	static Reference<RHHappinessWindow> create(WeakReference<Entity> parent, float happinessStart);

	virtual					~RHHappinessWindow();

	virtual void			setup(float happinessStart);

	virtual bool			update();
	virtual void			render();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	float					getHappiness() { return mSlider.lock()->getValue(); }


protected:
	WeakReference<Slider>			mSlider;
	WeakReference<Button>			mButton;
};



class Spinner : public Window
{
	ENTITY_IMPL(Spinner, Window, 387);

public:
	static const int EVENT_SPIN = 600;
	static const int EVENT_SPIN_FINISH = 601;

	static Reference<Spinner> create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent);

	enum eSide
	{
		SIDE_LEFT = 0,
		SIDE_RIGHT
	};

	virtual					~Spinner();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	void					setValues(int left, int right);

	eSide					getCurrentSide();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	static void				prizeText(char* str, int amount, bool gain);

	void					setValueEmpty(bool en);

	float					getAngle();			///< Returns the current angle of the spinner (in radians)

	bool					getDirection();		///< Returns true if the spinner spun clockwise, false if anticlocwise

protected:
	Texture*				mSpinner;

	SoundHandle				mSound;

	int						mValueLeft;
	int						mValueRight;

	bool					mValueEmpty;
	bool					mSpinFinish;

	float					mBounceScale;

	Vec2					mSpinnerMiddle;

	float					mVelocity;

	float					mAngle;

	bool					mSpinning;

	bool					mDirectionRight;

	Timer					mSpinVarianceTimer;
};



class RHGameWindow : public GameWindow, public TimerHandler
{
	ENTITY_IMPL(RHGameWindow, GameWindow, 309);

public:
	enum eRHState
	{
		RH_STATE_INPUT = 0,
		RH_STATE_SPINNING,
		RH_STATE_SPINNER_RESULT,
		RH_STATE_REWARD_RESULT,
		RH_STATE_TRIAL_FINISH,
		RH_STATE_SHOW_WINDOW,
		RH_STATE_GAME_FINISHED,
		RH_STATE_NONE
	};

	enum eSection
	{
		SECTION_NONE = 0,
		SECTION_RISK,
		SECTION_REWARD
	};

	static Reference<RHGameWindow> create();

	virtual					~RHGameWindow();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	void					setTrial(RHGameScoring::Trial& trial);

	void					setRHState(eRHState state);

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual void			onPause();
	virtual void			onUnpause();

	virtual void			timerExpired(Timer* timer, int category, void* data);

	virtual void			exitGame(bool defaultBehaviour = true);

protected:

	void					startFlashing();
	void					stopFlashing();
	void					setScreenFade(eSection section);


	eRHState				mRHState;
	Timer					mRHStateTimer;

	RHGameScoring::Trial*	mTrial;

	WeakReference<Spinner>	mSpinner;
	WeakReference<Button>	mRewardButton;

	int						mTransferScore;

	eSection				mFadeSection;
	Timer					mFadeTimer;

	Timer					mFlashTimer;
	eSection				mFlashSection;
};


#endif
