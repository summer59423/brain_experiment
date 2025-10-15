
#define USE_MOVISENS

#include "MainMode.h"
#include "base.h"
#include "graphics.h"
#include "HTTPConnection.h"
#include "tinyxml/tinyxml.h"
#include "easyxml.h"
#include "socialshare.h"
#include "entitymanager.h"
#include "textwindow.h"
#include "ft/ftgame.h"
#include "rh/rhgame.h"
#include "wm/wmgame.h"
#include "cc/ccgame.h"
#include "cd/cdgame.h"
#include "frontendwindows.h"
#include "textmanager.h"
#include "savedata.h"
#include "messages.h"
#import "../../engine/src/android/base.h"
#define PAGE(n) (0xFF00 + n)

MainMode::MainMode()
	: Singleton<MainMode>(this), mMovisensXSMode(false)
{
}

MainMode::~MainMode()
{
    EntityManager::getInstance()->removeAll();
    delete EntityManager::getInstance();
}

void MainMode::pushOptionsList(MainMode::OptionList& optList, const char** options, int numOptions, int startValue)
{
	for (int r = 0; r < numOptions; r++)
	{
		optList.push_back(SelectBox::SelectBoxOption(options[r], (void *) (uint64_t) (startValue + r)));
	}
}

void MainMode::init()
{
	setOptions();
    
	new EntityManager();
	// FIXME: The scrollview incorrectly clips values to the screen bounds even inside a scrollview
	// which could be taller than the screen. So I have extended the bounds here temporarily.
	EntityManager::getInstance()->setUpdateExtent(Vec2(0, 0), Vec2(640, 1960));
	EntityManager::getInstance()->setRenderExtent(Vec2(0, 0), Vec2(640, 1960));

	srand(time(NULL));


    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions0"), (void *) 0));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions1"), (void *) 1));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions2"), (void *) 2));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions3"), (void *) 3));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions4"), (void *) 4));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions5"), (void *) 5));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions6"), (void *) 6));
    mLongAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mLongAgeOptions7"), (void *) 7));


    mEducationLevelOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mEducationLevelOptions0"), (void *) 0));
    mEducationLevelOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mEducationLevelOptions1"), (void *) 1));
    mEducationLevelOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mEducationLevelOptions2"), (void *) 2));
    mEducationLevelOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mEducationLevelOptions3"), (void *) 3));

    mAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mAgeOptions1"), (void *) 1));
    mAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mAgeOptions2"), (void *) 2));
    mAgeOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mAgeOptions3"), (void *) 3));

    mGenderOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mGenderOptions0"), (void *) 0));
    mGenderOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mGenderOptions1"), (void *) 1));

    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions0"), (void *) 0));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions1"), (void *) 1));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions2"), (void *) 2));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions3"), (void *) 3));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions4"), (void *) 4));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions5"), (void *) 5));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions6"), (void *) 6));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions7"), (void *) 7));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions8"), (void *) 8));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions9"), (void *) 9));
    mHappinessOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mHappinessOptions10"), (void *) 10));




    std::vector<SelectBox::SelectBoxOption> mainLocationList;
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList1"), (void *) PAGE(1)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList2"), (void *) PAGE(2)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList3"), (void *) PAGE(3)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList4"), (void *) PAGE(4)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList5"), (void *) PAGE(5)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList6"), (void *) PAGE(6)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList7"), (void *) PAGE(7)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList8"), (void *) PAGE(8)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList9"), (void *) PAGE(9)));
    mainLocationList.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mainLocationList10"), (void *) PAGE(10)));


    const char* ukOptionsLabels[8] = {TextManager::getInstance()->getText("OptEngland(North)"), TextManager::getInstance()->getText("OptEngland(Midlands)"), TextManager::getInstance()->getText("OptEngland(SouthnotLondon)"),
                                TextManager::getInstance()->getText("OptEngland(London)"), TextManager::getInstance()->getText("OptScotland"), TextManager::getInstance()->getText("OptWales"), TextManager::getInstance()->getText("OptNorthernIreland"), TextManager::getInstance()->getText("OptOtherUK")};

    std::vector<SelectBox::SelectBoxOption> ukOptions;
    pushOptionsList(ukOptions, ukOptionsLabels, 8, 0);

    const char* northEuropeOptionLabels[10] = {TextManager::getInstance()->getText("OptDenmark"), TextManager::getInstance()->getText("OptEstonia"), TextManager::getInstance()->getText("OptFinland"), TextManager::getInstance()->getText("OptIceland"), TextManager::getInstance()->getText("OptIreland"), TextManager::getInstance()->getText("OptLatvia"), TextManager::getInstance()->getText("OptLithuania"),
                                         TextManager::getInstance()->getText("OptNorway"), TextManager::getInstance()->getText("OptSweden"), TextManager::getInstance()->getText("OptOtherNorthernEurope")};

    std::vector<SelectBox::SelectBoxOption> northEuropeOptions;
    pushOptionsList(northEuropeOptions, northEuropeOptionLabels, 10, 100);

    const char* westernEuropeOptionLabels[10] = {TextManager::getInstance()->getText("OptAustria"), TextManager::getInstance()->getText("OptBelgium"), TextManager::getInstance()->getText("OptFrance"), TextManager::getInstance()->getText("OptGermany"), TextManager::getInstance()->getText("OptItaly"), TextManager::getInstance()->getText("OptNetherlands"), TextManager::getInstance()->getText("OptPortugal"),
                                           TextManager::getInstance()->getText("OptSpain"), TextManager::getInstance()->getText("OptSwitzerland"), TextManager::getInstance()->getText("OptOtherWesternEurope")};

    std::vector<SelectBox::SelectBoxOption> westEuropeOptions;
    pushOptionsList(westEuropeOptions, westernEuropeOptionLabels, 10, 200);

    const char* easternEuropeOptionLabels[10] = {TextManager::getInstance()->getText("OptBulgaria"), TextManager::getInstance()->getText("OptCroatia"), TextManager::getInstance()->getText("OptCzech"), TextManager::getInstance()->getText("OptGreece"), TextManager::getInstance()->getText("OptHungary"), TextManager::getInstance()->getText("OptPoland"), TextManager::getInstance()->getText("OptRussia"),
                                           TextManager::getInstance()->getText("OptSerbia"), TextManager::getInstance()->getText("OptSlovakia"), TextManager::getInstance()->getText("OptOtherEasternEurope")};

    std::vector<SelectBox::SelectBoxOption> easternEuropeOptions;
    pushOptionsList(easternEuropeOptions, easternEuropeOptionLabels, 10, 300);

    const char* northAmericaOptionLabels[10] = {TextManager::getInstance()->getText("OptUSA"), TextManager::getInstance()->getText("OptCanada"), TextManager::getInstance()->getText("OptCostaRica"), TextManager::getInstance()->getText("OptCuba"), TextManager::getInstance()->getText("OptDominicanRepublic"),
                                          TextManager::getInstance()->getText("OptElSalvador"), TextManager::getInstance()->getText("OptHonduras"), TextManager::getInstance()->getText("OptMexico"), TextManager::getInstance()->getText("OptNicaragua"), TextManager::getInstance()->getText("OptOtherNorthAmerica")};

    std::vector<SelectBox::SelectBoxOption> northAmericaOptions;
    pushOptionsList(northAmericaOptions, northAmericaOptionLabels, 10, 400);

    const char* southAmericaOptionLabels[10] = {TextManager::getInstance()->getText("OptArgentina"), TextManager::getInstance()->getText("OptBolivia"), TextManager::getInstance()->getText("OptBrazil"), TextManager::getInstance()->getText("OptChile"), TextManager::getInstance()->getText("OptColombia"),
                                          TextManager::getInstance()->getText("OptEcuador"), TextManager::getInstance()->getText("OptPeru"), TextManager::getInstance()->getText("OptUruguay"), TextManager::getInstance()->getText("OptVenezuela"), TextManager::getInstance()->getText("OptOtherSouthAmerica")};

    std::vector<SelectBox::SelectBoxOption> southAmericaOptions;
    pushOptionsList(southAmericaOptions, southAmericaOptionLabels, 10, 500);

    const char* africaOptionLabels[10] = {TextManager::getInstance()->getText("OptAlgeria"), TextManager::getInstance()->getText("OptEgypt"), TextManager::getInstance()->getText("OptEthiopia"), TextManager::getInstance()->getText("OptKenya"), TextManager::getInstance()->getText("OptMorocco"),
                                    TextManager::getInstance()->getText("OptNigeria"), TextManager::getInstance()->getText("OptSouthAfrica"), TextManager::getInstance()->getText("OptTanzania"), TextManager::getInstance()->getText("OptUganda"), TextManager::getInstance()->getText("OptOtherAfrica")};

    std::vector<SelectBox::SelectBoxOption> africaOptions;
    pushOptionsList(africaOptions, africaOptionLabels, 10, 600);

    const char* westAsiaOptionLabels[10] = {TextManager::getInstance()->getText("OptIraq"), TextManager::getInstance()->getText("OptIsrael"), TextManager::getInstance()->getText("OptJordan"), TextManager::getInstance()->getText("OptKuwait"), TextManager::getInstance()->getText("OptLebanon"),
                                      TextManager::getInstance()->getText("OptQatar"), TextManager::getInstance()->getText("OptSaudiaArabia"), TextManager::getInstance()->getText("OptTurkey"), TextManager::getInstance()->getText("OptUAE"), TextManager::getInstance()->getText("OptOtherWestAsia")};

	std::vector<SelectBox::SelectBoxOption> westAsiaOptions;
	pushOptionsList(westAsiaOptions, westAsiaOptionLabels, 10, 700);

	const char* asiaOptionLabels[10] = {TextManager::getInstance()->getText("OptBangladesh"), TextManager::getInstance()->getText("OptChina"), TextManager::getInstance()->getText("OptIndia"), TextManager::getInstance()->getText("OptMalaysia"), TextManager::getInstance()->getText("OptPakistan"),
								  TextManager::getInstance()->getText("OptSingapore"), TextManager::getInstance()->getText("OptSouthKorea"), TextManager::getInstance()->getText("OptThailand"), TextManager::getInstance()->getText("OptVietnam"), TextManager::getInstance()->getText("OptOtherAsia")};

	std::vector<SelectBox::SelectBoxOption> asiaOptions;
	pushOptionsList(asiaOptions, asiaOptionLabels, 10, 800);

	const char* pacificOptionLabels[10] = {TextManager::getInstance()->getText("OptAustralia"), TextManager::getInstance()->getText("OptBrunei"), TextManager::getInstance()->getText("OptFiji"), TextManager::getInstance()->getText("OptIndonesia"), TextManager::getInstance()->getText("OptJapan"),
									 TextManager::getInstance()->getText("OptNewZealand"), TextManager::getInstance()->getText("OptPapuaNewGuinea"), TextManager::getInstance()->getText("OptPhilippines"), TextManager::getInstance()->getText("OptTaiwan"), TextManager::getInstance()->getText("OptOtherPacific")};

	std::vector<SelectBox::SelectBoxOption> pacificOptions;
	pushOptionsList(pacificOptions, pacificOptionLabels, 10, 900);

/*
    char* ukOptionsLabels[8] = {"England\n(North)", "England\n(Midlands)", "England\n(South not London)",
		"England\n(London)", "Scotland", "Wales", "Northern Ireland", "Other UK"};

	std::vector<SelectBox::SelectBoxOption> ukOptions;
	pushOptionsList(ukOptions, ukOptionsLabels, 8, 0);

	char* northEuropeOptionLabels[10] = {"Denmark", "Estonia", "Finland", "Iceland", "Ireland", "Latvia", "Lithuania",
		"Norway", "Sweden", "Other\nNorthern Europe"};

	std::vector<SelectBox::SelectBoxOption> northEuropeOptions;
	pushOptionsList(northEuropeOptions, northEuropeOptionLabels, 10, 100);

	char* westernEuropeOptionLabels[10] = {"Austria", "Belgium", "France", "Germany", "Italy", "Netherlands", "Portugal",
		"Spain", "Switzerland", "Other\nWestern Europe"};

	std::vector<SelectBox::SelectBoxOption> westEuropeOptions;
	pushOptionsList(westEuropeOptions, westernEuropeOptionLabels, 10, 200);

	char* easternEuropeOptionLabels[10] = {"Bulgaria", "Croatia", "Czech", "Greece", "Hungary", "Poland", "Russia", 
		"Serbia", "Slovakia", "Other\nEastern Europe"};

	std::vector<SelectBox::SelectBoxOption> easternEuropeOptions;
	pushOptionsList(easternEuropeOptions, easternEuropeOptionLabels, 10, 300);

	char* northAmericaOptionLabels[10] = {"USA", "Canada", "Costa Rica", "Cuba", "Dominican Republic", 
		"El Salvador", "Honduras", "Mexico", "Nicaragua", "Other\nNorth America"};

	std::vector<SelectBox::SelectBoxOption> northAmericaOptions;
	pushOptionsList(northAmericaOptions, northAmericaOptionLabels, 10, 400);
 	
	char* southAmericaOptionLabels[10] = {"Argentina", "Bolivia", "Brazil", "Chile", "Colombia",
		"Ecuador", "Peru", "Uruguay", "Venezuela", "Other\nSouth America"};

	std::vector<SelectBox::SelectBoxOption> southAmericaOptions;
	pushOptionsList(southAmericaOptions, southAmericaOptionLabels, 10, 500);

	char* africaOptionLabels[10] = {"Algeria", "Egypt", "Ethiopia", "Kenya", "Morocco",     
		"Nigeria", "South Africa", "Tanzania", "Uganda", "Other\nAfrica"};

	std::vector<SelectBox::SelectBoxOption> africaOptions;
	pushOptionsList(africaOptions, africaOptionLabels, 10, 600);

	char* westAsiaOptionLabels[10] = {"Iraq", "Israel", "Jordan", "Kuwait", "Lebanon",
		"Qatar", "Saudia Arabia", "Turkey", "UAE", "Other\nWest Asia"};

	std::vector<SelectBox::SelectBoxOption> westAsiaOptions;
	pushOptionsList(westAsiaOptions, westAsiaOptionLabels, 10, 700);

	char* asiaOptionLabels[10] = {"Bangladesh", "China", "India", "Malaysia", "Pakistan",
		"Singapore", "South Korea", "Thailand", "Vietnam", "Other\nAsia"};

	std::vector<SelectBox::SelectBoxOption> asiaOptions;
	pushOptionsList(asiaOptions, asiaOptionLabels, 10, 800);

	char* pacificOptionLabels[10] = {"Australia", "Brunei", "Fiji", "Indonesia", "Japan",
		"New Zealand", "Papua New Guinea", "Philippines", "Taiwan", "Other\nPacific"};
*/

	mLocationOptions.push_back(mainLocationList);
	mLocationOptions.push_back(ukOptions);					// Page 1
	mLocationOptions.push_back(northEuropeOptions);			// Page 2
	mLocationOptions.push_back(westEuropeOptions);			// Page 3
	mLocationOptions.push_back(easternEuropeOptions);		// Page 4
	mLocationOptions.push_back(northAmericaOptions);		// Page 5
	mLocationOptions.push_back(southAmericaOptions);		// Page 6
	mLocationOptions.push_back(africaOptions);				// Page 7
	mLocationOptions.push_back(westAsiaOptions);			// Page 8
	mLocationOptions.push_back(asiaOptions);				// Page 9
	mLocationOptions.push_back(pacificOptions);				// Page 10

    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions0"), (void *) 0));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions1"), (void *) 1));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions2"), (void *) 2));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions3"), (void *) 3));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions4"), (void *) 4));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions5"), (void *) 5));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions6"), (void *) 6));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions7"), (void *) 7));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions8"), (void *) 8));
    mNativeLanguageOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("mNativeLanguageOptions9"), (void *) 9));



#ifdef __ANDROID__
	sendPushRegister();
#endif

#ifdef USE_MOVISENS
    std::string question;
    std::string config;
    bool required;

    Base::getMovisesXSData(question, config, required);

    debugPrintf("Movisens Question: %s", question.c_str());

    mGame = NULL;

    if (question != "")
    {
        mMovisensXSMode = true;

        std::string gameName = Base::getMovisensXSConfigParameter("game");
        debugPrintf("Game name parameter: '%s'", gameName.c_str());

        Game::eGameId gameIdList[] = {Game::GAME_COCONUT, Game::GAME_WORKING_MEMORY,
                                      Game::GAME_RISK_HAPPINESS, Game::GAME_FRUIT_TAP, Game::GAME_CARD};

        for (int r = 0; r < 5; r++)
        {
            if (gameName == Game::getGameShortName(gameIdList[r]))
            {
                setCurrentGame(gameIdList[r]);
                changeWindow(GameLoadWindow::create());
                return;
            }
        }

        changeWindow(InvalidStartWindow::create());
        return;
    }
    else
    {

// In the source release of this application, I am enabling game choice since the user
// may want to use it without MovisensXS integration.
#define ALLOW_GAME_CHOICE

#ifdef ALLOW_GAME_CHOICE
		// Go straight to game select window
		changeWindow(GameSelectWindow::create());
		return;
#else
        changeWindow(InvalidStartWindow::create());
        return;
#endif
}
#endif

    if (SaveData::getInstance()->getValueInt("config", "completedintro", 0) == 2)
	{   
		if (SaveData::getInstance()->getValueInt("server", "resubmitregister", 0) == 1)
		{
			// User registration failed on a previous run, so retry here
			changeWindow(UserSetupWindow::create());
		}
		else if (Base::getReceivedNotificationData() == "message")
		{
			// If the app was started from a push notification window, go straight to the message window
			// to show the received message.
			STACK_WINDOW(GameSelectWindow);
			changeWindow(MessageWindow::create());
			
			// Get rid of the notification so it's not acted on again
			Base::clearReceivedNotificationData();
		}
		else
		{
#ifdef __IPHONE__
			// We've completed the intro in a previous run, but this is a normal startup, not from
			// a notification alert.
			
			// In the case that we've completed the intro but push registration failed, this causes the
			// request to be resubmitted.  If we already have a push token, this does nothing.
			sendPushRegister();
#endif

#ifdef LAB_TEST_VERSION
			setCurrentGame(Game::GAME_RISK_HAPPINESS);
			changeWindow(GameLoadWindow::create());
#else

            {
				// Go straight to game select window
				changeWindow(GameSelectWindow::create());
			}
#endif
		}
	}
	else 
	{
		IntroWindow::setupGameIntro();
		STACK_WINDOW(TermsWindow);
		changeWindow(IntroWindow::create());
		mGame = NULL;
	}

#ifndef LAB_TEST_VERSION
	mGame = NULL;
#endif
}

void MainMode::sendPushRegister()
{
	// If we don't have a push notification key, get one from Apple/Google now
#ifdef __IPHONE__
    if (SaveData::getInstance()->getValue("push", "token", "") == "")
    {
        Base::registerForNotifications(onRegisterForNotifications);
    }
#else
	// Android push tokens expire in 7 days, so always request
	Base::registerForNotifications(onRegisterForNotifications);
#endif
}

void MainMode::onRegisterForNotifications(const void* tokenData, int tokenSize)
{
    if (tokenData == NULL)
    {
        // We failed to get a notification key, perhaps we were offline or
        // some other configuration error occurred.  Ignore this.  The app
        // will try again on next launch.
    }
    else
    {
#ifdef __ANDROID__
		SaveData::getInstance()->setValue("push", "token", std::string((const char *) tokenData));
#else
        SaveData::getInstance()->setValue("push", "token", (const unsigned char *) tokenData, tokenSize);
#endif
        
        SaveData::getInstance()->commit();
        
        debugPrintf("Token set to : %s\n", SaveData::getInstance()->getValue("push", "token", "").c_str());
    }
}

void MainMode::update()
{
	EntityManager::getInstance()->update();
	
	Button::staticUpdate();

#ifdef WIN32
	if (Base::getKeyPressed(SDLK_F1))
	{
		Base::setPhysicalScreenSize(320, 480);
	}

	if (Base::getKeyPressed(SDLK_F2))
	{
		Base::setPhysicalScreenSize(960, 640);
	}
#endif
	

	if (mGame != NULL)
	{
		mGame->update();
	}
    
    updateNotifications();
}

void MainMode::updateNotifications()
{
    if (Base::getReceivedNotificationData() != "")
    {
        // Notification has been received!
        debugPrintf("Notification received!  Data: %s\n", Base::getReceivedNotificationData().c_str());

		if (Base::getReceivedNotificationData() == "message")
		{
			// Set the new message notification on the messaging system
			MessageManager::getInstance()->setNewMessageReceived();
		}

		// Remove the notification data so it's not processed again on the next frame
        Base::clearReceivedNotificationData();
    }
}

void MainMode::startGame()
{
	mGame->init();
}

void MainMode::exitGame()
{
	if (mGame)
	{
		delete mGame;
		mGame = NULL;
		Base::startMusic(4);
	}
}

void MainMode::setOptions()
{
	bool music = SaveData::getInstance()->getValueInt("config", "music", 1);
	bool sfx = SaveData::getInstance()->getValueInt("config", "sfx", 1);

	Base::setMusicEnable(music);
	Base::setSoundEnable(sfx);

	if (music)
	{
		Base::startMusic(4);
	}
	else 
	{
		Base::stopMusic();
	}
}

void MainMode::createGame(Game::eGameId game)
{
	switch (game)
	{
		case Game::GAME_WORKING_MEMORY:
		{
			mGame = new WMGame();
			break;
		}

		case Game::GAME_FRUIT_TAP:
		{
			mGame = new FTGame();
			break;
		}

		case Game::GAME_RISK_HAPPINESS:
		{
			mGame = new RHGame();
			break;
		}

		case Game::GAME_COCONUT:
		{
			mGame = new CCGame();
			break;
		}

		case Game::GAME_CARD:
		{
			mGame = new CDGame();
			break;
		}
	}
}

void MainMode::interruptionEnd()
{
	if (mCurrentWindow->isCompatibleWith(GameWindow::getClassType()))
	{
		Reference<GameWindow> gw(mCurrentWindow);
		gw->pause();
	}
}

void MainMode::loadGame()
{
	if (mGame)
	{
		mGame->load();
	}
}

void MainMode::changeWindow(WeakReference<Window> window, bool back)
{
	if (mCurrentWindow.isValid())
	{
		((Reference<TransitionWindow>) (mCurrentWindow))->transitionOut();
		((Reference<TransitionWindow>) (mCurrentWindow))->setBack(back);
//		EntityManager::getInstance()->removeAllWithParent(mCurrentWindow);
//		EntityManager::getInstance()->remove(mCurrentWindow);
	}

	mCurrentWindow = window.lock();
	((Reference<TransitionWindow>) (mCurrentWindow))->setBack(back);
}

std::string MainMode::getGameText(std::string textName)
{
	char name[32];

	std::string shortName = Game::getGameShortName(mGameId);

	sprintf(name, "%s%s", shortName.c_str(), textName.c_str());

	return TextManager::getInstance()->getText(name);
}


void MainMode::render()
{
	glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
	glClear(GL_COLOR_BUFFER_BIT);
	glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);

	EntityManager::getInstance()->render();   

	if (mGame != NULL)
	{
		mGame->render();	
	}

	Texture::getRes(RSC("black"))->draw(-50.0f, 0.0f, 50.0f, 960.0f, 0.0f, 0.0f, 1.0f, 1.0f, 255, 1.0f, 0, 0, 0);
	Texture::getRes(RSC("black"))->draw(640.0f, 0.0f, 50.0f, 960.0f, 0.0f, 0.0f, 1.0f, 1.0f, 255, 1.0f, 0, 0, 0);

}

