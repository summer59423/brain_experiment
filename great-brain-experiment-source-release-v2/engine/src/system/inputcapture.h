#ifndef _INPUTCAPTURE_H_
#define _INPUTCAPTURE_H_

#include "vector2.h"

#define MAKE_ID(a, b, c, d) ((a) | ((b) << 8) | ((c) << 16) | ((d) << 24))

class InputCapture
{
	static const int MAX_FRAMES = 60 * 180;
	static const int MAX_TOUCHES = 4;


	static InputCapture* sInstance;

public:
	struct Touch
	{
		bool touching;
		Vec2 pos;
	};

	enum eMode
	{
		MODE_STOPPED,
		MODE_PLAYING,
		MODE_RECORDING
	};


	InputCapture();
	virtual ~InputCapture();

	static InputCapture* getInstance() { return sInstance; }

	void update();


	void record();
	void play();
	void stop();
	void rewind();

	void save(char* fname);
	void load(char* fname);

	eMode getMode() { return mMode; }
	Touch* getTouch(int n) { return &mFrame[mCurrentFrame].touch[n]; }

protected:

	struct Frame
	{
		Touch touch[MAX_TOUCHES];
	};

	struct Header
	{
		int 	magic;
		int		version;
		int		numFrames;
		unsigned long	randomSeed;
	};


	Frame 			mFrame[MAX_FRAMES];
	int 			mCurrentFrame;
	int				mNumFrames;
	eMode	 		mMode;
	unsigned long	mRandSeed;
};




#endif
