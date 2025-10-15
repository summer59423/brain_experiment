#include "AnimGroup.h"

const float Animation::FRAME_TIME = 1.0f / 60.0f;





Animation::Animation(TexturePage* page, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop)
	: mStartFrame(startFrame), mEndFrame(endFrame), mAdvanceSpeed(advanceSpeed),
	  mAutoAdvance(autoAdvance), mPosition(0), mPage(page), mScale(Vec2(1.0f, 1.0f)),
	  mAlpha(255), mLoop(loop), mIsFinished(false), mRed(255), mGreen(255), mBlue(255)
{

}

Animation::~Animation()
{

}

void Animation::update()
{
	if (mAutoAdvance)
	{
		mPosition += FRAME_TIME;

		if ((mLoop == false) && (mPosition / mAdvanceSpeed >= mEndFrame - mStartFrame))
		{
			mPosition = (mEndFrame - mStartFrame) * mAdvanceSpeed;
			mIsFinished = true;
		}
	}
}

int Animation::getCurrentFrame()
{
	return ((int) (mPosition / mAdvanceSpeed) % ((mEndFrame - mStartFrame) + 1));
}

int Animation::getFrameCount()
{
	return (mEndFrame - mStartFrame) + 1;
}

void Animation::render()
{
	int frame = mStartFrame + getCurrentFrame();

//	mPage->drawCellScaleXY(-2.0f, -2.0f,
	//		frame, mAlpha, 1.0f / mPage->getCellScreenWidth(), 1.0f / mPage->getCellScreenHeight(), mRed, mGreen, mBlue);

	mPage->drawCellScaleXY(-0.5f * mScale.x, -0.5f * mScale.y,
			frame, mAlpha, mScale.x / mPage->getCellWidth(), mScale.y / mPage->getCellHeight(), mRed, mGreen, mBlue);
}

AnimationGroup::~AnimationGroup()
{
	for (int r = 0; r < MAX_ANIMATIONS; r++)
	{
		if (mAnimation[r])
		{
			delete mAnimation[r];
			mAnimation[r] = NULL;
		}
	}
}

AnimationGroup::AnimationGroup()
	: mCurrentAnim(-1), mPage(NULL)
{
	for (int r = 0; r < MAX_ANIMATIONS; r++)
	{
		mAnimation[r] = NULL;
	}
}

void AnimationGroup::createAnimation(int ident, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop)
{
	ASSERT_MSG(mAnimation[ident] == NULL, "Created two anims with the same id!");
	ASSERT_MSG((ident >= 0) && (ident < MAX_ANIMATIONS), "Invalid animation id in createAnimation!");
	mAnimation[ident] = new Animation(mPage, startFrame, endFrame, advanceSpeed, autoAdvance, loop);
	//printf("Created animation id %d\n", id);
}

void AnimationGroup::createAnimation(TexturePage* page, int ident, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop)
{
	ASSERT_MSG(mAnimation[ident] == NULL, "Created two anims with the same id!");
	ASSERT_MSG((ident >= 0) && (ident < MAX_ANIMATIONS), "Invalid animation id in createAnimation!");
	mAnimation[ident] = new Animation(page, startFrame, endFrame, advanceSpeed, autoAdvance, loop);
	//printf("Created animation id %d\n", id);
}

void AnimationGroup::update()
{
	if (mCurrentAnim != -1)
	{
		mAnimation[mCurrentAnim]->update();
	}
}

void AnimationGroup::render()
{
	if (mCurrentAnim != -1)
	{
		mAnimation[mCurrentAnim]->render();
	}
}

