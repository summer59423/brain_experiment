#ifndef _GAMEBASE_H_
#define _GAMEBASE_H_

#include "textwindow.h"
#include "timer.h"
#include "transitionwindow.h"

class Game
{


public:
	enum eGameId
	{
		GAME_WORKING_MEMORY = 0,
		GAME_FRUIT_TAP = 1,
		GAME_ATTENTIONAL_BLINK = 2,
		GAME_RISK_HAPPINESS = 3,
		GAME_RADAR = 4,
		GAME_CARD = 5,
		GAME_COCONUT = 6,
		GAME_FISH = 7,

		GAME_COUNT
	};

	static const char* gGameShortName[GAME_COUNT];
	Game() : mExperimentGroup(-1) { }
	virtual ~Game() { }

	virtual void preLoad() { }

	virtual void load() = 0;
	virtual void init() = 0;
	virtual void update() = 0;
	virtual void render() = 0;
	virtual void submitScore() = 0;

	static std::string getGameShortName(eGameId gameId) { return gGameShortName[(eGameId) gameId]; }
	virtual eGameId getGameId() = 0;

	void addPlayCount();

	void setupExperimentGroup(int numGroups);
	int getExperimentGroup() { return mExperimentGroup; }


protected:
	int		mExperimentGroup;

};

class GameWindow;

class PauseWindow : public Window
{
	ENTITY_IMPL(PauseWindow, Window, 30505);

public:
	virtual ~PauseWindow();

	static Reference<PauseWindow> create(WeakReference<GameWindow> gameWindow);

	virtual void		setup(WeakReference<GameWindow> gameWindow);

	virtual void		onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual void render();

protected:
	WeakReference<Button>		mContinueButton;
	WeakReference<Button>		mExitButton;
	WeakReference<GameWindow>	mGameWindow;
};



class GameWindow : public TransitionWindow
{
	ENTITY_IMPL(GameWindow, TransitionWindow, 305);

public:
	enum eGameState
	{
		STATE_INTRO = 0,
		STATE_PLAYING,
		STATE_PAUSE,
		STATE_FINISH,
		STATE_GAME_OVER
	};

	virtual				~GameWindow();

	virtual void		setup();
	virtual bool		update();

	virtual void		setState(eGameState state) { mGameState = state; }

	virtual void		onPause() { }
	virtual void		onUnpause() { }
	virtual void		onExitGame() { }

	virtual void		onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	void				showPause();
	void				hidePause();

	void				pause();

	bool				isPaused() { return mPause; }

	virtual void		exitGame(bool defaultBehaviour = true);

protected:

	eGameState				mGameState;
	Timer					mGameTimer;
	WeakReference<Button>	mPauseButton;
	bool					mPause;
	bool					mExitGame;
    WeakReference<PauseWindow>  mPauseWindow;
};


#endif

