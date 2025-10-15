#ifndef _ANIMSEQUENCE_H_
#define _ANIMSEQUENCE_H_

#include "graphics.h"
#include "vector2.h"


class Animation
{
	static const float FRAME_TIME;

public:
	Animation(TexturePage* page, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop);
	~Animation();

	void	setPosition(float pos) { mPosition = pos; }
	void	setScale(Vec2 scale) { mScale = scale; }
	void	setAlpha(int alpha) { mAlpha = alpha; }
	void	setColour(int red, int green, int blue) { mRed = red; mGreen = green; mBlue = blue; }

	void	start() { mPosition = 0.0f; mIsFinished = false; }

	bool	isFinished() { return mIsFinished; }

	int		getCurrentFrame();
	int		getFrameCount();
	float	getScaleX() { return mScale.x; }
	float	getScaleY() { return mScale.y; }

	void 	update();
	void	render();

protected:
	bool			mValid;
	float			mPosition;
	TexturePage*	mPage;

	Vec2			mScale;
	int				mAlpha;
	int				mRed;
	int				mGreen;
	int				mBlue;

	int 			mStartFrame;
	int				mEndFrame;
	float			mAdvanceSpeed;
	bool			mAutoAdvance;
	bool			mLoop;
	bool			mIsFinished;
};



class AnimationGroup
{

public:
	static const int MAX_ANIMATIONS = 16;

	AnimationGroup();
	virtual ~AnimationGroup();

	void		setTexturePage(TexturePage* page) { mPage = page; }

	void 		createAnimation(int ident, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop = true);
	void 		createAnimation(TexturePage* page, int id, int startFrame, int endFrame, float advanceSpeed, bool autoAdvance, bool loop = true);

	void		setCurrentAnimation(int ident) { ASSERT((ident >= 0) && (ident < MAX_ANIMATIONS) && (mAnimation[ident] != NULL)); mCurrentAnim = ident; }

	Animation*	getAnimation(int ident) { return mAnimation[ident]; }
	Animation*	getCurrentAnimation() { return mAnimation[mCurrentAnim]; }
	int			getCurrentAnimationId() { return mCurrentAnim; }

	void		update();
	void		render();


protected:
	Animation*		mAnimation[MAX_ANIMATIONS];
	int				mCurrentAnim;
	TexturePage*	mPage;
};


#endif
