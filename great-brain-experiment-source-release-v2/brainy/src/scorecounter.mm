#include "scorecounter.h"
#include "sample.h"
#include "graphics.h"

Reference<ScoreCounter> ScoreCounter::create(Vec2 pos, Vec2 size, float z, WeakReference<Entity> parent)
{
    Reference<ScoreCounter> b(new ScoreCounter(pos, size, z, parent));
    b->init(b);
    b->setup();
    return b;
}

ScoreCounter::~ScoreCounter()
{

}

void ScoreCounter::setup()
{
	mScore = 0;
	mScoreDisplay = 0;
	mScoreAdd = 0;
	mFrameCounter = 0;
	mSound = Sample::getRes(RSC("moneysnd"));
	mImage = NULL;
	mRed = mGreen = mBlue = 0;
	mImRed = mImGreen = mImBlue = 255;
	mRemoveAfterMove = false;
	setAlwaysUpdate(true);
	setAlwaysRender(true);
	mSecondImage = NULL;
	mNegativeAllowed = true;
}

bool ScoreCounter::update()
{
	if (mTimer.getState() == Timer::STATE_RUNNING)
	{
		mScoreDisplay = (mTimer.getElapsed() / mTimer.getPeriod()) * mScoreAdd;

		mFrameCounter++;

		if (mFrameCounter % 5 == 0)
		{
			if (mSound != NULL)
			{
				if (mScoreAdd > 0)
				{
					mSound->play(0.5f, 1.0f);
				}
				else
				{
					mSound->play(0.5f, 0.7f);
				}
			}
		}
	}

	if (mTimer.isExpiredThisFrame())
	{
		mScore += mScoreAdd;
		mScoreDisplay = 0;
		mScoreAdd = 0;
		mTimer.stop();
	}

	if (mMoveTimer.getState() == Timer::STATE_RUNNING)
	{
		float val = sinf(mMoveTimer.getElapsed() / mMoveTimer.getPeriod() * (PI / 2));
		Vec2 newPos = mStartPosition + (mTargetPosition - mStartPosition) * (val * val);
		setPos(newPos);
	}

	if (mMoveTimer.isExpiredThisFrame())
	{
		if (mRemoveAfterMove)
		{
			return false;
		}
		else
		{
			setPos(mTargetPosition);
		}
	}

	return true;
}

void ScoreCounter::moveTo(Vec2 target, bool removeAfterMove)
{
	mStartPosition = getPos();
	mTargetPosition = target - mParent.lock()->getPos();
	mMoveTimer.setPeriod(0.200f);
	mMoveTimer.restart();
	mRemoveAfterMove = removeAfterMove;
}

void ScoreCounter::moveTo(Vec2 target, float time, bool removeAfterMove)
{
	mStartPosition = getPos();
	mTargetPosition = target - mParent.lock()->getPos();
	mMoveTimer.setPeriod(time);
	mMoveTimer.restart();
	mRemoveAfterMove = removeAfterMove;
}

void ScoreCounter::addPoints(int points)
{
	if (points == 0)
	{
		return;
	}

	if ((!mNegativeAllowed) && (points < 0) && (-points > getScore()))
	{
		points = -getScore();
		mScoreAdd -= getScore();
	}
	else
	{
		mScoreAdd += points;
	}

	if (abs(points) < 30)
	{
		mTimer.setPeriod((float) abs(points) * 0.03f);
	}
	else
	{
		mTimer.setPeriod((float) abs(points) * 0.015f);
	}

	mTimer.restart();
}

void ScoreCounter::render()
{
	Vec2 wp = getWorldPos();
	char scoreString[32];
	sprintf(scoreString, "%d", mScore + mScoreDisplay);

	int alpha = 255;

	if ((mRemoveAfterMove))
	{
		float val = mMoveTimer.getElapsed() / mMoveTimer.getPeriod();
		if (val > 0.5f)
		{
			alpha = (int) 255 - ((val - 0.5f) * 255.0f);
		}
	}
	
	if (mImage != NULL)
	{
		mImage->draw(wp.x, wp.y, mSize.x, mSize.y, 0, 0, mImage->getScaledWidth(), mImage->getScaledHeight(), alpha, 1.0f, (mImRed * alpha) >> 8, (mImGreen * alpha) >> 8, (mImBlue * alpha) >> 8);
	}

	if (mSecondImage != NULL)
	{
		mSecondImage->draw(wp.x + mSecondOffset.x, wp.y + mSecondOffset.y, alpha, 0.25f, alpha, alpha, alpha);
	}

	float size = 0.7f;

	float height = Font::getRes(RSC("kidprint"))->getStringHeight(scoreString, 999, size);

	Font::getRes(RSC("kidprint"))->draw(wp.x + getSize().x / 2, wp.y + getSize().y / 2 - height / 2, getSize().x, scoreString, alpha, size, Font::ALIGN_CENTRE, (mRed * alpha) >> 8, (mGreen * alpha) >> 8, (mBlue * alpha) >> 8);
}


