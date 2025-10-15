#ifndef _FTGAME_H_
#define _FTGAME_H_

#include "base.h"
#include "button.h"
#include "ftwindow.h"
#include "ftscoring.h"
#include "mainmode.h"
#include <vector>

class FTGameWindow;


class FTGame : public Game, public Singleton<FTGame>
{

public:
	FTGame();
	virtual ~FTGame();

	virtual Game::eGameId getGameId() { return Game::GAME_FRUIT_TAP; }

	virtual void load();
	virtual void init();
	virtual void update();
	virtual void render();
	virtual void submitScore() { getGameScoring().submitScores(); }

	FTGameScoring& getGameScoring() { return mGameScore; }

protected:
	WeakReference<FTGameWindow>		mWindow;	
	FTGameScoring					mGameScore;
};

#endif
