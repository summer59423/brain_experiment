#include "ftscoring.h"
#include <algorithm>
#include <math.h>
#include "base.h"
#include "ftwindow.h"
#include "servercomms.h"

FTGameScoring::FTGameScoring()
{

}

FTGameScoring::~FTGameScoring()
{

}

void FTGameScoring::createLevel()
{
	mTrial.clear();

	Trial trial;

	trial.goBadDelay = 0;
	trial.leftKeyTime = 0;
	trial.rightKeyTime = 0;
	trial.stop = false;
	trial.informed = false;
	trial.right = false;
	trial.result = false;
	trial.resultTime = 0;

	// No Stop trial x 10
	for (int r = 0; r < 10; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = false;
	trial.informed = false; //true;
	trial.right = false;

	// No Stop informed left trial x 5
	for (int r = 0; r < 5; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = false;
	trial.informed = false; //true;
	trial.right = true;

	// No Stop informed right trial x 5
	for (int r = 0; r < 5; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = true;
	trial.right = false;
	trial.informed = false;

	// Stop non-informed left x 3
	for (int r = 0; r < 3; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = true;
	trial.right = true;
	trial.informed = false;

	// Stop non informed right x 3
	for (int r = 0; r < 3; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = true;
	trial.right = false;
	trial.informed = false; //true;

	// Stop informed left x 3
	for (int r = 0; r < 3; r++)
	{
		mTrial.push_back(trial);
	}

	trial.stop = true;
	trial.right = true;
	trial.informed = false; //true;

	// Stop informed right x 3
	for (int r = 0; r < 3; r++)
	{
		mTrial.push_back(trial);
	}


	for (int r = 0; r < mTrial.size(); r++)
	{
		mTrial[r].delay = 1000 + (rand() % 2000);
	}

	std::random_shuffle(mTrial.begin(), mTrial.end());

	mNumTrial = 0;
}

void FTGameScoring::setGoBadDelay(float delay)
{
	mTrial[mNumTrial - 1].goBadDelay = delay;
}

void FTGameScoring::setKeyTime(bool right, float delay)
{
	if (right)
	{
		mTrial[mNumTrial - 1].rightKeyTime = delay;
	}
	else
	{
		mTrial[mNumTrial - 1].leftKeyTime = delay;
	}
}

void FTGameScoring::setTrialResult(bool success, float time)
{
	mTrial[mNumTrial - 1].result = success;
	mTrial[mNumTrial - 1].resultTime = time;
}

bool FTGameScoring::isGameFinished()
{
	// TODO: Game failure case?
	return mNumTrial == mTrial.size();
}

FTGameScoring::Trial& FTGameScoring::getNextTrial()
{
	return mTrial[mNumTrial++];
}

bool FTGameScoring::sortByTime(Trial a, Trial b)
{
	return a.resultTime > b.resultTime;
}

double round(double d)
{
  return floor(d + 0.5);
}

void FTGameScoring::finishGame()
{
	std::vector<Trial> successfulGoTrial;

	int successfulStop = 0, unsuccessfulStop = 0;
	float totalStopTime = 0;

	debugPrintf("Sucessful go times: ");
	
	for (std::vector<Trial>::iterator it = mTrial.begin(); it != mTrial.end(); it++)
	{
		Trial& trial = *it;

		if (!trial.stop)
		{
			if (trial.result)
			{
				successfulGoTrial.push_back(trial);
				debugPrintf("%f ", trial.resultTime);
			}
		}
		else
		{
			if (trial.result)
			{
				successfulStop++;
				totalStopTime += trial.resultTime;
			}
			else
			{
				unsuccessfulStop++;
			}
		}
	}
	debugPrintf("\n");

	if ((successfulStop == 0) || (successfulGoTrial.size() == 0))
	{
		debugPrintf("Need at least one successful trial to create score.\n");
		mScore = 0;
		return;
	}

	float averageStopTime = totalStopTime / successfulStop;

	debugPrintf("Average stop time: %f\n", averageStopTime);

	std::sort(successfulGoTrial.begin(), successfulGoTrial.end(), &FTGameScoring::sortByTime);

	float prop = (float) successfulStop / (float) (successfulStop + unsuccessfulStop);
	int goTrial = round(prop * (successfulGoTrial.size() - 1));
	float goTime = successfulGoTrial[goTrial].resultTime;

	debugPrintf("Proportion of stops successful: %f\n", prop);
	debugPrintf("Selected go value: %f\n", goTime);

	mScore = averageStopTime - goTime;

	debugPrintf("Score: %f\n", mScore);

	mScore = FTGameWindow::FT_MAX_DELAY - mScore;
	debugPrintf("Reversed score: %f\n", mScore);
}

void FTGameScoring::submitScores()
{
	//void submitGameData(MainMode::eGame gameId, ParamsMap params, SubmitCompletionHandler* handler);
	ServerComms::ParamsMap params;

	std::string fieldInformed;
	std::string fieldStop;
	std::string fieldGoBadDelay;
	std::string fieldLeftTime;
	std::string fieldRightTime;
	std::string fieldAnticipation;
	std::string fieldSuccess;

	for (std::vector<Trial>::iterator it = mTrial.begin(); it != mTrial.end(); it++)
	{
		Trial& trial = *it;
		char str[128];

		sprintf(str, "%d,", trial.informed? (trial.right? 2: 3): 0);
		fieldInformed += str;

		sprintf(str, "%d,", trial.stop? (trial.right? 1: 2): 0);
		fieldStop += str;

		sprintf(str, "%d,", trial.stop? ((int) trial.goBadDelay): 0);
		fieldGoBadDelay += str;

		sprintf(str, "%d,", (int) trial.leftKeyTime);
		fieldLeftTime += str;

		sprintf(str, "%d,", (int) trial.rightKeyTime);
		fieldRightTime += str;

		sprintf(str, "%d,", (int) trial.delay);
		fieldAnticipation += str;

		sprintf(str, "%d,", (int) trial.result);
		fieldSuccess += str;
	}	

	params.insert(std::pair<std::string, std::string>("tr_informed", fieldInformed));
	params.insert(std::pair<std::string, std::string>("tr_stop", fieldStop));
	params.insert(std::pair<std::string, std::string>("tr_gobaddelay", fieldGoBadDelay));
	params.insert(std::pair<std::string, std::string>("tr_lefttime", fieldLeftTime));
	params.insert(std::pair<std::string, std::string>("tr_righttime", fieldRightTime));
	params.insert(std::pair<std::string, std::string>("tr_anticipation", fieldAnticipation));
	params.insert(std::pair<std::string, std::string>("tr_success", fieldSuccess));

	ServerComms::getInstance()->submitGameData(Game::GAME_FRUIT_TAP, mScore, params, this);
}

void FTGameScoring::onSubmitGameDataCompleted(bool success, HttpConnection& conn)
{

}



