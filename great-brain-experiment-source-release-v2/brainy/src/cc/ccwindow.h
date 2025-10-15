#ifndef _CCWINDOW_H_
#define _CCWINDOW_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include "timer.h"
#include "gamebase.h"
#include <vector>
#include "ccgame.h"
#include "frontendwindows.h"
#include "transform3dview.h"
#include "scorecounter.h"

class TiXmlNode;
class Transform3DView;
class Curve;

class Robot : public Entity
{
	ENTITY_IMPL(Robot, Entity, 3914);

public:
	enum eState
	{
		STATE_NEUTRAL = 0,
		STATE_ANGRY = 1,
		STATE_HAPPY = 2,

		STATE_MAX = 3
	};

	static Reference<Robot>			create(Vec2 pos, int robotNum, float z, WeakReference<Entity> parent);

	virtual							~Robot();

	virtual void					setup(int robotNum);

	virtual bool					update();
	virtual void					render();

	void							setState(eState state);

protected:
	Texture*						mRobotTex[STATE_MAX];

	static const int				mCoconutOffset[STATE_MAX];

	int								mRobotNum;

	eState							mState;
	eState							mNextState;

	Timer							mTimer;
};




class CurveButton : public Entity
{
	ENTITY_IMPL(CurveButton, Entity, 325);

	enum eState
	{
		STATE_NORMAL = 0,
		STATE_NEXT,
		STATE_CORRECT,
		STATE_INCORRECT
	};

public:
	enum eDifficulty
	{
		DIFF_EASY = 0,
		DIFF_HARD
	};

	static const int				EVENT_TRIGGERED = 998;

	static Reference<CurveButton>	create(Vec2 pos, int index, int size, WeakReference<Entity> parent);

	virtual							~CurveButton();

	virtual void					setup(int index);

	virtual bool					update();
	virtual void					render();

	void							setInputEnable(bool en) { mInputEnable = en; }

	void							setCorrect();
	void							setIncorrect();
	void							setNext();

	static void						startTimer(float time, TimerHandler* handler);
	static void						stopTimer();

	virtual bool					containsPoint(Vec2 pos);
	bool							touchBegan(Vec2 pos);

	int								getIndex() { return mIndex; }

protected:
	int								mIndex;
	bool							mInputEnable;
	eState							mState;
	Timer							mAnimTimer;
	Timer							mTimer;
	static Timer					mFailTimer;
};


class InputCurve : public Entity, TimerHandler
{
	ENTITY_IMPL(InputCurve, Entity, 324);

	static const int				MAX_BUTTONS = 16;

public:
	enum eState
	{
		STATE_SHOW = 0,
		STATE_WAITING_FOR_TOUCH,
		STATE_SWIPING,
		STATE_COMPLETE,
		STATE_FAILED
	};

	static const int				EVENT_SWIPE_SUCCEEDED = 456;
	static const int				EVENT_SWIPE_FAILED = 789;
	static const int				EVENT_SWIPE_STARTED = 7891;
	static const int				EVENT_BUTTON_PRESSED = 7982;


	static Reference<InputCurve>	create(Curve* curve, float timeLimit, float pointRadius, WeakReference<Entity> parent);

	virtual							~InputCurve();

	virtual void					setup(Curve* curve, float timeLimit, float pointRadius);

	virtual bool					update();
	virtual void					render();

	void							startInput();

	void							showBg();
	void							removeBg();

	eState							getState() { return mState; }

protected:
	void							timerExpired(Timer* timer, int category, void* data);
	void							failedInput();
	void							onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	Curve*							mCurve;
	WeakReference<CurveButton>		mCurveButton[MAX_BUTTONS];

	eState							mState;
	int								mNextButton;

	Timer							mTimer;
	float							mTimeLimit;

	Timer							mBgTimer;
	bool							mShowBg;

	Timer							mAnimTimer;
};


class Curve
{
	static const int NUM_POINTS = 200;

public:
	Curve();
	virtual ~Curve();

	void	init(float width, int numInputPoints, float angle);

	void	debugDraw(Vec2 scale, Vec2 offset);
	void	draw(Vec2 scale, Vec2 offset, float textureOffset);

	Vec2	getPosition(float val);
	Vec2	getInputPoint(int num);

	int		getNumInputPoints() { return mNumInputPoints; }

protected:
	Vec2	mPoint[NUM_POINTS];
	float	mScale;
	int		mNumInputPoints;
};


class Ball : public Entity
{
	ENTITY_IMPL(Ball, Entity, 323);

public:
	static const int EVENT_ARC_FINISHED = 345;

	static Reference<Ball>		create(Transform3DView* tansform3D, WeakReference<Entity> parent);

	virtual							~Ball();

	virtual void					setup(Transform3DView* tansform3D);

	virtual bool					update();
	virtual void					render();

	void							setPos3D(float x, float y, float z);
	void							startArc(Curve* curve, float time, float finalX, float finalY, float finalZ);
	void							startLine(float velX, float velY, float velZ, float time);

protected:
	Transform3DView*				mTransform3D;	

	float							mBallX;
	float							mBallY;
	float							mBallZ;

	Timer							mTimer;

	Curve*							mCurve;

	float							mFinalX;
	float							mFinalY;
	float							mFinalZ;

	float							mStartX;
	float							mStartY;
	float							mStartZ;

	float							mVelX;
	float							mVelY;
	float							mVelZ;

	bool							mLineActive;
};




class CCGameWindow : public GameWindow, public TimerHandler
{
	ENTITY_IMPL(CCGameWindow, GameWindow, 309);

public:
	enum eCCState
	{
		CC_STATE_GAME_START = 0,
		CC_STATE_LEVEL_INTRO,
		CC_STATE_SELECT_DIFFICULTY,
		CC_STATE_SWIPE,
		CC_STATE_SUCCEEDED,
		CC_STATE_FAILED,
		CC_STATE_PASSED,
		CC_STATE_GAME_OVER,
		CC_STATE_TOO_SLOW,
		CC_STATE_NONE,
	};

	static Reference<CCGameWindow> create();

	virtual					~CCGameWindow();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	void					setCCState(eCCState state);

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual void			timerExpired(Timer* timer, int category, void* data);

	void					onPause();
	void					onUnpause();


protected:

	eCCState				mCCState;
	Timer					mCCStateTimer;

	Timer					mTimer;

	Transform3DView			m3DView;

	Reference<Ball>			mBall;
	Reference<InputCurve>	mInputCurve;

	WeakReference<Button>	mYesButton;
	WeakReference<Button>	mNoButton;

	WeakReference<Robot>	mRobot;

	Reference<ScoreCounter>	mScoreCounter;

	bool					mBgFade;

	Curve					mCurve;

	CCGameScoring::Trial	mTrial;
	
	WeakReference<BounceImage>	mPlayThisTrialMessage;
	WeakReference<ScoreCounter> mWinCounter;
	WeakReference<ScoreCounter> mLoseCounter;
	WeakReference<ScoreCounter> mNoCounter;

	WeakReference<BounceImage>	mPrompt;

	bool						mHurried;
};


#endif
