#include "rhgame.h"
#include "rhwindow.h"
#include "mainmode.h"
#include "easyxml.h"
#include "tinyxml/tinyxml.h"
#include "gameoverwindow.h"
#include <algorithm>


RHGameScoring::RHGameScoring()
	: mScore(START_SCORE)
{
	loadTrials();
}

RHGameScoring::~RHGameScoring()
{

}

void RHGameScoring::loadTrials()
{
	TiXmlDocument* doc = EasyXML::createDocument("rh/trials.xml", EasyXML::DOC_ASSET);

	debugPrintf("Parsing XML...\n");

	doc->LoadFile();

	debugPrintf("Processing Trials...\n");

	TiXmlNode* gain = EasyXML::firstChildElementNamed(doc, "gain");
	TiXmlNode* lose = EasyXML::firstChildElementNamed(doc, "lose");
	TiXmlNode* mixed = EasyXML::firstChildElementNamed(doc, "mixed");
	
	loadTrialSet(gain, &mTrialData[TT_GAIN]);
	loadTrialSet(lose, &mTrialData[TT_LOSE]);
	loadTrialSet(mixed, &mTrialData[TT_MIXED]);

	delete doc;

	debugPrintf("Finished loading trials.");
}

void RHGameScoring::loadTrialSet(TiXmlNode* node, std::vector<Trial>* out)
{
	TiXmlNode* lottery = EasyXML::firstChildElementNamed(node, "lottery");

	while (lottery)
	{
		Trial trial;

		trial.rewardAmount = EasyXML::getAttributeInt(lottery, "fixed");
		trial.riskWinAmount = EasyXML::getAttributeInt(lottery, "win");
		trial.riskLoseAmount = EasyXML::getAttributeInt(lottery, "lose");
		trial.happyAskBefore = false;
		trial.happyAskAfter = false;
		trial.happyResult = -1.0f;
		trial.result = RESULT_NONE;
		trial.spinnerAngle = 0;
		trial.spinnerTime = 0;
		trial.descisionTime = 0;
		trial.happyAskTime = -1;
		trial.happyStartValue = -1;

		out->push_back(trial);

		lottery = lottery->NextSibling("lottery");
	}
}

void RHGameScoring::addTrials(std::vector<Trial>& trials, int numTrials)
{
	for (int r = 0; r < numTrials; r++)
	{
		Trial trial = trials[rand() % trials.size()];

		mTrial.push_back(trial);
	}
}

float RHGameScoring::getRandomInitialHappinessPosition()
{
	return 0.25f + ((rand() % 50) * 0.01f);
}

void RHGameScoring::createLevel()
{
	mTrial.clear();

#ifdef LAB_TEST_VERSION

	TiXmlDocument* doc;

	if (Base::isOptionEnabled("config"))
	{
		doc = EasyXML::createDocument(("rh/" + Base::getCommandLineOption("config")).c_str(), EasyXML::DOC_ASSET);
	}
	else
	{
		doc = EasyXML::createDocument("rh/config.xml", EasyXML::DOC_ASSET);
	}


	doc->LoadFile();

	TiXmlNode* gain = EasyXML::firstChildElementNamed(doc, "gain", false);
	TiXmlNode* lose = EasyXML::firstChildElementNamed(doc, "lose", false);
	TiXmlNode* mixed = EasyXML::firstChildElementNamed(doc, "mixed", false);
	TiXmlNode* happiness = EasyXML::firstChildElementNamed(doc, "happiness", false);
	TiXmlNode* score = EasyXML::firstChildElementNamed(doc, "score", false);

	if (score)
	{
		mScore = EasyXML::getAttributeInt(score, "value", false, START_SCORE);
	}
	else
	{
		mScore = START_SCORE;
	}

	if (gain)
	{
		addTrials(mTrialData[TT_GAIN], EasyXML::getAttributeInt(gain, "count", false, NUM_GAIN_TRIALS));
	}

	if (lose)
	{
		addTrials(mTrialData[TT_LOSE], EasyXML::getAttributeInt(lose, "count", false, NUM_LOSE_TRIALS));
	}

	if (mixed)
	{
		addTrials(mTrialData[TT_MIXED], EasyXML::getAttributeInt(mixed, "count", false, NUM_MIXED_TRIALS));
	}

	if (happiness)
	{
		std::vector<int> listOfPositions;

		char* listOfNumbers = (char *) EasyXML::getText(happiness);

		char* first = strtok(listOfNumbers, " ");

		if (first)
		{
			listOfPositions.push_back(atoi(first));

			char* token;

			while (token = strtok(NULL, " "))
			{
				listOfPositions.push_back(atoi(token));
			}
		}

		std::random_shuffle(listOfPositions.begin(), listOfPositions.end());
		std::random_shuffle(mTrial.begin(), mTrial.end());

		if (EasyXML::getAttributeBool(happiness, "askbeforegame", false, false))
		{
			mTrial[0].happyAskBefore = true;
			mTrial[0].happyStartValue = 0.5f;
		}

		int pos = 0;

		for (int offset : listOfPositions)
		{
			pos += offset;

			if (pos < mTrial.size())
			{
				mTrial[pos].happyAskAfter = true;
				mTrial[pos].happyStartValue = 0.5f;

				printf("Happiness question after trial %d\n", pos);
			}
		}
	}
	
	delete doc;

#else
	addTrials(mTrialData[TT_GAIN], NUM_GAIN_TRIALS);
	addTrials(mTrialData[TT_LOSE], NUM_LOSE_TRIALS);
	addTrials(mTrialData[TT_MIXED], NUM_MIXED_TRIALS);

	std::random_shuffle(mTrial.begin(), mTrial.end());

	float tot = 0;

	mTrial[0].happyAskBefore = true;
	mTrial[0].happyStartValue = getRandomInitialHappinessPosition();
	mTrial[mTrial.size() - 1].happyAskAfter = true;
	mTrial[mTrial.size() - 1].happyStartValue = getRandomInitialHappinessPosition();

	float trialsPerQuestion = 1.0f / ((float) mTrial.size() / (float) (NUM_HAPPY_QUESTIONS - 1));

	for (int r = 0; r < mTrial.size(); r++)
	{
		if ((int) tot != (int) (tot + trialsPerQuestion) )
		{
			mTrial[r].happyAskAfter = true;
			mTrial[r].happyStartValue = getRandomInitialHappinessPosition();
			debugPrintf("Asking happy question after trial: %d\n", r);
		}

		tot += trialsPerQuestion;
	}

	mScore = START_SCORE;
#endif

	mCurrentTrial = -1;
}

RHGameScoring::Trial& RHGameScoring::getNextTrial()
{
	mCurrentTrial++;
	return mTrial[mCurrentTrial];
}

void RHGameScoring::setTrialResult(RHGameScoring::eResult success)
{
	mTrial[mCurrentTrial].result = success;
}

void RHGameScoring::setHappyAskResult(float happiness, float time)
{
	mTrial[mCurrentTrial].happyResult = happiness;
	mTrial[mCurrentTrial].happyAskTime = time;
}

void RHGameScoring::setSpinnerStats(float timeTaken, float finalAngle, bool directionRight)
{
	mTrial[mCurrentTrial].spinnerTime = timeTaken;
	mTrial[mCurrentTrial].spinnerAngle = finalAngle;
	mTrial[mCurrentTrial].spinnerDirectionRight = directionRight;
}

void RHGameScoring::setDescisionTime(float time)
{
	mTrial[mCurrentTrial].descisionTime = time;
}

void RHGameScoring::submitScore()
{
	//void submitGameData(MainMode::eGame gameId, ParamsMap params, SubmitCompletionHandler* handler);
	ServerComms::ParamsMap params;

	std::string submitSpinnerWinAmount;
	std::string submitSpinnerLoseAmount;
	std::string submitChoiceAmount;
	std::string submitTrialResult;
	std::string submitDecisionTime;
	std::string submitSpinTime;
	std::string submitSpinnerAngle;
	std::string submitHappiness;
	std::string submitHappinessTime;
	std::string submitHappinessStart;

	for (int r = 0; r < mTrial.size(); r++)
	{
		Trial& trial = mTrial[r];

		char str[128];
		sprintf(str, "%d,", trial.riskWinAmount);
		submitSpinnerWinAmount += str;

		sprintf(str, "%d,", trial.riskLoseAmount);
		submitSpinnerLoseAmount += str;

		sprintf(str, "%d,", trial.rewardAmount);
		submitChoiceAmount += str;

		sprintf(str, "%d,", (int) trial.result);
		submitTrialResult += str;

		sprintf(str, "%1.3f,", trial.descisionTime);
		submitDecisionTime += str;

		// Negate the spin time if if was anticlockwise.  This is a quick way of including this
		// flag without increasing the character count of the data submitted too much.
		sprintf(str, "%0.3f,", trial.spinnerDirectionRight? trial.spinnerTime: -trial.spinnerTime);
		submitSpinTime += str;

		sprintf(str, "%0.3f,", trial.spinnerAngle);
		submitSpinnerAngle += str;

		sprintf(str, "%1.3f,", trial.happyResult);
		submitHappiness += str;

		sprintf(str, "%1.3f,", trial.happyAskTime);
		submitHappinessTime += str;

		sprintf(str, "%1.3f,", trial.happyStartValue);
		submitHappinessStart += str;
	}

	params.insert(std::pair<std::string, std::string>("tr_spinnerwinamount", submitSpinnerWinAmount));
	params.insert(std::pair<std::string, std::string>("tr_spinnerloseamount", submitSpinnerLoseAmount));
	params.insert(std::pair<std::string, std::string>("tr_choiceamount", submitChoiceAmount));
	params.insert(std::pair<std::string, std::string>("tr_trialresult", submitTrialResult));
	params.insert(std::pair<std::string, std::string>("tr_decisiontime", submitDecisionTime));
	params.insert(std::pair<std::string, std::string>("tr_spintime", submitSpinTime));
	params.insert(std::pair<std::string, std::string>("tr_spinnerangle", submitSpinnerAngle));
	params.insert(std::pair<std::string, std::string>("tr_happiness", submitHappiness));
	params.insert(std::pair<std::string, std::string>("tr_happinesstime", submitHappinessTime));
	params.insert(std::pair<std::string, std::string>("tr_happinessstart", submitHappinessStart));

	ServerComms::getInstance()->submitGameData(Game::GAME_RISK_HAPPINESS, mScore, params, this);
}



void RHGameScoring::onSubmitGameDataCompleted(bool success, HttpConnection& conn)
{

}


RHGame::RHGame()
	: Singleton<RHGame>(this)
{

}


RHGame::~RHGame()
{
	SampleManager::stopAllSounds();
	ResourceManager::getInstance()->unload(1);
}

void RHGame::load()
{
	ResourceManager::getInstance()->load(1, "rh/rhres.ini");
}

void RHGame::init()
{
	getGameScoring().createLevel();

	WeakReference<RHGameWindow> game = RHGameWindow::create();
	game.lock()->setTrial(getGameScoring().getNextTrial());
	MainMode::getInstance()->changeWindow(game);
	Base::startMusic(1);
	addPlayCount();
}

void RHGame::trialFinished()
{
	if (RHGame::getGameScoring().isLastTrial())
	{
		endGame();
	}
	else
	{
		WeakReference<RHGameWindow> game = RHGameWindow::create();
		game.lock()->setTrial(getGameScoring().getNextTrial());
		MainMode::getInstance()->changeWindow(game);
	}
}

void RHGame::endGame()
{
	WeakReference<GameOverWindow> go = GameOverWindow::create();
	float score = RHGame::getInstance()->getGameScoring().getScore();
	go.lock()->setGame(RHGame::getInstance());
	go.lock()->setScore(score, GameOverWindow::SCORE_DISPLAY_INT);
	char str[256];
	sprintf(str, "I scored %d points on 'What makes me happy?' in The Great Brain Experiment!  Can you beat me?", 
		(int) score);

	go.lock()->setSocialPost(str);
	MainMode::getInstance()->changeWindow(go);			
}

void RHGame::update()
{

}

void RHGame::render()
{

}

