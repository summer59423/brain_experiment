#ifndef _CDGAME_H_
#define _CDGAME_H_

#include "base.h"
#include "button.h"
#include "textwindow.h"
#include <vector>
#include "gamebase.h"
#include "servercomms.h"


class CDGameScoring : public SubmitCompletionHandler
{

public:
	static const int TRIAL_COUNT = 11;		///< trials per trial type in a game
	
	enum eTrialType
	{
		TR_HIGH_CARD = 0,
		TR_LOW_CARD,
		TR_TOTAL_HIGH,
		TR_TOTAL_LOW,
		TR_PRODUCT_HIGH,
		TR_PRODUCT_LOW,

		TR_MAX
	};

	static const char SUIT_CHAR[4];

	enum eSuit
	{
		SUIT_CLUB,
		SUIT_SPADE,
		SUIT_HEART,
		SUIT_DIAMOND,

		SUIT_MAX
	};

	struct Card
	{
		int		number;
		eSuit	suit;
	};

	struct Trial
	{
		Card	card[4];
		
		bool	correct;
		int		points;

		bool	firstInLevel;
		bool	lastInLevel;

		std::vector<int> movesTaken;
		std::vector<float> turnTime;

		float	guessTime;
		float	decisionTime;

		int		secondCard;

		eTrialType trialType;

		Trial() : correct(false), points(0), trialType(TR_TOTAL_HIGH) { }
	};

	CDGameScoring();
	virtual ~CDGameScoring();

	void createGame();
	Trial& getNextTrial();
	void setTrialResult(bool correct);
	void addCardTurned(int number, float turnTime) { mTrial[mCurrentTrial].movesTaken.push_back(number); mTrial[mCurrentTrial].turnTime.push_back(turnTime); }
	void setGuessTime(float time) { mTrial[mCurrentTrial].guessTime = time; }
	void setDecisionTime(float time) { mTrial[mCurrentTrial].decisionTime = time; }
	void setSecondCard(int pos) { mTrial[mCurrentTrial].secondCard = pos; }

	bool isGameFinished();
	bool isLevelFinished() { return mTrial[mCurrentTrial].lastInLevel; }
	bool isFirstInLevel() { return mTrial[mCurrentTrial].firstInLevel; }
	bool isFirstTrial() { return mCurrentTrial == 0; }
	void finishGame();
	float getScore();
	void addScore(int score) { mScore += score; }
	void submitScore();
	int getRowResult(Trial& trial, int row);
	int getWinningRow();


	bool isValidTrial(Trial& trial);

	virtual void onSubmitGameDataCompleted(bool success, HttpConnection& conn);

protected:

	std::vector<Trial>			mTrial;
	int							mCurrentTrial;

	float						mScore;

	bool						mFinishedSubmittingScore;

	int							mNumCorrect;
};

class CDGame : public Game, public Singleton<CDGame>
{

public:
	CDGame();
	virtual ~CDGame();

	virtual Game::eGameId getGameId() { return Game::GAME_CARD; }

	virtual void load();
	virtual void init();
	virtual void update();
	virtual void render();
	virtual void submitScore();

	void finishTrial();

	CDGameScoring& getGameScoring() { return mGameScore; }

protected:
	void startNextTrial();

	WeakReference<Window>			mWindow;	
	CDGameScoring					mGameScore;
};

#endif
