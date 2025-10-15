#ifndef _ANIMATIONBANK_H_
#define _ANIMATIONBANK_H_

#include "easyxml.h"
#include "graphics.h"
#include "vector2.h"

class AnimationSequence
{

public:
	AnimationSequence(TiXmlNode* node);
	virtual ~AnimationSequence();

	TexturePage*	getPage() { return mPage; }
	int				getFrame(float time);
	float			getLength() { return mFrameCount * mSpeed; }
	const char*		getName() { return mName; }

	Vec2			getSize() { return Vec2(mPage->getCellWidth(), mPage->getCellHeight()); }
	void			draw(Vec2 pos, float time, float brightness = 1.0f, float scaleX = 1.0f, float scaleY = 1.0f);

protected:
	char			mName[64];
	TexturePage*	mPage;
	int*			mSequence;
	int				mFrameCount;
	float			mSpeed;
	int				mLoopPoint;
};



class AnimationBank : public Singleton<AnimationBank>
{
	static const int	MAX_SEQUENCES = 256;

public:
	AnimationBank();
	virtual ~AnimationBank();

	void load(const char* fname);
	AnimationSequence* get(const char* sequenceName);

protected:
	int						mNumSequences;
	AnimationSequence*		mSequence[MAX_SEQUENCES];
};


#endif
