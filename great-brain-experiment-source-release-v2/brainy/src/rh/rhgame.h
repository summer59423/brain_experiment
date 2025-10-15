#ifndef _RHGAME_H_
#define _RHGAME_H_

#include "base.h"
#include "button.h"
#include "tinyxml/tinyxml.h"
#include "gamebase.h"
#include "servercomms.h"
#include <vector>

#if PLATFORM==WINDOWS
//#define LAB_TEST_VERSION
#endif

class RHGameWindow;


class RHGameScoring : public SubmitCompletionHandler
{

public:
	static const int NUM_LOSE_TRIALS = 11;
	static const int NUM_GAIN_TRIALS = 11;
	static const int NUM_MIXED_TRIALS = 8;
	static const int NUM_HAPPY_QUESTIONS = 12;

	static const int START_SCORE = 500;

	enum eTrialType
	{
		TT_GAIN = 0,
		TT_LOSE,
		TT_MIXED,

		TT_COUNT
	};

	enum eResult
	{
		RESULT_NONE = 0,
		RESULT_SPINNER_WIN,
		RESULT_SPINNER_LOSE,
		RESULT_REWARD_TAKEN
	};

	struct Trial
	{
		int		rewardAmount;

		int		riskWinAmount;
		int		riskLoseAmount;

		eResult	result;

		bool	happyAskBefore;
		bool	happyAskAfter;
		float	happyResult;
		float	happyAskTime;
		float	happyStartValue;

		float	descisionTime;
		float	spinnerTime;
		float	spinnerAngle;
		bool	spinnerDirectionRight;
	};


	RHGameScoring();
	~RHGameScoring();

	void		createLevel();
	Trial&		getNextTrial();
	void		setTrialResult(eResult success);
	void		setSpinnerStats(float timeTaken, float finalAngle, bool directionRight);
	void		setDescisionTime(float time);
	eResult		getTrialResult(int trial) { return mTrial[trial].result; }
	int			getCurrentTrialNum() { return mCurrentTrial; }
	int			getNumTrials() { return mTrial.size(); }
	void		setHappyAskResult(float happiness, float time);
	int			getScore() { return mScore; }
	void		addScore(int score) { mScore += score; }
	bool		isLastTrial() { return mCurrentTrial == mTrial.size() - 1; }
	void		submitScore();

	virtual void onSubmitGameDataCompleted(bool success, HttpConnection& conn);


protected:
	void loadTrials();
	void loadTrialSet(TiXmlNode* node, std::vector<Trial>* out);
	void addTrials(std::vector<Trial>& trials, int numTrials);
	float getRandomInitialHappinessPosition();

	std::vector<Trial>		mTrialData[TT_COUNT];

	std::vector<Trial>		mTrial;
	int						mCurrentTrial;

	int						mScore;	
};

class RHGame : public Game, public Singleton<RHGame>
{
public:
	RHGame();
	virtual ~RHGame();

	virtual Game::eGameId getGameId() { return Game::GAME_RISK_HAPPINESS; }

	virtual void load();
	virtual void init();
	virtual void update();
	virtual void render();

	virtual void submitScore() { getGameScoring().submitScore(); } 

	void trialFinished();

	RHGameScoring& getGameScoring() { return mGameScore; }
		
	void endGame();

protected:
	WeakReference<RHGameWindow>		mWindow;	
	RHGameScoring					mGameScore;
};

#endif
