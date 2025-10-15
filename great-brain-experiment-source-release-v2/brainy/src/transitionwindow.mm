#include "transitionwindow.h"


static const float TRANSITION_TIME = 0.3f;

int TransitionWindow::mInputDisableCount = 0;

void TransitionWindow::setup(Vec2 finalPos)
{
	mFinalPos = Vec2(0, 0);
	mPos = Vec2(640, 0);
	mTransitionTimer.setAlwaysRealTime(true);
	mTransitionTimer.setPeriod(TRANSITION_TIME);
	mTransitionTimer.restart();
	Window::setup();
	setAlwaysUpdate(true);
	setAlwaysRender(true);

    mIsBackTransition = false;
	mState = STATE_EASE_IN;
	Button::setGlobalInputEnable(false);
	mInputDisableCount++;
}

bool TransitionWindow::update()
{
	switch (mState)
	{
		case STATE_EASE_IN:
		{
			float val = (mTransitionTimer.getElapsed() / TRANSITION_TIME) * PI;
			float offset = ((cosf(val) + 1.0f) / 2.0f);

			if (mIsBackTransition)
			{
				offset = -offset;
			}

			setPos(Vec2(640 * offset, 0));
			break;
		}

		case STATE_EASE_OUT:
		{
			float val = (mTransitionTimer.getElapsed() / TRANSITION_TIME) * PI;
			float offset = ((cosf(val) + 1.0f) / 2.0f);
			
			if (!mIsBackTransition)
			{
				setPos(Vec2(-640 + 640 * offset, 0));
			}
			else
			{
				setPos(Vec2(640 - 640 * offset, 0));
			}
			break;
		}
	}

	if (mTransitionTimer.isExpired())
	{
		mInputDisableCount--;
		mIsBackTransition = false;

		if (mInputDisableCount == 0)
		{
			Button::setGlobalInputEnable(true);
		}

		mTransitionTimer.clearExpired();

		if (mState == STATE_EASE_OUT)
		{
			mState = STATE_NONE;
			EntityManager::getInstance()->removeAllWithParent(mThis.lock());
			return false;
		}

		mState = STATE_NONE;
	}

	return true;
}

void TransitionWindow::transitionOut()
{
	mState = STATE_EASE_OUT;
	mTransitionTimer.restart();
	Sample::getRes(RSC("transit"))->play(1.0f, 1.0f);
	Button::setGlobalInputEnable(false);
	mInputDisableCount++;
}

