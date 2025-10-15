#include "ccgame.h"
#include "ccwindow.h"
#include "mainmode.h"
#include "easyxml.h"
#include "tinyxml/tinyxml.h"
#include <algorithm>
#include "gameoverwindow.h"
#include "httpconnection.h"
#include "servercomms.h"
#include "dataline.h"

const int WIN_SCORE[6] =  {20, 60, 100, 0,   0,   0};
const int LOSE_SCORE[6] = {0,  0,  0,  -20, -60, -100};
const int SKIP_SCORE[6] = {10, 10, 10, -10, -10, -10};
const int INITIAL_SCORE = 250;

CCGameScoring::CCGameScoring()
{
    
}

CCGameScoring::~CCGameScoring()
{

}

void CCGameScoring::createGame()
{
	mCurrentTrial = -1;
	mNumCorrect = 0;
	mScore = INITIAL_SCORE;

	mTrial.clear();

	for (int lev = 0; lev < LEVEL_COUNT; lev++)
	{
		for (int scoreType = 0; scoreType < SCORE_TYPES; scoreType++)
		{
			Trial trial;

			trial.winScore = WIN_SCORE[scoreType];
			trial.loseScore = LOSE_SCORE[scoreType];
			trial.skipScore = SKIP_SCORE[scoreType];

			trial.amplitude = 0.3f + (lev * (0.7f / (float) LEVEL_COUNT));

			if ((rand() % 2) == 0)
			{
				trial.amplitude = -trial.amplitude;
			}

			trial.angle = 90 + (rand() % 270);
			trial.pointRadius = 128 - (10 * lev);

			trial.numPoints = 5;
			trial.time = 2.5f;

			trial.swipeTime = -1;

			trial.trialResult = RESULT_SKIPPED;
			trial.playerDistance = 0.0f;

			trial.buttonTouchRadius.resize(trial.numPoints);

			mTrial.push_back(trial);
		}
	}


	for (int lev = 0; lev < LEVEL_COUNT - 2; lev += 3)
	{
		bool passed = true;
		int count = 0;

		do
		{
			int start = (SCORE_TYPES * lev);
			int finish = (SCORE_TYPES * (lev + 3) - 1);

			std::random_shuffle(mTrial.begin() + start, mTrial.begin() + finish);

			passed = true;
			for (int r = start; r < finish - 3; r++)
			{
				if ((mTrial[r].winScore == 0) && (mTrial[r + 1].winScore == 0) && (mTrial[r + 2].winScore == 0))
				{
					passed = false;
				}
			}

			if (!passed)
			{
				count++;
			}
		}
		while (!passed);

		debugPrintf("Count: %d\n", count);
	}

	for (int r = 0 ; r < mTrial.size(); r++)
	{
		mTrial[r].level = r / SCORE_TYPES;
	}
}


CCGameScoring::Trial& CCGameScoring::getNextTrial()
{
	return mTrial[++mCurrentTrial];
}

bool CCGameScoring::isLevelFinished()
{
	return (mCurrentTrial % SCORE_TYPES) == SCORE_TYPES - 1;
}

int CCGameScoring::getLevel()
{
	if (mCurrentTrial == -1)
	{
		return -1;
	}
	else
	{
		return mCurrentTrial / SCORE_TYPES;
	}
}

int CCGameScoring::getResultCountForLevel(int level, eTrialResult result)
{
	int count = 0;

	for (int r = 0; r < mTrial.size(); r++)
	{
		if ((mTrial[r].level == level) && (mTrial[r].trialResult == result))
		{
			count++;
		}
	}

	return count;
}

bool CCGameScoring::isGameFinished()
{
	// The game finishes early if the score drops below 0,
	// or the player chooses to play on every trial and fails every one.

	return (mCurrentTrial == mTrial.size() - 1) || (mScore <= 0) || 
		(isLevelFinished() && (getResultCountForLevel(getLevel(), RESULT_SKIPPED) + getResultCountForLevel(getLevel(), RESULT_SUCCEEDED) == 0)) ;
}

void CCGameScoring::finishGame()
{
}

void CCGameScoring::submitScore()
{
	ServerComms::ParamsMap params;

	DataLine<float> amplitude;
	DataLine<float> angle;
	angle.setFloatDecimals(1);
	DataLine<int> radius;
	DataLine< std::vector<float> > time;
	time.setFloatDecimals(2);
	DataLine<int> winScore;
	DataLine<int> skipScore;
	DataLine<int> loseScore;
	DataLine<int> correct;
	DataLine< std::vector<float> > hitRadius;
	hitRadius.setFloatDecimals(1);

	DataLine< std::vector<int> > buttonX;
	DataLine< std::vector<int> > buttonY;

	DataLine< std::vector<int> > touchX;
	DataLine< std::vector<int> > touchY;

	for (int r = 0; r < mCurrentTrial + 1; r++)
	{
		amplitude.add(mTrial[r].amplitude);
		angle.add(mTrial[r].angle);
		radius.add((int) mTrial[r].pointRadius);
		winScore.add(mTrial[r].winScore);
		loseScore.add(mTrial[r].loseScore);
		skipScore.add(mTrial[r].skipScore);
		correct.add(mTrial[r].trialResult);
		hitRadius.add(mTrial[r].buttonTouchRadius);
		time.add(mTrial[r].buttonTouchTime);

		std::vector<int> bx, by, tx, ty;

		for (int p = 0; p < mTrial[r].buttonPos.size(); p++)
		{
			bx.push_back(mTrial[r].buttonPos[p].x);
			by.push_back(mTrial[r].buttonPos[p].y);
		}

		for (int p = 0; p < mTrial[r].touchPos.size(); p++)
		{
			tx.push_back(mTrial[r].touchPos[p].x);
			ty.push_back(mTrial[r].touchPos[p].y);
		}

		touchX.add(tx);
		touchY.add(ty);

		buttonX.add(bx);
		buttonY.add(by);
	}

	params.insert(std::pair<std::string, std::string>("tr_amplitude", amplitude.asString()));
	params.insert(std::pair<std::string, std::string>("tr_angle", angle.asString()));
	params.insert(std::pair<std::string, std::string>("tr_radius", radius.asString()));
	params.insert(std::pair<std::string, std::string>("tr_time", time.asString()));
	params.insert(std::pair<std::string, std::string>("tr_winscore", winScore.asString()));
	params.insert(std::pair<std::string, std::string>("tr_losescore", loseScore.asString()));
	params.insert(std::pair<std::string, std::string>("tr_skipscore", skipScore.asString()));
	params.insert(std::pair<std::string, std::string>("tr_correct", correct.asString()));
//	params.insert(std::pair<std::string, std::string>("tr_hitradius", hitRadius.asString()));

	params.insert(std::pair<std::string, std::string>("tr_touchx", touchX.asString()));
	params.insert(std::pair<std::string, std::string>("tr_touchy", touchY.asString()));

	params.insert(std::pair<std::string, std::string>("tr_buttonx", buttonX.asString()));
	params.insert(std::pair<std::string, std::string>("tr_buttony", buttonY.asString()));

//	ServerComms::getInstance()->submitGameData(Game::GAME_COCONUT, mScore, params, this);
}

void CCGameScoring::onSubmitGameDataCompleted(bool success, HttpConnection& conn)
{
//	mScoreSubmitFinished = true;
}

float CCGameScoring::getScore()
{
	return mScore;
}


CCGame::CCGame()
	: Singleton<CCGame>(this)
{

}

CCGame::~CCGame()
{
	SampleManager::stopAllSounds();
	ResourceManager::getInstance()->unload(1);
}

void CCGame::load()
{
	ResourceManager::getInstance()->load(1, "cc/ccres.ini");
}

void CCGame::init()
{
	MainMode::getInstance()->changeWindow(CCGameWindow::create());
	Base::startMusic(1);
	addPlayCount();
}

void CCGame::update()
{
	
}

void CCGame::render()
{
}

void CCGame::finishGame()
{
	getGameScoring().finishGame();
	
	WeakReference<GameOverWindow> go = GameOverWindow::create();
	float score = CCGame::getInstance()->getGameScoring().getScore();
	go.lock()->setGame(CCGame::getInstance());
	go.lock()->setScore(score, GameOverWindow::SCORE_DISPLAY_INT);
	char str[256];
	sprintf(str, "I scored %d points on 'How do I deal with pressure?' in The Great Brain Experiment!  Can you beat me?", 
		(int) score);

	go.lock()->setSocialPost(str);
	MainMode::getInstance()->changeWindow(go);
}

void CCGame::submitScore()
{
	getGameScoring().submitScore();
}

