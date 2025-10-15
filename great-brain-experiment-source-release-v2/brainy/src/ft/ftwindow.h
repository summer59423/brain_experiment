#ifndef _FTWINDOW_H_
#define _FTWINDOW_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include "timer.h"
#include "gamebase.h"
#include "ftgame.h"
#include "ftscoring.h"
#include <vector>

class TiXmlNode;




class Fruit : public Window
{
	ENTITY_IMPL(Fruit, Window, 315);

public:
	static Reference<Fruit> create(Vec2 pos, Vec2 size, float height, float time, int z, WeakReference<Entity> parent);

	virtual					~Fruit();

	virtual void			setup(float height, float time);

	virtual bool			update();
	virtual void			render();

	void					drop();

	void					setInformed() { mInformed = true; }
	void					setGoBadDelay(float delay) { mGoBad = true; mGoBadDelay = delay; }

	float					getTimeElapsed() { return ((float) (mFallTimer.getElapsed())) * 1000.0f; }

	void					pause() { mFallTimer.pause(); }
	void					unPause() { mFallTimer.resume(); }

	void					explode();


protected:
	Texture*			mFruitTexture;
	Texture*			mBadFruitTexture;
	Texture*			mInformedFruitTexture;
	Texture*			mSplatTexture;
	Texture*			mBadSplatTexture;
	Vec2				mStartPos;
	Timer				mFallTimer;
	float				mHeight;
	float				mGoBadDelay;
	bool				mInformed;
	bool				mGoBad;

	bool				mGoneBad;

	Timer				mGoBadTimer;

	float				mScale;
	float				mScaleMom;

	float				mRotationSpeed;
	float				mAngle;
};


class FTGameWindow : public GameWindow
{
	ENTITY_IMPL(FTGameWindow, GameWindow, 309);

public:
	enum eFTState
	{
		FT_STATE_GET_READY = 0,
		FT_STATE_WAITING,
		FT_STATE_DROPPING,
		FT_STATE_TRIAL_FINISH,
		FT_STATE_LEVEL_FINISH,
		FT_STATE_NONE
	};

	static const int		FT_MAX_DELAY = 600;

	static Reference<FTGameWindow> create();

	virtual					~FTGameWindow();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	void					setFTState(eFTState state);

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	void					readInputs();

	void					setFruitLost(WeakReference<Fruit> fruit);
	void					setTrialFailed();
	void					setTrialSucceeded();

	virtual void			onPause();
	virtual void			onUnpause();

protected:
	void					dropFruit();
	void					createFruit();


	eFTState				mFTState;
	Timer					mFTStateTimer;
	Timer					mTreeTimer;
	FTGameScoring::Trial	mTrial;

	WeakReference<Fruit>	mFruit[2];

	float					mInformedGoBadDelay;
	float					mUninformedGoBadDelay;

	float					mTouchTime;

	float					mInputWindow;

	int						mHandPos;

	bool					mSuccess;

	float					mElapsedTime;

	bool					mInformedHintShown;

	WeakReference<Button>	mTreeTop;

	Timer					mHintTimer;
};


#endif
