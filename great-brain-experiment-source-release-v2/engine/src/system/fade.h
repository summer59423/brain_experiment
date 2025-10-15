#ifndef _FADE_H_
#define _FADE_H_


class Fade
{

	static Fade*	sInstance;

public:

	enum eFadeType
	{
		FADE_BLACK = 0,
		FADE_WHITE,
		FADE_NONE
	};

	enum eFadeDirection
	{
		DIR_IN = 0,
		DIR_OUT
	};

	static const int DEFAULT_LENGTH = 20;

	Fade();
	virtual ~Fade();

	static Fade* getInstance() { return sInstance; }

	virtual void update();
	virtual void render();

	int getTime() { return mTimer; }

	bool isFading() { return mRunning && mTimer != mLength; }

	eFadeType getType() { return mType; }
	eFadeDirection getDirection() { return mDirection; }

	void startFadeIn(eFadeType type, int length = DEFAULT_LENGTH);
	void startFadeOut(eFadeType type, int length = DEFAULT_LENGTH);

protected:
	bool			mRunning;
	int 			mTimer;
	eFadeType		mType;
	int				mLength;
	eFadeDirection	mDirection;
};

#endif
