#ifndef _CDWINDOW_H_
#define _CDWINDOW_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include "timer.h"
#include "gamebase.h"
#include <vector>
#include "cdgame.h"
#include "frontendwindows.h"
#include "scorecounter.h"

class TiXmlNode;


class CDLevelIntro : public TransitionWindow
{
	ENTITY_IMPL(CDLevelIntro, TransitionWindow, 31072);

public:
	static Reference<CDLevelIntro> create(CDGameScoring::Trial& trial);

	virtual					~CDLevelIntro();

	virtual void			setup(CDGameScoring::Trial& trial);

	virtual bool			update();
	virtual void			render();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

protected:
	CDGameScoring::Trial*	mTrial;
	WeakReference<Button>	mButton;
};



class CDCard : public Button
{
	ENTITY_IMPL(CDCard, Button, 309309);

public:
	static Reference<CDCard> create(Vec2 pos, CDGameScoring::Card card, WeakReference<Entity> parent);

	virtual void setup(CDGameScoring::Card card);
	void turnFront();

	bool isFaceUp() { return mFaceUp; }

	virtual void render();

	bool isGreyed() { return mGreyed; }
	void setGreyed(bool greyed);

	const CDGameScoring::Card getCardData() { return mCard; }

	void setPointsDisplay(int points);
	int getPointsDisplay() { return mPointsDisplay->getScore(); }
	Reference<ScoreCounter> getScoreCounter() { return mPointsDisplay; }

protected:
	void drawCard(Texture* tex, float scale);

	int					mNumber;
	int					mSuit;
	bool				mFaceUp;
	Texture*			mCardFront;
	CDGameScoring::Card mCard;
	bool				mGreyed;
	Reference<ScoreCounter> mPointsDisplay;
	Timer				mCardFlipTimer;
};



class CDGameWindow : public GameWindow, public TimerHandler
{
	ENTITY_IMPL(CDGameWindow, GameWindow, 309);

public:
	static const int TEXT_RED = 0;
	static const int TEXT_GREEN = 31;
	static const int TEXT_BLUE = 61;


	enum eCDState
	{
		CD_STATE_INTRO = 0,
		CD_STATE_SELECT,
		CD_STATE_MAKE_GUESS,
		CD_STATE_TURN_CARD,
		CD_STATE_REVEAL_CARDS,
		CD_STATE_COUNT_RESULT,
		CD_STATE_TRIAL_RESULT,
		CD_STATE_GAME_FINISHED,
		CD_STATE_NONE
	};

	static Reference<CDGameWindow> create(CDGameScoring::Trial& trial);

	virtual					~CDGameWindow();

	virtual void			setup(CDGameScoring::Trial& trial);

	virtual bool			update();
	virtual void			render();

	void					setCDState(eCDState state);

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual void			timerExpired(Timer* timer, int category, void* data);

	void					onPause();
	void					onUnpause();


protected:
	void					setupTurnCardState();
	void					startCountResult();


	eCDState				mCDState;
	Timer					mCDStateTimer;

	Reference<Button>		mGuessButton;

	Reference<CDCard>		mCard[4];
	CDGameScoring::Trial	mTrial;

	Reference<ScoreCounter>	mRowCounter[2];
	Reference<Button>		mRowButton[2];

	Reference<ScoreCounter>	mRoundWinnings;
	Reference<ScoreCounter>	mRoundLosings;
	Reference<ScoreCounter> mPlayerScore;

	int						mCardsTurned;

	Timer					mRevealTimer;

	Timer					mSelectTimer;

	int						mSelectedRow;

	Reference<BounceImage>	mInstructions;
};


#endif
