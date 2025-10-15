#ifndef _TRANSITIONWINDOW_H_
#define _TRANSITIONWINDOW_H_

#include "textwindow.h"
#include "timer.h"

class TransitionWindow : public Window
{
	ENTITY_IMPL(TransitionWindow, Window, 333);

public:
	virtual ~TransitionWindow() { }

	virtual void setup(Vec2 finalPos = Vec2(0, 0));

	virtual bool update();

	void transitionOut();

	enum eState
	{
		STATE_NONE = 0,
		STATE_EASE_IN,
		STATE_EASE_OUT
	};

	void setBack(bool en) { mIsBackTransition = en; }
	eState getTransitionState() { return mState; }

protected:
	Vec2	mFinalPos;
	Timer	mTransitionTimer;
	eState	mState;
	bool	mIsBackTransition;

	static int mInputDisableCount;
};

#endif
