#ifndef _WMGAME_H_
#define _WMGAME_H_

#include "servercomms.h"
#include "base.h"
#include "gamebase.h"
#include "button.h"
#include "wmwindow.h"
#include "wmtrialdata.h"


class WMGameWindow;


class WMGameScoring : public SubmitCompletionHandler
{

public:
	WMGameScoring();
	~WMGameScoring();

	void					createGame();
	void					createLevel();

	void					setTrialResult(bool passed, float timeTaken);
	bool					getLastTrialResult();


	bool					isLevelFinished();
	WMBoard::Sequence		getNextTrial();

	int						getCurrentTrial();
	int						getNumTrials();

	void					finishLevel();

	bool					isGameFinished();

	std::vector<float>		getLevelScores() { return mLevelScore; }

	int						getNumLevels() { return mNumLevels; }
	int						getCurrentLevel() { return mLevel; }

	bool					getTrialResult(int num);

	void					submitScore();

	virtual void			onSubmitGameDataCompleted(bool success, HttpConnection& conn);

	bool 					isTrialTypeEnabled(int type);

protected:

	struct Trial
	{
		WMBoard::Sequence		mSequence;
		bool					result;
		float					timeTaken;
		int						mTrialType;
	};

	int						mNumTrialTypes;
	std::string				mTrialTypeEnabled;
	int						mTrialsOfEachTypePerLevel;
	int						mNumTrials;
	std::vector<Trial>		mTrial;
	std::vector<int>		mDifficulty;
	std::vector<int>		mFailures;
	bool					mGameFailed;
	int						mCurrentTrial;
	int						mNumLevels;
	int                     mDifficultyDrops;

	std::vector<float>		mLevelScore;
	int						mLevel;

	WMTrialData				mTrialData;

	std::string				mSubmitTrialId;
	std::string				mSubmitTrialRot;
	std::string				mSubmitTimeTaken;
	std::string				mSubmitSuccess;
};

class WMGame : public Game, public Singleton<WMGame>
{

public:
	WMGame();
	virtual ~WMGame();

	virtual Game::eGameId getGameId() { return Game::GAME_WORKING_MEMORY; }

	virtual void load();
	virtual void init();
	virtual void update();
	virtual void render();
	virtual void submitScore() { getGameScoring().submitScore(); }

	WMGameScoring& getGameScoring() { return mGameScore; }

	bool					hasWarnedYellow() { return mWarnedYellow; }
	void					setWarnedYellow() { mWarnedYellow = true; }

protected:
	WeakReference<WMGameWindow>		mWindow;	
	WMGameScoring					mGameScore;
	bool							mWarnedYellow;
};

#endif
