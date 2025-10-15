#include "gamebase.h"
#include "mainmode.h"
#include "frontendwindows.h"
#include "savedata.h"
#include "TextManager.h"

const char* Game::gGameShortName[Game::GAME_COUNT] = {"wm", "ft", "ab", "rh", "rd", "cd", "cc", "fs"};

void Game::setupExperimentGroup(int numGroups)
{
	int experimentGroup = SaveData::getInstance()->getValueInt(getGameShortName(getGameId()), "experimentgroup", -1);

	if (experimentGroup == -1)
	{
		// Not yet chosen which group we're in
		int userId = SaveData::getInstance()->getValueInt("server", "userid", -1);

		if (userId == -1)
		{
			// If we don't have a userid yet, pick a random experiment group
			experimentGroup = rand() % numGroups;
		}
		else
		{
			// If we do have a userId, use it to work out the experiment group.
			// This will help us get an even number of participants in each group.
			experimentGroup = userId % numGroups;
		}

		// Write the chosen value back to the save data
		SaveData::getInstance()->setValueInt(getGameShortName(getGameId()), "experimentgroup", experimentGroup);
		SaveData::getInstance()->commit();
	}

	mExperimentGroup = experimentGroup;
}


void Game::addPlayCount()
{
	int plays = SaveData::getInstance()->getValueInt(getGameShortName(getGameId()), "numplays", 0);
	SaveData::getInstance()->setValueInt(getGameShortName(getGameId()), "numplays", plays + 1);
	SaveData::getInstance()->commit();
}


GameWindow::~GameWindow()
{
	if (mPauseButton.isValid())
	{
		EntityManager::getInstance()->remove(mPauseButton.lock());
	}
    
    if (mPauseWindow.isValid())
    {
		EntityManager::getInstance()->remove(mPauseWindow.lock());
    }

	if (mExitGame)
	{
		MainMode::getInstance()->exitGame();
	}
}

void GameWindow::showPause()
{
	mPauseButton.lock()->setVisible(true);
	mPauseButton.lock()->setInteractive(true);
    mPauseWindow = WeakReference<PauseWindow>(NULL);
	mPause = false;
}

void GameWindow::hidePause()
{
	mPauseButton.lock()->setVisible(false);
	mPauseButton.lock()->setInteractive(false);
	mPause = true;
}

void GameWindow::exitGame(bool defaultBehaviour)
{
	mExitGame = true;

	if (defaultBehaviour)
	{
		MainMode::getInstance()->changeWindow(GameSelectWindow::create());
	}
}

void GameWindow::setup()
{
	setState(STATE_INTRO);
	TransitionWindow::setup();
	
	mPauseButton = Button::create(Vec2(0, 0), Vec2(64, 64), 9, NULL, mThis);
	mPauseButton.lock()->setText(TextManager::getInstance()->getText("menu"));
	mPauseButton.lock()->setTextColour(255, 255, 255);
	mPauseButton.lock()->setTextSize(0.5f);
#ifdef __ANDROID__
	mPauseButton.lock()->setKeyTrigger(Base::KEY_BACK_BUTTON);
#endif

	mPause = false;
	mExitGame = false;
}

bool GameWindow::update()
{
	return TransitionWindow::update();
}

void GameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mPauseButton) && (eventType == Button::EVENT_CLICK))
	{
		pause();
	}
}

void GameWindow::pause()
{
	if (!mPause)
	{
		onPause();
		hidePause();
        mPauseWindow = PauseWindow::create(mThis);
	}
}

Reference<PauseWindow> PauseWindow::create(WeakReference<GameWindow> gameWindow)
{
    Reference<PauseWindow> b(new PauseWindow(Vec2(0, 0), Vec2(640, 960), 8, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup(gameWindow);
    return b;
}

PauseWindow::~PauseWindow()
{
	if (mContinueButton.isValid())
	{
		EntityManager::getInstance()->remove(mContinueButton.lock());
		EntityManager::getInstance()->remove(mExitButton.lock());
	}
}

void PauseWindow::setup(WeakReference<GameWindow> gameWindow)
{
	Window::setup();

	mContinueButton = Button::create(Vec2(320 - 192/2, 450), Vec2(192, 64), 9, Texture::getRes(RSC("button192")), mThis); 
	mContinueButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mContinueButton.lock()->setTextColour(32, 64, 32);
	mContinueButton.lock()->setTextSize(0.7f);
#ifdef __ANDROID__
	mContinueButton.lock()->setKeyTrigger(Base::KEY_BACK_BUTTON);
#endif

	mExitButton = Button::create(Vec2(320 - 192/2, 550), Vec2(192, 64), 9, Texture::getRes(RSC("button192")), mThis); 
	mExitButton.lock()->setText(TextManager::getInstance()->getText("exit"));
	mExitButton.lock()->setTextColour(32, 64, 32);
	mExitButton.lock()->setTextSize(0.7f);

	mGameWindow = gameWindow;
}

void PauseWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mContinueButton) && (eventType == Button::EVENT_CLICK))
	{
		EntityManager::getInstance()->remove(mThis.lock());
		mGameWindow.lock()->onUnpause();
		mGameWindow.lock()->showPause();
	}

	if ((object == mExitButton) && (eventType == Button::EVENT_CLICK))
	{
		StackedWindow::clearStack();
		EntityManager::getInstance()->remove(mThis.lock());
		mGameWindow.lock()->exitGame();
		mGameWindow.lock()->onExitGame();

		if (MainMode::getInstance()->isMovisensXSMode())
		{
			Base::requestExitToOS();
		}
	}
}

void PauseWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x + 320 - 160, wp.y + 480 - 265, 255, 0.5f, 255, 255, 255);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y +480 - 240, 640, TextManager::getInstance()->getText("menu"), 255, 0.7f, Font::ALIGN_CENTRE, 255, 255, 255);
}


