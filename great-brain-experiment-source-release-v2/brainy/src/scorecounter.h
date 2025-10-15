#ifndef _SCORECOUNTER_H_
#define _SCORECOUNTER_H_

#include "base.h"
#include "entitymanager.h"
#include "timer.h"
#include "sample.h"
#include "graphics.h"

class ScoreCounter : public Entity
{
	ENTITY_IMPL(ScoreCounter, Entity, 3913);

public:
	static Reference<ScoreCounter>	create(Vec2 pos, Vec2 size, float z, WeakReference<Entity> parent);

	virtual							~ScoreCounter();

	virtual void					setup();

	virtual bool					update();
	virtual void					render();

	void							addPoints(int points);
	int								getScore() { return mScore + mScoreAdd; }

	void							setScore(int points) { mScore = points; }

	void							setSound(Sample* sample) { mSound = sample; }
	void							setImage(Texture* tex) { mImage = tex; }
	void							setSecondImage(Texture* tex, Vec2 offset) { mSecondImage = tex; mSecondOffset = offset; }

	bool							isChanging() { return mTimer.getState() == Timer::STATE_RUNNING; }

	void							setColour(int red, int green, int blue) { mRed = red; mGreen = green; mBlue = blue; }

	void							setImageColour(int red, int green, int blue) { mImRed = red; mImGreen = green; mImBlue = blue; }

	void							moveTo(Vec2 pos, bool removeAfterMove = true);
	void							moveTo(Vec2 pos, float time, bool removeAfterMove = true);

	void							setNegativeAllowed(bool en) { mNegativeAllowed = en; }

protected:
	int								mScore;
	int								mScoreDisplay;
	int								mScoreAdd;
	Timer							mTimer;
	Sample*							mSound;
	Texture*						mImage;

	Texture*						mSecondImage;
	Vec2							mSecondOffset;

	int								mRed;
	int								mGreen;
	int								mBlue;

	int								mImRed;
	int								mImGreen;
	int								mImBlue;

	Vec2							mStartPosition;
	Vec2							mTargetPosition;
	Timer							mMoveTimer;
	bool							mRemoveAfterMove;

	int								mFrameCounter;
	bool							mNegativeAllowed;
};

#endif
