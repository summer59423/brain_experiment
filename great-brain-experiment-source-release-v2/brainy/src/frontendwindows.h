#ifndef _FRONTENDWINDOWS_H_
#define _FRONTENDWINDOWS_H_

#include "textwindow.h"
#include "guicontrols.h"
#include "gameoverwindow.h"
#include "dataline.h"

#define STACKED_WINDOW_IMPL static Reference<StackedWindow> createStacked() { return create(); }
#define STACK_CURRENT_WINDOW() addStack(createStacked);
#define STACK_WINDOW(window) StackedWindow::addStack(window::createStacked);


class StackedWindow : public TransitionWindow
{
	ENTITY_IMPL(StackedWindow, TransitionWindow, 319);

public:
	virtual void setup();

	// Function pointer!
	typedef Reference<StackedWindow> (*StackEntry)(void);

	static void addStack(StackEntry window);
	static void clearStack();
	void goBack(bool slideTheOtherWay = false);
	bool isBackStackEmpty();


	virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

protected:
	WeakReference<Button>			mBackButton;
	static std::vector<StackEntry>	mBackStack;
};


class DemographicWindow : public StackedWindow
{
	ENTITY_IMPL(DemographicWindow, StackedWindow, 318);

public:
	STACKED_WINDOW_IMPL;

	static Reference<DemographicWindow>		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	void saveDemographics();

	WeakReference<Button>				mContinueButton;
	WeakReference<SelectBox>			mAgeSelect;
	WeakReference<SelectBox>			mGenderSelect;
	WeakReference<SelectBox>			mEducationSelect;
	WeakReference<SelectBox>			mHappinessSelect;
	WeakReference<SelectBox>			mLocationSelect;
	WeakReference<SelectBox>			mNativeLanguageSelect;

	int									mLocationLevel;
};


class IntroWindow : public StackedWindow
{
	ENTITY_IMPL(IntroWindow , StackedWindow, 318);

public:

	struct IntroScreen
	{
		Texture*		bg;
		std::string		text;

		IntroScreen() : bg(NULL), text("") { }
		IntroScreen(Texture* background, std::string theText) : bg(background), text(theText) { }
	};

	static Reference<IntroWindow >		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

	static void							setupGameIntro();

protected:
	static std::vector<IntroScreen>		mScreen;
	IntroScreen							mCurrentScreen;

	WeakReference<TextScrollView>		mIntroText;
	WeakReference<Button>				mContinueButton;
};






class AboutWindow : public StackedWindow
{
	ENTITY_IMPL(AboutWindow, StackedWindow, 318);

public:

	static Reference<AboutWindow>		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	WeakReference<TextScrollView>		mIntroText;
	WeakReference<Button>				mWBButton;
	WeakReference<Button>				mBrainButton;
	WeakReference<Button>				mWTCNButton;

	Timer								mScrollTimer;
};





class TermsWindow : public StackedWindow
{
	ENTITY_IMPL(TermsWindow, StackedWindow, 318);

public:

	STACKED_WINDOW_IMPL;

	static Reference<TermsWindow>		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	WeakReference<TextScrollView>		mIntroText;
	WeakReference<Button>				mAgreeButton;
};




class UserSetupWindow : public TransitionWindow
{
	ENTITY_IMPL(UserSetupWindow, TransitionWindow, 318);
	static const int MAX_LOCATION_WAIT = 20;

public:
	static Reference<UserSetupWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	bool			mSwitched;

	enum eState
	{
		STATE_LOCATION,
		STATE_CREATE_USER,
		STATE_FINISHED
	};

	Timer			mLocationTimer;
	eState			mState;

	WeakReference<Button> mSkipButton;
};


class LocationConfirmWindow : public TransitionWindow
{
	ENTITY_IMPL(LocationConfirmWindow, TransitionWindow, 318);

public:
	static Reference<LocationConfirmWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	WeakReference<Button>		mYesButton;
	WeakReference<Button>		mNoButton;
};

class DeleteSureWindow : public TransitionWindow, public KillRequestCompletionHandler
{
	ENTITY_IMPL(DeleteSureWindow, TransitionWindow, 318);

public:

	enum eState
	{
		STATE_INPUT = 0,
		STATE_SUBMITTED_KILL,
		STATE_RESULT
	};

	static Reference<DeleteSureWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

	virtual void						onKillRequestCompleted(bool success, HttpConnection& http);

protected:
	void submitKillRequest();

	WeakReference<Button>			mDeleteDataButton;
	WeakReference<Button>			mNoButton;
	WeakReference<Button>			mContinueButton;

	std::string						mMessage;

	eState							mState;
};




class OptionsWindow : public StackedWindow
{
	ENTITY_IMPL(OptionsWindow, StackedWindow, 318);

public:
	STACKED_WINDOW_IMPL;


	~OptionsWindow();

	static Reference<OptionsWindow>		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	WeakReference<SelectBox>		mMusicSelect;
	WeakReference<SelectBox>		mSfxSelect;
	WeakReference<SelectBox>		mSubmitDataSelect;
	WeakReference<SelectBox>		mAgeSelect;
	WeakReference<SelectBox>		mGenderSelect;
	WeakReference<Button>			mDeleteDataButton;
	WeakReference<Button>			mTermsButton;
	char							mUserId[32];
};



class GameMoreInfoWindow : public StackedWindow
{
	ENTITY_IMPL(GameMoreInfoWindow, StackedWindow, 317);

public:

	STACKED_WINDOW_IMPL;

	static Reference<GameMoreInfoWindow> create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	WeakReference<TextScrollView>		mIntroText;

};



class GameStatsWindow : public StackedWindow, public StatsCompletionHandler
{
	ENTITY_IMPL(GameStatsWindow, StackedWindow, 316);

public:

	STACKED_WINDOW_IMPL;
    
    virtual ~GameStatsWindow();

	static Reference<GameStatsWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

	virtual void						onGetStatsCompleted(bool success, HttpConnection& http);

protected:

	void								getStats();
	void								processStats();

	float							mTextSize;

	WeakReference<Button>			mStartButton;

	WeakReference<SelectBox>		mAgeSelect;
	WeakReference<SelectBox>		mGenderSelect;

	WeakReference<SymbolGraph>		mGraph;

	std::string						mErrorMessage;
	bool							mShowError;

	int								mBestScore;
	int								mBestScoreShowable;
	int								mBestPercentile;

	HttpConnection*					mCompletedHttp;
};



class GameLoadWindow : public TransitionWindow
{
	ENTITY_IMPL(GameLoadWindow, TransitionWindow, 315);

public:

	static Reference<GameLoadWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

	static TimeStamp					getGameStartTimeStamp() { return mGameStartTimeStamp; }

protected:
	WeakReference<Button>			mStartButton;
	WeakReference<TextScrollView>	mIntroText;
	Timer							mTimer;
	bool							mLoaded;

	static TimeStamp				mGameStartTimeStamp;
};


class GameIntroductionWindow : public StackedWindow
{
	ENTITY_IMPL(GameIntroductionWindow, StackedWindow, 314);

public:

	STACKED_WINDOW_IMPL;

	static Reference<GameIntroductionWindow> create();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);


protected:
	WeakReference<Button>		mStatsButton;
	WeakReference<Button>		mFindOutMoreButton;
	WeakReference<Button>		mPlayButton;
	WeakReference<TextScrollView> mIntroText;
	bool						mCharacterSarah;
};


class GameSelectWindow : public StackedWindow
{
	ENTITY_IMPL(GameSelectWindow, StackedWindow, 313);

public:
	STACKED_WINDOW_IMPL;

	static Reference<GameSelectWindow> create();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);


protected:
	static const int			NUM_CLOUDS = 3;

	WeakReference<Button>		mRadarButton;
	WeakReference<Button>		mCardButton;
	WeakReference<Button>		mCoconutButton;
	WeakReference<Button>		mFishButton;

	WeakReference<Button>		mFruitTapButton;
	WeakReference<Button>		mWorkingMemoryButton;
	WeakReference<Button>		mAttentionalBlinkButton;
	WeakReference<Button>		mRewardHappinessButton;

	WeakReference<Button>		mNewButton[Game::GAME_COUNT];
	WeakReference<Button>		mScoreButton[Game::GAME_COUNT];

	WeakReference<Button>		mResultsScreenButton;
	WeakReference<Button>		mOptionsButton;
	WeakReference<Button>		mAboutButton;
	WeakReference<Button>		mWhatIsButton;
	WeakReference<Button>		mMessageButton;

	WeakReference<ScrollView>	mScrollView;

	Vec2						mCloudPos[NUM_CLOUDS];
	Timer						mEnvelopeTimer;
	Timer						mNewGlowTimer;
};


class InvalidStartWindow : public TransitionWindow
{
	ENTITY_IMPL(InvalidStartWindow, TransitionWindow, 3152);

public:


	static Reference<InvalidStartWindow>	create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType,
												int eventType, void* eventData);


protected:
	WeakReference<Button> mExitButton;
};

#endif
