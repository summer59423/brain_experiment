#ifndef _CCGAME_H_
#define _CCGAME_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include <vector>
#include "gamebase.h"
#include "servercomms.h"


class CCGameScoring : public SubmitCompletionHandler
{

public:
	static const int SCORE_TYPES = 6;		//6
	static const int LEVEL_COUNT = 7;		//7

	enum eTrialResult
	{
		RESULT_SKIPPED = 0,
		RESULT_SUCCEEDED = 1,
		RESULT_FAILED = 2,
		RESULT_NONE = 3
	};

	struct Trial
	{
		int		level;

		float	amplitude;
		float	angle;
		float	pointRadius;
		int		numPoints;
		float	time;

		int		winScore;
		int		loseScore;
		int		skipScore;

		eTrialResult trialResult;
		float	playerDistance;

		float	swipeTime;
		std::vector<float> buttonTouchRadius;

		std::vector<float> buttonTouchTime;

		std::vector<Vec2> buttonPos;
		std::vector<Vec2> touchPos;
	};

	CCGameScoring();
	virtual ~CCGameScoring();

	int getLevel();

	void createGame();
	Trial& getNextTrial();
	void setTrialResult(eTrialResult result) { mTrial[mCurrentTrial].trialResult = result; }
	void addTrialButtonPos(Vec2 buttonPos) { mTrial[mCurrentTrial].buttonPos.push_back(buttonPos); }
	void addTrialTouchPos(Vec2 touchPos) { mTrial[mCurrentTrial].touchPos.push_back(touchPos); }
	void addButtonTouchTime(float time) { mTrial[mCurrentTrial].buttonTouchTime.push_back(time); }
	
	bool isLevelFinished();
	bool isGameFinished();
	void finishGame();
	float getScore();
	void setScore(int score) { mScore = (float) score; }
	void submitScore();

	virtual void onSubmitGameDataCompleted(bool success, HttpConnection& conn);

	int getResultCountForLevel(int level, eTrialResult result);

	void setTrialSwipeTime(float swipeTime) { mTrial[mCurrentTrial].swipeTime = swipeTime; }
	void setButtonTouchRadius(int buttonNumber, float touchRadius) { mTrial[mCurrentTrial].buttonTouchRadius[buttonNumber] = touchRadius; }

protected:

	std::vector<Trial>			mTrial;
	int							mCurrentTrial;

	float						mScore;

	bool						mFinishedSubmittingScore;

	int							mNumCorrect;
};

class CCGame : public Game, public Singleton<CCGame>
{

public:
	CCGame();
	virtual ~CCGame();

	virtual Game::eGameId getGameId() { return Game::GAME_COCONUT; }

	virtual void load();
	virtual void init();
	virtual void update();
	virtual void render();
	virtual void submitScore();

	void finishGame();

	CCGameScoring& getGameScoring() { return mGameScore; }

protected:
	WeakReference<Window>			mWindow;	
	CCGameScoring					mGameScore;
};

#endif
