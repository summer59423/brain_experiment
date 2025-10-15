#ifndef _WMWINDOW_H_
#define _WMWINDOW_H_

#include "base.h"
#include "gamebase.h"
#include "button.h"
#include "textwindow.h"
#include "timer.h"
#include <vector>

class TiXmlNode;


class WMBoard : public Window, public TimerHandler
{
	ENTITY_IMPL(WMBoard, Window, 306);

public:
	static const int BOARD_WIDTH = 4;
	static const int BOARD_HEIGHT = 4;
	static const int EVENT_BOARD_SELECT = 100;

	enum eTile
	{
		TILE_EMPTY = 0,
		TILE_TARGET,
		TILE_DISTRACTOR
	};

	struct State
	{
		eTile mBoard[BOARD_WIDTH][BOARD_HEIGHT];
		int	mShowTime;

		void clear();
		void addTarget(int x, int y) { mBoard[x][y] = TILE_TARGET; }
		void addDistractor(int x, int y) { mBoard[x][y] = TILE_DISTRACTOR; }
		int getTargetCount();
		int getDistractorCount();
		void rotate(int rotations);

		void readFromXML(TiXmlNode* node);
	};

	struct Sequence
	{
		std::vector<State>	mState;
		int					mId;
		int					mType;
		int					mDifficulty;
		int					mRotation;

		void readFromXML(TiXmlNode* node, int type, int difficulty);
		void rotate(int rotations);
		bool isOrdered() ;
	};

	static Reference<WMBoard>		create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent);

	virtual void					onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual void					setup();
	virtual bool					update();

	void							playSequence(Sequence* sequence);
	bool							isPlayingSequence() { return mSequencePlaying; }

	void							setState(const WMBoard::State& state);

	virtual void					timerExpired(Timer* timer, int category, void* data);

	void							pause();
	void							unPause();

	void							setInputMode(bool en, bool setVisibility = true);

	void							playBoardSounds();

protected:
	WeakReference<Button>		mBoard[BOARD_WIDTH][BOARD_HEIGHT];
	State						mState;
	
	Sequence					mSequence;
	Timer						mSequenceTimer;
	int							mSequencePos;
	bool						mSequencePlaying;

	Timer						mGlowTimer;

	bool						mInputMode;
};



class WMGameWindow : public GameWindow
{
	ENTITY_IMPL(WMGameWindow, GameWindow, 306);

public:
	static const int INPUT_TIME_LIMIT = 10;

	enum eWMState
	{
		WM_STATE_GET_READY = 0,
		WM_STATE_PLAY_SEQUENCE,
		WM_STATE_INPUT,
		WM_STATE_TRIAL_FINISH,
		WM_STATE_LEVEL_FINISH,
		WM_STATE_FIRST_ORDERED,
		WM_STATE_NONE
	};

	static Reference<WMGameWindow> create();

	virtual					~WMGameWindow();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	virtual void			onPause();
	virtual void			onUnpause();

	void					setWMState(eWMState state);

	virtual void			onExitGame();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	void					markAnswer(int x, int y);

protected:
	void					dropFruit();

	WeakReference<WMBoard>	mBoard;
	eWMState				mWMState;
	Timer					mWMStateTimer;

	WMBoard::Sequence		mInputSequence;
	int						mInputSequenceStage;

	bool					mShownOrderedMessage;
};


#endif
