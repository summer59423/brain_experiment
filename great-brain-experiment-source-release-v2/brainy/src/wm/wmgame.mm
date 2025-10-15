#include "wmwindow.h"
#include "wmgame.h"
#include "mainmode.h"
#include "easyxml.h"
#include "tinyxml/tinyxml.h"
#import "../../../engine/src/android/base.h"
#include <algorithm>

static const int LOSE_FAILURES_PER_TYPE = 2;

WMGameScoring::WMGameScoring()
	: mLevel(-1)
{
	mTrialData.loadFromXML("wm/wmtrials.xml");
	mNumTrialTypes = mTrialData.getNumTypes();
	mTrialsOfEachTypePerLevel = mTrialData.getTrialsOfEachTypePerLevel();
	createGame();
}

WMGameScoring::~WMGameScoring()
{

}

void WMGameScoring::createGame()
{
	mDifficulty.clear();
	mFailures.clear();

	mGameFailed = false;
	mLevel = -1;

	for (int r = 0; r < mNumTrialTypes; r++)
	{
		mDifficulty.push_back(1);
		mFailures.push_back(0);
	}

	mLevelScore.clear();

	mSubmitTrialId = "";
	mSubmitTrialRot = "";
	mSubmitTimeTaken = "";
	mSubmitSuccess = "";
	mDifficultyDrops = 0;
}

bool WMGameScoring::isTrialTypeEnabled(int type)
{
	return mTrialTypeEnabled == "" || (mTrialTypeEnabled.find('0' + type) != std::string::npos);
}

void WMGameScoring::createLevel()
{
	mNumLevels = 8;
	int maxTrials = mNumTrialTypes * mTrialsOfEachTypePerLevel;
	mNumTrials = 0;

	mTrial.clear();

	mTrialTypeEnabled = "";

    if (MainMode::getInstance()->isMovisensXSMode())
    {
        mTrialTypeEnabled = Base::getMovisensXSConfigParameter("trialtypes");
    }

	for (int r = 0; r < maxTrials; r++)
	{
		int type = r / mTrialsOfEachTypePerLevel;
		int diff = mDifficulty[type];

		if ((mFailures[type] < LOSE_FAILURES_PER_TYPE))
		{
		    if (isTrialTypeEnabled(type))
		    {
                Trial trial;

                WMBoard::Sequence seq = mTrialData.getRandomSequence(type, diff);

                trial.mSequence = seq;
                trial.result = false;
                trial.mTrialType = type;
                trial.mSequence.mRotation = 0;
                trial.mSequence.rotate(rand() % 4);

                mTrial.push_back(trial);
                mNumTrials++;
            }
		}
	}


	std::random_shuffle(mTrial.begin(), mTrial.end());

	mCurrentTrial = 0;
	mLevel++;

	// TODO: Read this from XML
/*	mNumTrialTypes = 1;
	mNumLevels = 3;
	mCurrentTrial = 0;
	mLevel++;
	debugPrintf("starting level %d", mLevel);

	mNumTrials = mNumTrialTypes * 2;
	
	for (int r = 0; r < mNumTrials; r++)
	{
		mDifficulty.push_back(0);
	}

	for (int r = 0; r < mNumTrials; r++)
	{
		Trial trial;
		
		trial.result = false;
		trial.mTrialType = r / 2;

		WMBoard::Sequence& seq = trial.mSequence;

		seq.mState.push_back(WMBoard::State());
		seq.mState[0].addTarget(0, 1);
		seq.mState[0].addTarget(3, 2);
		seq.mState[0].addDistractor(1, 0);
		seq.mState[0].addDistractor(3, 3);
		seq.mState[0].mShowTime = 500;

		seq.mState.push_back(WMBoard::State());
		seq.mState[1].addTarget(2, 0);
		seq.mState[1].addTarget(2, 1);
		seq.mState[1].addDistractor(3, 0);
		seq.mState[1].addDistractor(3, 2);
		seq.mState[1].mShowTime = 500;

		seq.mState.push_back(WMBoard::State());
		seq.mState[2].addTarget(1, 0);
		seq.mState[2].addTarget(1, 1);
		seq.mState[2].addDistractor(0, 0);
		seq.mState[2].addDistractor(0, 2);
		seq.mState[2].mShowTime = 500;

		mTrial.push_back(trial);
	}

	random_shuffle(mTrial.begin(), mTrial.end());*/
}

void WMGameScoring::setTrialResult(bool passed, float timeTaken)
{
	mTrial[mCurrentTrial].result = passed;
	mTrial[mCurrentTrial].timeTaken = timeTaken;
	mCurrentTrial++;
}

bool WMGameScoring::getTrialResult(int num)
{
	return mTrial[num].result;
}

bool WMGameScoring::getLastTrialResult()
{
	if (mCurrentTrial == 0)
	{
		return false;
	}
	else
	{
		return mTrial[mCurrentTrial - 1].result;
	}
}

bool WMGameScoring::isLevelFinished()
{
	return mCurrentTrial == mNumTrials;
}

WMBoard::Sequence WMGameScoring::getNextTrial()
{
	return mTrial[mCurrentTrial].mSequence;
}

int WMGameScoring::getCurrentTrial()
{
	return mCurrentTrial;
}

int WMGameScoring::getNumTrials()
{
	return mNumTrials;
}

bool WMGameScoring::isGameFinished()
{
	return (mLevel >= mNumLevels - 1) || (mGameFailed);
}

void WMGameScoring::finishLevel()
{
	// Record results for later submission
	for (int r = 0; r < mNumTrials; r++)
	{
		char str[1024];
		
		sprintf(str, "%d,", mTrial[r].mSequence.mId);
		mSubmitTrialId += str;

		sprintf(str, "%d,", mTrial[r].mSequence.mRotation);
		mSubmitTrialRot += str;

		sprintf(str, "%0.3f,", mTrial[r].timeTaken);
		mSubmitTimeTaken += str;

		sprintf(str, "%d,", mTrial[r].result == true? 1: 0);
		mSubmitSuccess += str;
	}

	std::vector<bool> levelsToAdvance;

	for (int r = 0; r < mNumTrialTypes; r++)
	{
		levelsToAdvance.push_back(false);
	}

	int advancingLevels = 0;

	for (int r = 0; r < mNumTrials; r++)
	{
		if ((mTrial[r].result == true) && (levelsToAdvance[mTrial[r].mTrialType] == false)
			&& (mDifficulty[mTrial[r].mTrialType] < mTrialData.getMaxDifficulty()))
		{
			levelsToAdvance[mTrial[r].mTrialType] = true;
			advancingLevels++;
		}
	}


	bool earlyOut = true;

	for (int r = 0; r < mNumTrials; r++)
	{
		if (mDifficulty[mTrial[r].mTrialType] != mTrialData.getMaxDifficulty() &&
			mFailures[mTrial[r].mTrialType] < LOSE_FAILURES_PER_TYPE)
		{
			earlyOut = false;
		}
	}

	debugPrintf("Advancing %d levels\n", advancingLevels);

	for (int r = 0; r < mNumTrialTypes; r++)
	{
		if (isTrialTypeEnabled(r)) {
			if (levelsToAdvance[r]) {
				if (mDifficulty[r] != mTrialData.getMaxDifficulty()) {
					mDifficulty[r]++;
				}

				mFailures[r] = 0;
			} else if (!levelsToAdvance[r] && mDifficulty[r] == 1 && mDifficultyDrops < 5) {
				mDifficulty[r]--;
				mDifficultyDrops++;

				if (mFailures[r] < LOSE_FAILURES_PER_TYPE) {
					mFailures[r]++;
				}
			} else if (!levelsToAdvance[r]) {
				if (mFailures[r] < LOSE_FAILURES_PER_TYPE) {
					mFailures[r]++;
				}
			}
		}
	}

	bool failed = true;
	for (int r = 0; r < mNumTrialTypes; r++)
	{
		if (mFailures[r] < LOSE_FAILURES_PER_TYPE && isTrialTypeEnabled(r))
		{
			failed = false;
		}
	}


	mGameFailed = failed | earlyOut;

	for (int r = 0; r < mNumTrialTypes; r++)
	{
		debugPrintf("Trial type: %d, Difficulty: %d,  Failures: %d Enabled: %d\n", r , mDifficulty[r], mFailures[r], isTrialTypeEnabled(r));
	}

	float levelScore = 0;

	for (int r = 0; r < mNumTrialTypes; r++)
	{
		levelScore += mDifficulty[r];
	}

	levelScore /= (float) mNumTrialTypes;

	mLevelScore.push_back(levelScore);
}

void WMGameScoring::submitScore()
{
	//void submitGameData(MainMode::eGame gameId, ParamsMap params, SubmitCompletionHandler* handler);
	ServerComms::ParamsMap params;

	params.insert(std::pair<std::string, std::string>("tr_trialid", mSubmitTrialId));
	params.insert(std::pair<std::string, std::string>("tr_trialrot", mSubmitTrialRot));
	params.insert(std::pair<std::string, std::string>("tr_timetaken", mSubmitTimeTaken));
	params.insert(std::pair<std::string, std::string>("tr_success", mSubmitSuccess));

	ServerComms::getInstance()->submitGameData(Game::GAME_WORKING_MEMORY, mLevelScore[mLevelScore.size() - 1] * 100.0f, params, this);
}

void WMGameScoring::onSubmitGameDataCompleted(bool success, HttpConnection& conn)
{

}



/*

 Here is the spec for the trials XML file:

<trials numtypes="6">			
<!-- 'numtrials' defines the number of types of trial (A - F in the document) -->
	<level difficulty="2">		
	<!-- difficulty indicates the number of targets present -->
		<trial type="0">		
		<!-- type indicates the type of trial A - F in design document -->

			<!-- Each trial includes a number of boards, these are shown sequentially -->
			<!-- The game autmatically enforces the ordering requirements 
				 when accepting answers -->
			<!-- It also selects random trials from those available -->
			
			<!-- '.' = Empty space, 'T' = Target (red circle), 
				 'D' = Distractor (yellow circle) -->
			<board delay="1000">
				.T..
				....
				..T.
				....
			</board>

			<!-- Wait for one second using an empty board -->
			<board delay="1000">
			</board>

		</trial>
	</level>

	<level difficulty="1">

		<trial type="5">

			<board delay="500">
				.T..
				....
				....
				....
			</board>

			<board delay="500">
				....
				....
				..D.
				....
			</board>

			<board delay="500">
				....
				....
				....
				T...
			</board>

			<board delay="500">
				....
				...D
				....
				....
			</board>

			<!-- Wait for one second using an empty board -->
			<board delay="1000">
			</board>
		</level>
	</trial>
</trials>
*/


WMGame::WMGame()
	: Singleton<WMGame>(this)
{

}


WMGame::~WMGame()
{
	SampleManager::stopAllSounds();
	ResourceManager::getInstance()->unload(1);
}


void WMGame::load()
{
	ResourceManager::getInstance()->load(1, "wm/wmres.ini");
}

void WMGame::init()
{
	mWarnedYellow = false;
	getGameScoring().createGame();
	MainMode::getInstance()->changeWindow(WMGameWindow::create());
	Base::startMusic(1);
	addPlayCount();
}

void WMGame::update()
{

}

void WMGame::render()
{


}

