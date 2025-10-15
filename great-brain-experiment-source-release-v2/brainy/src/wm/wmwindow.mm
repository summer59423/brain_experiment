#include "wmgame.h"
#include "wmwindow.h"
#include "wmendlevel.h"
#include "mainmode.h"
#include "easyxml.h"
#include "TextManager.h"

void WMBoard::State::clear()
{
	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			mBoard[x][y] = TILE_EMPTY;
		}
	}
}

int WMBoard::State::getTargetCount()
{
	int count = 0;

	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			if (mBoard[x][y] == TILE_TARGET)
			{
				count++;
			}
		}
	}

	return count;
}

int WMBoard::State::getDistractorCount()
{
	int count = 0;

	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			if (mBoard[x][y] == TILE_DISTRACTOR)
			{
				count++;
			}
		}
	}

	return count;
}

void WMBoard::State::rotate(int rotations)
{
	eTile newBoard[BOARD_WIDTH][BOARD_HEIGHT];

	for (int r = 0; r < rotations; r++)
	{
		for (int y = 0; y < BOARD_HEIGHT; y++)
		{
			for (int x = 0; x < BOARD_WIDTH; x++)
			{
				newBoard[x][y] = mBoard[BOARD_HEIGHT - 1 - y][x];
			}
		}

		for (int y = 0; y < BOARD_HEIGHT; y++)
		{
			for (int x = 0; x < BOARD_WIDTH; x++)
			{
				mBoard[x][y] = newBoard[x][y];
			}
		}
	}
}

void WMBoard::State::readFromXML(TiXmlNode* node)
{
	mShowTime = ((float) (EasyXML::getAttributeInt(node, "delay")));// / 1000.0f;

	if ((EasyXML::getText(node) == NULL) || (std::string(EasyXML::getText(node)) == ""))
	{
		// No text in the node indicates an empty board
		clear();
	}
	else
	{
		std::string layout = std::string(EasyXML::getText(node));
		std::string stripped;

		// Strip all invalid characters from the string
		for (std::string::iterator p = layout.begin(); p != layout.end(); p++)
		{
			if ((*p == '.') || (*p == 'D') || (*p == 'T'))
			{
				stripped.push_back(*p);
			}
		}

		ASSERT_M(stripped.size() == BOARD_WIDTH * BOARD_HEIGHT, "Wrong number of characters in board definition '%s'", stripped.c_str());

		for (int y = 0; y < BOARD_HEIGHT; y++)
		{
			for (int x = 0; x < BOARD_WIDTH; x++)
			{
				switch (stripped[y * BOARD_WIDTH + x])
				{
					case 'T':
					{
						mBoard[x][y] = TILE_TARGET;
						break;
					}

					case 'D':
					{
						mBoard[x][y] = TILE_DISTRACTOR;
						break;
					}

					case '.':
					{
						mBoard[x][y] = TILE_EMPTY;
						break;
					}
				}
			}
		}
	}
}

bool WMBoard::Sequence::isOrdered() 
{
	int numTargetBoards = 0;

	for (std::vector<State>::iterator it = mState.begin(); it != mState.end(); it++)
	{
		if ((*it).getTargetCount() > 0)
		{
			numTargetBoards++;
		}
		debugPrintf("target: %d  distractor: %d\n", (*it).getTargetCount(), (*it).getDistractorCount());
	}

	debugPrintf("Tagetboads: %d\n", numTargetBoards);

	return numTargetBoards > 1;
}

void WMBoard::Sequence::readFromXML(TiXmlNode *node, int type, int difficulty)
{
	TiXmlNode* board = EasyXML::firstChildElementNamed(node, "board");

	mType = type;
	mDifficulty = difficulty;
	mId = EasyXML::getAttributeInt(node, "id");

	while (board)
	{
		WMBoard::State state;
		state.readFromXML(board);
		mState.push_back(state);

		board = board->NextSibling("board");
	}
}

void WMBoard::Sequence::rotate(int rotations)
{
	for (int r = 0; r < mState.size(); r++)
	{
		mState[r].rotate(rotations);
	}

	mRotation = rotations;
}

Reference<WMBoard> WMBoard::create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent)
{
    Reference<WMBoard> b(new WMBoard(pos, size, z, parent));
    b->init(b);
    b->setup();
    return b;	
}

void WMBoard::setup()
{
	Vec2 boardPos = getWorldPos();
	Vec2 boardSpacing = Vec2(164, 164);

	setAlwaysUpdate(true);
	setAlwaysRender(true);

	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			mBoard[x][y] = Button::create(boardPos + boardSpacing * Vec2(x, y), boardSpacing, 
				getZOrder() + 1, Texture::getRes(RSC("red")), mThis);
				
			mBoard[x][y].lock()->setAlwaysUpdate(true);
			mBoard[x][y].lock()->setAlwaysRender(true);
			
			mBoard[x][y].lock()->setVisible(false);
		}
	}
	
	Window::setup();
}

bool WMBoard::update()
{
	int alpha = (mGlowTimer.getElapsed() / 0.1f) * 255.0f;

	alpha = CLAMP(alpha, 0, 255);

	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			if (mBoard[x][y].isValid())
			{
				mBoard[x][y].lock()->setAlpha(alpha);
			}
		}
	}

	return true;
}

void WMBoard::pause()
{
	mSequenceTimer.pause();
}

void WMBoard::unPause()
{
	mSequenceTimer.resume();
}

void WMBoard::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && eventType == Button::EVENT_CLICK)
	{
		for (int y = 0; y < BOARD_HEIGHT; y++)
		{
			for (int x = 0; x < BOARD_WIDTH; x++)
			{
				if (object == mBoard[x][y])
				{
					if (mParent.isValid())
					{
						Vec2* pos = new Vec2(x, y);
						mParent.lock()->onEvent(mThis, WMBoard::getClassType(), EVENT_BOARD_SELECT, (void *) pos); 

						mBoard[x][y].lock()->setTexture(Texture::getRes(RSC("red")));
						mBoard[x][y].lock()->setInteractive(false);
						Sample::getRes(RSC("place"))->play(0.5f, 1.0f);
					}					
				}
			}
		}
	}

}

void WMBoard::playSequence(Sequence* sequence)
{
	// Set up timer and show the first state in the sequence
	mSequence = *sequence;
	mSequencePos = 0;
	mSequenceTimer.setPeriod(mSequence.mState[0].mShowTime / 1000.0f);
	mSequenceTimer.setHandler(this);
	mSequenceTimer.restart();
	mSequencePlaying = true;
	setState(mSequence.mState[0]);
	playBoardSounds();
	mGlowTimer.restart();
	debugPrintf("Playing sequence %d with rotation %d\n", sequence->mId, sequence->mRotation);
}

void WMBoard::timerExpired(Timer* timer, int category, void* data)
{
	if (mSequencePos == mSequence.mState.size() - 1)
	{
		// Sequence finished, stop playing
		mSequencePlaying = false;
	}
	else
	{
		// Show the next board in the sequence
		mSequencePos++;
		setState(mSequence.mState[mSequencePos]);
		mSequenceTimer.setPeriod(mSequence.mState[mSequencePos].mShowTime / 1000.0f);
		mSequenceTimer.restart();
		mGlowTimer.restart();
		playBoardSounds();


	}
}

void WMBoard::playBoardSounds()
{
	if (mSequence.mState[mSequencePos].getDistractorCount() > 0)
	{
		Sample::getRes(RSC("distractor"))->play(0.5f, 1.0f);
	}

	for (int r = 0; r < mSequence.mState[mSequencePos].getTargetCount(); r++)
	{
		char str[32];

		if (r < 4)
		{
			sprintf(str, "beep%d", 5 - r);
			Sample::getRes(RSC(str))->play(0.5f, 1.0f);
		}
	}
}


void WMBoard::setInputMode(bool en, bool setVisibility)
{
	mInputMode = en;
	
	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			mBoard[x][y].lock()->setInteractive(en);	

			if (setVisibility)
			{
				mBoard[x][y].lock()->setVisible(en);	
				mBoard[x][y].lock()->setTexture(NULL /*Texture::getRes(RSC("red"))*/);
			}
		}
	}
}

void WMBoard::setState(const WMBoard::State& state)
{
	mState = state;

	for (int y = 0; y < BOARD_HEIGHT; y++)
	{
		for (int x = 0; x < BOARD_WIDTH; x++)
		{
			switch (state.mBoard[x][y])
			{
				case TILE_EMPTY:
				{
					mBoard[x][y].lock()->setVisible(false);
					break;
				}

				case TILE_TARGET:
				{
					mBoard[x][y].lock()->setVisible(true);
					mBoard[x][y].lock()->setTexture(Texture::getRes(RSC("red")));
					break;
				}

				case TILE_DISTRACTOR:
				{
					mBoard[x][y].lock()->setVisible(true);
					mBoard[x][y].lock()->setTexture(Texture::getRes(RSC("yellow")));
					break;
				}
			}

			mBoard[x][y].lock()->setAlpha(0);
		}
	}
}


Reference<WMGameWindow> WMGameWindow::create()
{
    Reference<WMGameWindow> b(new WMGameWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

WMGameWindow::~WMGameWindow()
{
}

void WMGameWindow::setup()
{
	WMGame::getInstance()->getGameScoring().createLevel();

	mBoard = WMBoard::create(Vec2(5, 5 + 32), Vec2(512, 512), 1, mThis);

	setWMState(WM_STATE_GET_READY);

	GameWindow::setup();	

	mShownOrderedMessage = false;
}

void WMGameWindow::setWMState(eWMState wmState)
{
	switch (wmState)
	{
		case WM_STATE_GET_READY:
		{
			WMBoard::Sequence seq = WMGame::getInstance()->getGameScoring().getNextTrial();
			mInputSequence = seq;

			WMBoard::State st;
			st.clear();
			mBoard.lock()->setState(st);
			BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("wmclosely"), 1.2f, 5, mThis);
			Sample::getRes(RSC("level"))->play(0.5f, 1.0f);
			break;
		}

		case WM_STATE_FIRST_ORDERED:
		{
			BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("wmorder"), 2.0f, 5, mThis);
			Sample::getRes(RSC("level"))->play(0.5f, 1.2f);
			break;
		}

		case WM_STATE_PLAY_SEQUENCE:
		{

			mBoard.lock()->setInputMode(false);
			mBoard.lock()->playSequence(&mInputSequence);


			break;
		}

		case WM_STATE_INPUT:
		{
			mBoard.lock()->setInputMode(true);
			mInputSequenceStage = 0;
			

			BounceImage::create(Vec2(320, 850), Vec2(1200, 256), TextManager::getInstance()->getText("wmglow"), 2.0f, 5, mThis);
			break;
		}

		case WM_STATE_TRIAL_FINISH:
		{
			mBoard.lock()->setInputMode(false, false);

			if (WMGame::getInstance()->getGameScoring().getLastTrialResult())
			{
				BounceImage::create(Vec2(320, 300), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.0f, 7, mThis);
				Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);
			}
			else
			{
				BounceImage::create(Vec2(320, 300), Vec2(256, 256), Texture::getRes(RSC("cross")), 1.0f, 7, mThis);
				Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);
			}
			break;
		}

		case WM_STATE_LEVEL_FINISH:
		{
			mBoard.lock()->setInputMode(false, false);
			BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("wmfinished"), 1.0f, 5, mThis);
			WMGame::getInstance()->getGameScoring().finishLevel();
			break;
		}
	}

	mWMState = wmState;
	mWMStateTimer.restart();
}

void WMGameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (mWMState == WM_STATE_INPUT)
	{
		if (object == mBoard && eventType == WMBoard::EVENT_BOARD_SELECT)
		{
			Vec2* pos = (Vec2 *) eventData;

			int x = (int) pos->x;
			int y = (int) pos->y;
			delete pos;

			markAnswer(x, y);		
		}
	}

	GameWindow::onEvent(object, classType, eventType, eventData);
}

void WMGameWindow::onExitGame()
{
}

void WMGameWindow::markAnswer(int x, int y)
{
	WMBoard::State& state = mInputSequence.mState[mInputSequenceStage];

	while ((state.getTargetCount() == 0) && (mInputSequenceStage != mInputSequence.mState.size() - 1))
	{
		mInputSequenceStage++;
		state = mInputSequence.mState[mInputSequenceStage];
	}

	if (state.mBoard[x][y] == WMBoard::TILE_TARGET)
	{
		// Correct answer!

		state.mBoard[x][y] = WMBoard::TILE_EMPTY;

		while ((state.getTargetCount() == 0) && (mInputSequenceStage != mInputSequence.mState.size() - 1))
		{
			mInputSequenceStage++;
			state = mInputSequence.mState[mInputSequenceStage];
		}

		if ((mInputSequenceStage == mInputSequence.mState.size() - 1) && (state.getTargetCount() == 0))
		{
			// Completed sequence!

			// Mark correct
			WMGame::getInstance()->getGameScoring().setTrialResult(true, mWMStateTimer.getElapsed());

			// Proceed to next trial
			setWMState(WM_STATE_TRIAL_FINISH);
		}

	}
	else
	{
		// Mark incorrect
		WMGame::getInstance()->getGameScoring().setTrialResult(false, mWMStateTimer.getElapsed());

		if ((state.mBoard[x][y] == WMBoard::TILE_DISTRACTOR) && (!WMGame::getInstance()->hasWarnedYellow()))
		{
			BounceImage::create(Vec2(320, 150), Vec2(1200, 256), TextManager::getInstance()->getText("wmyellow"), 1.5f, 5, mThis);
			WMGame::getInstance()->setWarnedYellow();
		}

		// Proceed to next trial
		if (WMGame::getInstance()->getGameScoring().isLevelFinished())
		{
			setWMState(WM_STATE_TRIAL_FINISH);
		}
		else
		{
			setWMState(WM_STATE_TRIAL_FINISH);
		}
	}
}

void WMGameWindow::onPause()
{
	mWMStateTimer.pause();
	mBoard.lock()->pause();
}

void WMGameWindow::onUnpause()
{
	mWMStateTimer.resume();
	mBoard.lock()->unPause();
}

bool WMGameWindow::update()
{
/*	if (Base::getKeyPressed(SDLK_SPACE))
	{
	}*/

	switch (mWMState)
	{
		case WM_STATE_GET_READY:
		{
			if (mWMStateTimer.getElapsed() > 1.5f)
			{
				if (mInputSequence.isOrdered() && !mShownOrderedMessage)
				{
					setWMState(WM_STATE_FIRST_ORDERED);
					mShownOrderedMessage = true;
				}
				else
				{
					setWMState(WM_STATE_PLAY_SEQUENCE);
				}
			}
			break;
		}

		case WM_STATE_FIRST_ORDERED:
		{
			if (mWMStateTimer.getElapsed() > 2.5f)
			{
				setWMState(WM_STATE_PLAY_SEQUENCE);
			}	
			break;
		}

		case WM_STATE_PLAY_SEQUENCE:
		{
			if (!mBoard.lock()->isPlayingSequence())
			{
				setWMState(WM_STATE_INPUT);
			}
			
			break;
		}

		case WM_STATE_INPUT:
		{
			if (mWMStateTimer.getElapsed() > INPUT_TIME_LIMIT)
			{
				WMGame::getInstance()->getGameScoring().setTrialResult(false, INPUT_TIME_LIMIT);

				BounceImage::create(Vec2(320, 150), Vec2(1200, 256), TextManager::getInstance()->getText("wmslow"), 1.0f, 5, mThis);

				// Proceed to next trial
				if (WMGame::getInstance()->getGameScoring().isLevelFinished())
				{
					setWMState(WM_STATE_LEVEL_FINISH);
				}
				else
				{
					setWMState(WM_STATE_TRIAL_FINISH);
				}
			}			

			break;
		}

		case WM_STATE_TRIAL_FINISH:
		{
			if (mWMStateTimer.getElapsed() > 1.2f)
			{
				if (WMGame::getInstance()->getGameScoring().isLevelFinished())
				{
					setWMState(WM_STATE_LEVEL_FINISH);
				}
				else
				{
					setWMState(WM_STATE_GET_READY);
				}
			}

			break;
		}

		case WM_STATE_LEVEL_FINISH:
		{


			if (mWMStateTimer.getElapsed() > 1.5f)
			{
				MainMode::getInstance()->changeWindow(WMEndLevelWindow::create());
				setWMState(WM_STATE_NONE);
			}


			break;
		}
	}

	return TransitionWindow::update();
}

void WMGameWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	int position = WMGame::getInstance()->getGameScoring().getCurrentTrial();
	int trials = WMGame::getInstance()->getGameScoring().getNumTrials();

	if (mWMState == WM_STATE_INPUT)
	{
		float alpha = CLAMP(mWMStateTimer.getElapsed() / 0.3f, 0, 1.0f);

		float glow = 0.3f + CLAMP((sinf(mWMStateTimer.getElapsed() * 3.0f) * 0.10f), 0.0f, 0.10f);

		int finalAlpha = (int) (alpha * glow * 255.0f);

		Texture::getRes(RSC("bgglow"))->draw(wp.x, wp.y, finalAlpha, 1.0f, finalAlpha, finalAlpha, finalAlpha);
	}
}

