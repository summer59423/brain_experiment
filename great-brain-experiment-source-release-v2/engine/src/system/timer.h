#ifndef _TIMER_H_
#define _TIMER_H_

#include "linkedlist.h"

class Timer;

class TimerHandler
{
public:
	virtual void timerExpired(Timer* timer, int category, void* data) = 0;
};

class Timer : public SelfRegisterLinkedList<Timer>
{

public:
	enum eState
	{
		STATE_STOPPED = 0,
		STATE_RUNNING,
		STATE_PAUSED
	};

	Timer()
		: mPeriod(0), mCategory(0), mHandler(NULL), mRepeat(false), mData(NULL), mStart(0), mPauseElapsed(0), mExpired(true), mExpiredThisFrame(false), mAlwaysRealTime(false), mPausedByCategory(false) { mState = STATE_STOPPED; }

	Timer(float period, bool repeat = true, int category = 0, void* data = NULL, TimerHandler* handler = NULL) 
		: mPeriod(period), mCategory(category), mHandler(handler), mRepeat(repeat), mData(data), mStart(0), mPauseElapsed(0), mAlwaysRealTime(false), mPausedByCategory(false) { restart(); }
	
	virtual ~Timer() { }

	void	setPeriod(float period) { mPeriod = period; }
	void	setCategory(int category) { mCategory = category; }
	void	setHandler(TimerHandler* handler) { mHandler = handler; }
	void	setRepeat(bool repeat) { mRepeat = repeat; }
	void	setData(void* data) { mData = data; }
	void	setElapsed(float time);
	void	setAlwaysRealTime(bool en) { mAlwaysRealTime = en; }

	void	restart();
	void	pause();
	void	resume();
	void	stop();

	float	getElapsed();

	bool	isExpired() { return mExpired; }
	bool	isExpiredThisFrame() { return mExpiredThisFrame; }

	void	clearExpired() { mExpired = false; }

	int		getCategory() { return mCategory; }
	void*	getData() { return mData; }

	eState	getState() { return mState; }

	float	getPeriod() { return mPeriod; }

	static void		setGlobalTimeScale(bool enable, float scale) { mUseTimeScale = enable; mTimeScale = scale; }
	static float	getGlobalTimeScale() { return mTimeScale; }

	static void		updateAll();

	float	getTimeRef() { if (mAlwaysRealTime) { return mRealTimeRef; } else { return mTimeRef; } }

	static void pauseCategory(int category);
	static void resumeCategory(int category);
	static void stopCategory(int category);


protected:
	void	update();

	float			mPeriod;
	int				mCategory;
	TimerHandler*	mHandler;

	float			mStart;
	eState			mState;
	float			mPauseElapsed;
	bool			mRepeat;
	
	bool			mExpired;
	bool			mExpiredThisFrame;

	bool			mAlwaysRealTime;

	void*			mData;

	bool			mPausedByCategory;

	static float	mTimeRef;
	static float	mRealTimeRef;
	static float	mPrevTimeRef;

	static bool		mUseTimeScale;
	static float	mTimeScale;
};


inline void Timer::restart()
{
	mStart = getTimeRef(); 
	mState = STATE_RUNNING; 
	mExpired = false;
	mExpiredThisFrame = false;
}

inline float Timer::getElapsed()
{
	if (mState == STATE_RUNNING)
	{
		return getTimeRef() - mStart;
	}
	else if (mState == STATE_PAUSED)
	{
		return mPauseElapsed;
	}
	else if (mState == STATE_STOPPED)
	{
		return mPauseElapsed;
	}
	else
	{
		ASSERT(0);
		return 0;
	}
}

inline void Timer::pause()
{
	if (mState == STATE_RUNNING)
	{
		mPauseElapsed = getElapsed();
		mState = STATE_PAUSED;
		mStart = -1;
	}
}

inline void Timer::resume()
{
	if (mState == STATE_PAUSED)
	{
		mStart = getTimeRef() - mPauseElapsed;
		mState = STATE_RUNNING;
	}
}

inline void Timer::stop()
{
	mState = STATE_STOPPED;
	mPauseElapsed = 0;
}

inline void Timer::setElapsed(float time)
{
	if (mState == STATE_PAUSED)
	{
		mPauseElapsed = time;
	}

	if (mState == STATE_RUNNING)
	{
		mStart = getTimeRef() - time;
	}
}


#endif
