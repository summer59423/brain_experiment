#include "cdgame.h"
#include "cdwindow.h"
#include "mainmode.h"
#include "easyxml.h"
#include "tinyxml/tinyxml.h"
#include <algorithm>
#include "gameoverwindow.h"
#include "httpconnection.h"
#include "servercomms.h"
#include "dataline.h"

const char CDGameScoring::SUIT_CHAR[4] = {'c', 's', 'h', 'd'};
const int INITIAL_SCORE = 200;

CDGameScoring::CDGameScoring()
{
    
}

CDGameScoring::~CDGameScoring()
{

}



void CDGameScoring::createGame()
{
	mTrial.clear();
	mNumCorrect = 0;
	mCurrentTrial = -1;
	mFinishedSubmittingScore = false;
	mScore = INITIAL_SCORE;
	std::string trialTypes("");

	if (MainMode::getInstance()->isMovisensXSMode())
	{
		trialTypes = Base::getMovisensXSConfigParameter("trialtypes");
	}

	if (trialTypes == "")
	{
		bool highTarget = ((rand() % 2) == 0);

		std::vector <std::pair<eTrialType, eTrialType>> allowedTypes;

		if (highTarget)
		{
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_HIGH_CARD, TR_TOTAL_HIGH));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_HIGH_CARD, TR_PRODUCT_HIGH));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_TOTAL_HIGH, TR_HIGH_CARD));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_TOTAL_HIGH, TR_PRODUCT_HIGH));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_PRODUCT_HIGH, TR_HIGH_CARD));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_PRODUCT_HIGH, TR_TOTAL_HIGH));
		}
		else
		{
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_LOW_CARD, TR_TOTAL_LOW));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_LOW_CARD, TR_PRODUCT_LOW));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_TOTAL_LOW, TR_LOW_CARD));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_TOTAL_LOW, TR_PRODUCT_LOW));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_PRODUCT_LOW, TR_LOW_CARD));
			allowedTypes.push_back(std::pair<eTrialType, eTrialType>(TR_PRODUCT_LOW, TR_TOTAL_LOW));
		}

		int chosen = rand() % allowedTypes.size();

		for (int level = 0; level < 2; level++)
		{
			eTrialType type;

			if (level == 0)
			{
				type = allowedTypes[chosen].first;
			}
			else if (level == 1)
			{
				type = allowedTypes[chosen].second;
			}

			for (int r = 0; r < TRIAL_COUNT; r++)
			{
				Trial trial;

				trial.trialType = type;

				trial.firstInLevel = (r == 0);
				trial.lastInLevel = (r == TRIAL_COUNT - 1);
				trial.guessTime = -1;
				trial.secondCard = -1;

				do
				{
					for (int c = 0; c < 4; c++)
					{
						trial.card[c].number = (rand() % 10) + 1;
						trial.card[c].suit = (eSuit) (rand() % SUIT_MAX);
					}
				}
				while (!isValidTrial(trial));

				mTrial.push_back(trial);
			}
		}
	}
	else
	{
        std::string shuffleLevels = Base::getMovisensXSConfigParameter("shufflelevels");
	    if (shuffleLevels != "")
        {
	        std::random_shuffle(trialTypes.begin(), trialTypes.end());

	        debugPrintf("trial types after shuffle: %s", trialTypes.c_str());
        }

		int numLevels = trialTypes.length();

		for (int level = 0; level < numLevels; level++)
		{
			eTrialType type = (eTrialType) (trialTypes[level] - '0');

			for (int r = 0; r < TRIAL_COUNT; r++)
			{
				Trial trial;

				trial.trialType = type;

				trial.firstInLevel = (r == 0);
				trial.lastInLevel = (r == TRIAL_COUNT - 1);
				trial.guessTime = -1;
				trial.secondCard = -1;

				do
				{
					for (int c = 0; c < 4; c++)
					{
						trial.card[c].number = (rand() % 10) + 1;
						trial.card[c].suit = (eSuit) (rand() % SUIT_MAX);
					}
				}
				while (!isValidTrial(trial));

				mTrial.push_back(trial);
			}
		}

	}
}



bool CDGameScoring::isValidTrial(Trial& trial)
{
	// Check whether the trial is an equal score between the two rows, we don't want that.
	bool drawingTrial = getRowResult(trial, 0) == getRowResult(trial, 1);

	// Check whether the same card is present in more than one place
	bool sameCard = false;

	for (int a = 0; a < 4; a++)
	{
		for (int b = 0; b < 4; b++)
		{
			if ((a != b) && 
				(trial.card[a].number == trial.card[b].number) && (trial.card[a].suit == trial.card[b].suit)) 
			{
				sameCard = true;
			}
		}
	}

	return !drawingTrial && !sameCard;
}

int CDGameScoring::getRowResult(Trial& trial, int row)
{
	ASSERT((row == 0) || (row == 1));

	switch (trial.trialType)
	{
		case TR_TOTAL_HIGH:
		case TR_TOTAL_LOW:
		{
			if (row == 0)
			{
				return trial.card[0].number + trial.card[1].number;
			}
			else if (row == 1)
			{
				return trial.card[2].number + trial.card[3].number;
			}

			break;
		}

		case TR_PRODUCT_HIGH:
		case TR_PRODUCT_LOW:
		{
			if (row == 0)
			{
				return trial.card[0].number * trial.card[1].number;
			}
			else if (row == 1)
			{
				return trial.card[2].number * trial.card[3].number;
			}

			break;
		}

		case TR_HIGH_CARD:
		{
			if (row == 0)
			{
				return trial.card[0].number > trial.card[1].number? trial.card[0].number: trial.card[1].number;
			}
			else if (row == 1)
			{
				return trial.card[2].number > trial.card[3].number? trial.card[2].number: trial.card[3].number;
			}

			break;
		}

		case TR_LOW_CARD:
		{
			if (row == 0)
			{
				return trial.card[0].number < trial.card[1].number? trial.card[0].number: trial.card[1].number;
			}
			else if (row == 1)
			{
				return trial.card[2].number < trial.card[3].number? trial.card[2].number: trial.card[3].number;
			}

			break;
		}

		default:
		{
			ASSERT(0);
			return 0;
		}
	}

	return 0;
}

int CDGameScoring::getWinningRow()
{
	Trial& trial = mTrial[mCurrentTrial];

	switch (trial.trialType)
	{
		case TR_TOTAL_HIGH:
		case TR_HIGH_CARD:
		case TR_PRODUCT_HIGH:
		{
			return getRowResult(trial, 0) > getRowResult(trial, 1)? 0: 1;
			break;
		}

		case TR_TOTAL_LOW:
		case TR_LOW_CARD:
		case TR_PRODUCT_LOW:
		{
			return getRowResult(trial, 0) < getRowResult(trial, 1)? 0: 1;
			break;
		}

		default:
		{
			ASSERT(0);
			return 0;
		}
	}
}

CDGameScoring::Trial& CDGameScoring::getNextTrial()
{
	return mTrial[++mCurrentTrial];
}

void CDGameScoring::setTrialResult(bool correct)
{
	mTrial[mCurrentTrial].correct = correct;

	if (correct)
	{
		mNumCorrect++;
	}
}


bool CDGameScoring::isGameFinished()
{
	return mCurrentTrial == mTrial.size() - 1;
}

void CDGameScoring::finishGame()
{
}

void CDGameScoring::submitScore()
{
	DataLine< std::vector<int> > cardList;
	DataLine< std::vector<int> > moveList;
	DataLine< std::vector<float> > turnTime;
	turnTime.setFloatDecimals(2);
	DataLine<int> success;
	DataLine<int> trialType;
	DataLine<float> decisionTime;
	DataLine<float> guessTime;
	DataLine<int> secondCard;

	for (int r = 0; r < mTrial.size(); r++)
	{
		std::vector<int> card;

		for (int j = 0; j < 4; j++)
		{
			card.push_back(mTrial[r].card[j].number + (mTrial[r].card[j].suit * 10));
		}

		cardList.add(card);

		success.add(mTrial[r].correct);
		trialType.add(mTrial[r].trialType);
		moveList.add(mTrial[r].movesTaken);
		turnTime.add(mTrial[r].turnTime);
		decisionTime.add(mTrial[r].decisionTime);
		guessTime.add(mTrial[r].guessTime);
		secondCard.add(mTrial[r].secondCard);
	}

	ServerComms::ParamsMap params;

	params.insert(std::pair<std::string, std::string>("tr_cardlist", cardList.asString()));
	params.insert(std::pair<std::string, std::string>("tr_movelist", moveList.asString()));
	params.insert(std::pair<std::string, std::string>("tr_success", success.asString()));
	params.insert(std::pair<std::string, std::string>("tr_trialtype", trialType.asString()));
	params.insert(std::pair<std::string, std::string>("tr_turntime", turnTime.asString()));
	params.insert(std::pair<std::string, std::string>("tr_guesstime", guessTime.asString()));
	params.insert(std::pair<std::string, std::string>("tr_decisiontime", decisionTime.asString()));
	params.insert(std::pair<std::string, std::string>("tr_secondcard", secondCard.asString()));

//	ServerComms::getInstance()->submitGameData(Game::GAME_CARD,	mScore, params, this);
}

void CDGameScoring::onSubmitGameDataCompleted(bool success, HttpConnection& conn)
{
//	mScoreSubmitFinished = true;
}

float CDGameScoring::getScore()
{
	return mScore;
}


CDGame::CDGame()
	: Singleton<CDGame>(this)
{

}

CDGame::~CDGame()
{
	SampleManager::stopAllSounds();
	ResourceManager::getInstance()->unload(1);
}

void CDGame::load()
{
	ResourceManager::getInstance()->load(1, "cd/cdres.ini");
}

void CDGame::init()
{
	getGameScoring().createGame();
	//MainMode::getInstance()->changeWindow(CDGameWindow::create());
	startNextTrial();
	Base::startMusic(3);
	addPlayCount();
}

void CDGame::startNextTrial()
{
	CDGameScoring::Trial& trial = getGameScoring().getNextTrial();

	if (getGameScoring().isFirstTrial() || getGameScoring().isFirstInLevel())
	{
		MainMode::getInstance()->changeWindow(CDLevelIntro::create(trial));
	}
	else
	{
		MainMode::getInstance()->changeWindow(CDGameWindow::create(trial));
	}
}

void CDGame::finishTrial()
{
	if (getGameScoring().isGameFinished())
	{
		WeakReference<GameOverWindow> go = GameOverWindow::create();
		float score = getGameScoring().getScore();
		go.lock()->setGame(CDGame::getInstance());
		go.lock()->setScore(score, GameOverWindow::SCORE_DISPLAY_INT);
		char str[256];
		sprintf(str, "I scored %d points on 'Am I a risk-taker?' in The Great Brain Experiment!  Can you beat me?", 
			(int) score);

		go.lock()->setSocialPost(str);
		MainMode::getInstance()->changeWindow(go);
	}
	else
	{
		startNextTrial();
	}
}

void CDGame::update()
{
	
}

void CDGame::render()
{
}

void CDGame::submitScore()
{
	getGameScoring().submitScore();
}

