#ifndef _GAMEOVERWINDOW_H_
#define _GAMEOVERWINDOW_H_

#include "base.h"
#include "textwindow.h"
#include "gamebase.h"
#include <vector>
#include "graphics.h"
#include "servercomms.h"
#include "tinyxml/tinyxml.h"

class SymbolGraphMarker : public Window
{

	ENTITY_IMPL(SymbolGraphMarker, Window, 351);

public:
	static Reference<SymbolGraphMarker>	create(Vec2 pos, int z, Texture* tex, WeakReference<Entity> parent);
	
	void					setup(Texture* tex);

	virtual bool			update();
	virtual void			render();

protected:
	Timer					mTimer;
	Vec2					mMiddle;
};



class SymbolGraphElement : public Window
{

	ENTITY_IMPL(SymbolGraphElement, Window, 350);

public:
	static Reference<SymbolGraphElement>	create(Vec2 pos, Vec2 size, int z, Texture* tex, WeakReference<Entity> parent);
	
	void					setup(Texture* tex);

	virtual bool			update();
	virtual void			render();

protected:
	Texture*			mTexture;
	Vec2				mCurrentPos;
	Timer				mTimer;
	Vec2				mBounceOffs;
	Timer				mStepTimer;
};


class SymbolGraph : public Window
{
	ENTITY_IMPL(SymbolGraph, Window, 350);

public:

	struct GraphPoint
	{
		Vec2		position;

		GraphPoint(Vec2 pos) 
				{ position = pos; }
	};

	static Reference<SymbolGraph>	create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent);
	
	void					setup();

	void					setAxis(Texture* graphTex, Texture* elementTex, float dataMin, float dataMax, Rect2 graphArea, Vec2 elementSize);
	void					setData(std::vector<GraphPoint> data);
	void					setDataFromXML(TiXmlNode* node);


	virtual bool			update();
	virtual void			render();

	void					createElements();
    void                    clearElements();

	void					addMarker(float value, Texture* tex);

	int						calculatePercentile(int value);

protected:
	static bool				sortByX(GraphPoint a, GraphPoint b);
	float					getGraphHeightAtX(float x);

	std::vector<GraphPoint>	mData;
	
	float					mDataMin;
	float					mDataMax;
	Rect2					mGraphArea;
	Vec2					mElementSize;

	Texture*				mGraphTex;
	Texture*				mElementTex;
};




class GameOverWindow : public TransitionWindow, public StatsCompletionHandler
{
	ENTITY_IMPL(GameOverWindow, TransitionWindow, 312);

public:

	enum eScoreDisplay
	{
		SCORE_DISPLAY_ONE_DP = 0,
		SCORE_DISPLAY_INT,
		SCORE_DISPLAY_PERCENT
	};

	enum eState
	{
		STATE_SUBMIT_SCORE = 0,
		STATE_WAIT_SCORE,
		STATE_GET_STATS,
		STATE_WAIT_STATS,
		STATE_READY
	};

    virtual ~GameOverWindow();
    
	static Reference<GameOverWindow> create();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	void					changeState(eState state);

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	void					setScore(float score, eScoreDisplay scoreDisplay, float showableScore = -1);
	void					setSocialPost(std::string post, bool percentile = false) { mSocialPost = post; mPercentileSocial = percentile; }
	void					setGame(Game* game) { mGame = game; }

	virtual void			onGetStatsCompleted(bool success, HttpConnection& http);

protected:
	void					scoreToString(float score, char* string);
	void					processStats();

	HttpConnection*				mHttpFinished;

	WeakReference<Button>		mExitButton;
	WeakReference<Button>		mShareButton;
	WeakReference<Button>		mReplayButton;

	WeakReference<SymbolGraph>	mGraph;

	WeakReference<TextScrollView> mDebriefText;

	eScoreDisplay				mScoreDisplay;
	float						mScore;
	float						mShowableScore;
	std::string					mSocialPost;

	Game*						mGame;

	bool						mBestScore;
	Timer						mBestTimer;
	float						mBestScoreValue;
	int							mScorePercentile;

	eState						mState;

	Timer						mStateTimer;
	
	bool						mShowError;
	std::string					mErrorMessage;

	bool						mGetStatsFinished;

	char						mScoreString[32];
	char						mBestScoreString[32];

	bool						mPercentileSocial;
};

#endif
