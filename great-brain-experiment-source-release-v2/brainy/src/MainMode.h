#ifndef _MAINMODE_H_
#define _MAINMODE_H_

#include "base.h"
#include "appmode.h"
#include "singleton.h"
#include "HTTPConnection.h"
#include "reference.h"
#include "button.h"
#include <vector>
#include "guicontrols.h"
#include "gamebase.h"



class MainMode : public AppMode, public Singleton<MainMode>
{

public:

	typedef std::vector<SelectBox::SelectBoxOption> OptionList;

	MainMode();
	virtual ~MainMode();

	virtual void 	init();
	virtual void 	update();
	virtual void 	render();

	void changeWindow(WeakReference<Window> window, bool back = false);

	void setCurrentGame(Game::eGameId gameId) { mGameId = gameId; }
	Game::eGameId getCurrentGame() { return mGameId; }

	std::string getGameText(std::string textName);

	void startGame();
	void createGame(Game::eGameId game);
	void loadGame();

	bool isMovisensXSMode() { return mMovisensXSMode; }

	void exitGame();

	std::string getSocialImage() { return "data/global/icon_rounded_corners.png"; }
	std::string getSocialImageURL() { return " http://www.thegreatbrainexperiment.com/images/icon_rounded_corners.png"; }
	std::string getSocialURL() { return "http://www.thegreatbrainexperiment.com/"; }

	OptionList getGenderOptions() { return mGenderOptions; }
	OptionList getAgeOptions()	{ return mAgeOptions; }
	OptionList getLongAgeOptions()	{ return mLongAgeOptions; }
	OptionList getEducationLevelOptions()	{ return mEducationLevelOptions; }
	OptionList getHappinessOptions() { return mHappinessOptions; }
	std::vector< OptionList > getLocationOptions() { return mLocationOptions; }
	OptionList getNativeLanguageOptions() { return mNativeLanguageOptions; }

	void setOptions();

	static int getVirtualOffsetY() { return 88; }
    
    void updateNotifications();

	void sendPushRegister();
	static void onRegisterForNotifications(const void* tokenData, int tokenSize);

	virtual void interruptionEnd();

protected:
	void pushOptionsList(MainMode::OptionList& optList, const char** options, int numOptions, int startValue);


	Game::eGameId				mGameId;
	Game*						mGame;
	Reference<Window>			mCurrentWindow;

	bool						mMovisensXSMode;

	OptionList								mGenderOptions;
	OptionList								mAgeOptions;
	OptionList								mLongAgeOptions;
	OptionList								mEducationLevelOptions;
	OptionList								mHappinessOptions;
	std::vector<OptionList>					mLocationOptions;
	OptionList								mNativeLanguageOptions;
};


#endif

