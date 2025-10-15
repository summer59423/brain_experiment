#include "base.h"
#include "frontendwindows.h"
#include "mainmode.h"
#include "gameoverwindow.h"
#include "textManager.h"
#include "easyxml.h"
#include "savedata.h"
#include "messages.h"
#import "../../engine/src/system/TextManager.h"

#ifndef __ANDROID__
#define USE_LOCATION
#endif

TimeStamp GameLoadWindow::mGameStartTimeStamp;

std::vector<StackedWindow::StackEntry> StackedWindow::mBackStack;

void StackedWindow::setup()
{
	if (mBackStack.size() > 0)
	{
		mBackButton = Button::create(Vec2(10, 10), Vec2(80, 80), 3, Texture::getRes(RSC("back")), mThis);
#ifdef __ANDROID__		
		mBackButton.lock()->setKeyTrigger(Base::KEY_BACK_BUTTON);
#endif
	}

	TransitionWindow::setup();
}

void StackedWindow::addStack(StackEntry window)
{
	mBackStack.push_back(window);
}

void StackedWindow::clearStack()
{
	mBackStack.clear();
}

bool StackedWindow::isBackStackEmpty()
{
	return mBackStack.size() == 0;
}

void StackedWindow::goBack(bool slideTheOtherWay)
{
	StackEntry se = mBackStack.back();
	mBackStack.pop_back();
	MainMode::getInstance()->changeWindow(se(), !slideTheOtherWay);
}

void StackedWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mBackButton && eventType == Button::EVENT_CLICK)
	{
		goBack();
	}
}



std::vector<IntroWindow::IntroScreen>		IntroWindow::mScreen;

void IntroWindow::setupGameIntro()
{
	mScreen.push_back(IntroScreen(Texture::getRes(RSC("dennisp")), TextManager::getInstance()->getText("intro1")));
	mScreen.push_back(IntroScreen(Texture::getRes(RSC("sarahp")), TextManager::getInstance()->getText("intro2")));
	mScreen.push_back(IntroScreen(Texture::getRes(RSC("dennisp")), TextManager::getInstance()->getText("intro3")));
	mScreen.push_back(IntroScreen(Texture::getRes(RSC("sarahp")), TextManager::getInstance()->getText("intro4")));
}

Reference<IntroWindow> IntroWindow::create()
{
    Reference<IntroWindow> b(new IntroWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void IntroWindow::setup()
{
	mCurrentScreen = mScreen.front();
	mScreen.erase(mScreen.begin(), mScreen.begin() + 1);

	mContinueButton = Button::create(Vec2(320 - 192/2, 500), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
	mContinueButton.lock()->setTextSize(0.6f);
	mContinueButton.lock()->setTextColour(32, 64, 32);
	mContinueButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));

	TransitionWindow::setup();
}

bool IntroWindow::update()
{
	return TransitionWindow::update();
}

void IntroWindow::render()
{
	Vec2 wp = getWorldPos();

	mCurrentScreen.bg->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("fewelcome"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 100, wp.y + 300, 640 - 200, mCurrentScreen.text.c_str(), 255, 0.6f, Font::ALIGN_LEFT | Font::ALIGN_MIDDLE, 32, 64, 32);
}

void IntroWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mContinueButton && eventType == Button::EVENT_CLICK)
	{
		if (mScreen.size() > 0)
		{
			MainMode::getInstance()->changeWindow(IntroWindow::create());
		}
		else
		{
			goBack(true);
		}
	}
}


Reference<AboutWindow> AboutWindow::create()
{
    Reference<AboutWindow> b(new AboutWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void AboutWindow::setup()
{
	mIntroText = TextScrollView::create(Vec2(10, 120), Vec2(640 - 20, 590), TextManager::getInstance()->getText("credits"), 5, 0.6f, mThis);
	mIntroText.lock()->setInteractive(false);

	mWBButton = Button::create(Vec2(640-192, 880), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
	mWBButton.lock()->setTextSize(0.6f);
	mWBButton.lock()->setTextColour(32, 64, 32);
	mWBButton.lock()->setText("Open Site");

	mBrainButton = Button::create(Vec2(640-192, 720), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
	mBrainButton.lock()->setTextSize(0.6f);
	mBrainButton.lock()->setTextColour(32, 64, 32);
	mBrainButton.lock()->setText("Open Site");

	mWTCNButton = Button::create(Vec2(640-192, 800), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
	mWTCNButton.lock()->setTextSize(0.6f);
	mWTCNButton.lock()->setTextColour(32, 64, 32);
	mWTCNButton.lock()->setText("Open Site");

	StackedWindow::setup();

	mScrollTimer.restart();
}

bool AboutWindow::update()
{
	mIntroText.lock()->setScroll(Vec2(0, mScrollTimer.getElapsed() * 40.0f));

	if (mScrollTimer.getElapsed() > 40.0f)
	{
		mScrollTimer.restart();
	}

	return TransitionWindow::update();
}

void AboutWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, "About The Great Brain Experiment", 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 720 + 20, 640, "Brain Awareness Week", 255, 0.45f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 800 + 20, 640, "Wellcome Trust\nCentre for Neuroimaging", 255, 0.45f, Font::ALIGN_LEFT | Font::ALIGN_MIDDLE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 880 + 20, 640, "White Bat Games", 255, 0.45f, Font::ALIGN_LEFT, 32, 64, 32);
}

void AboutWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mBrainButton && eventType == Button::EVENT_CLICK)
	{
		Base::openURL("http://www.dana.org/brainweek/");
	}

	if (object == mWBButton && eventType == Button::EVENT_CLICK)
	{
		Base::openURL("http://www.whitebat.co.uk");
	}

	if (object == mWTCNButton && eventType == Button::EVENT_CLICK)
	{
		Base::openURL("http://www.fil.ion.ucl.ac.uk");
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}


Reference<TermsWindow> TermsWindow::create()
{
    Reference<TermsWindow> b(new TermsWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void TermsWindow::setup()
{
	mIntroText = TextScrollView::create(Vec2(10, 120), Vec2(640 - 20, 700), TextManager::getInstance()->getText("tandc"), 5, 0.6f, mThis);

	if (isBackStackEmpty())
	{
		mAgreeButton = Button::create(Vec2(320 - 192/2, 880), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
		mAgreeButton.lock()->setTextSize(0.5f);
		mAgreeButton.lock()->setTextColour(32, 64, 32);
		mAgreeButton.lock()->setText(TextManager::getInstance()->getText("feagree"));
	}

    StackedWindow::setup();
}

bool TermsWindow::update()
{
	return StackedWindow::update();
}

void TermsWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("feterms"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

}

void TermsWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mAgreeButton && eventType == Button::EVENT_CLICK)
	{
		MainMode::getInstance()->changeWindow(DemographicWindow::create());

		// Send the push registration here, now they've agreed.  If this fails, it's tried again
		// in MainMode on subsequent runs.
#ifdef __IPHONE__
		MainMode::getInstance()->sendPushRegister();
#endif
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}






Reference<DemographicWindow> DemographicWindow::create()
{
    Reference<DemographicWindow> b(new DemographicWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void DemographicWindow::setup()
{
	mContinueButton = Button::create(Vec2(320 - 192/2, 870), Vec2(192, 64), 2, Texture::getRes(RSC("button192")), mThis);
	mContinueButton.lock()->setTextSize(0.6f);
	mContinueButton.lock()->setTextColour(32, 64, 32);
	mContinueButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mContinueButton.lock()->setVisible(false);
	mContinueButton.lock()->setInteractive(false);

	std::vector<SelectBox::SelectBoxOption> ageOpts = MainMode::getInstance()->getLongAgeOptions();
	std::vector<SelectBox::SelectBoxOption> genderOpts = MainMode::getInstance()->getGenderOptions();
	std::vector<SelectBox::SelectBoxOption> educationOpts = MainMode::getInstance()->getEducationLevelOptions();
	std::vector<SelectBox::SelectBoxOption> happinessOpts = MainMode::getInstance()->getHappinessOptions();
	std::vector<SelectBox::SelectBoxOption> locationOpts = MainMode::getInstance()->getLocationOptions()[0];
	std::vector<SelectBox::SelectBoxOption> nativeLanguageOpts = MainMode::getInstance()->getNativeLanguageOptions();

	mAgeSelect = SelectBox::create(Vec2(640 - 320, 120 + 150), Vec2(320, 85), ageOpts, 3, mThis);
	mGenderSelect = SelectBox::create(Vec2(640 - 320, 120 + 250), Vec2(320, 85), genderOpts, 3, mThis);
	mHappinessSelect = SelectBox::create(Vec2(640 - 320, 120 + 350), Vec2(320, 85), happinessOpts, 3, mThis);
	mHappinessSelect.lock()->setOptionsPerColumn(6);

	mEducationSelect = SelectBox::create(Vec2(640 - 320, 120 + 450), Vec2(320, 85), educationOpts, 3, mThis);
	mEducationSelect.lock()->setOptionTextSize(0.45f);

	mLocationSelect = SelectBox::create(Vec2(640 - 320, 120 + 550), Vec2(320, 85), locationOpts, 3, mThis);
	mLocationSelect.lock()->setOptionTextSize(0.45f);
	mLocationLevel = 0;

	mNativeLanguageSelect = SelectBox::create(Vec2(640 - 320, 120 + 650), Vec2(320, 85), nativeLanguageOpts, 3, mThis);

	StackedWindow::setup();
}

bool DemographicWindow::update()
{
	return StackedWindow::update();
}

void DemographicWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("fesurvey"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 165, 640, TextManager::getInstance()->getText("feage"), 255, 0.5f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 265, 640, TextManager::getInstance()->getText("fegender"), 255, 0.5f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 395, 280, TextManager::getInstance()->getText("fesatisfaction"), 255, 0.50f, Font::ALIGN_LEFT | Font::ALIGN_MIDDLE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 465, 280, TextManager::getInstance()->getText("feeducation"), 255, 0.50f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 565, 280, TextManager::getInstance()->getText("felocation"), 255, 0.50f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 130 + 665, 280, TextManager::getInstance()->getText("felanguage"), 255, 0.50f, Font::ALIGN_LEFT, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 30, wp.y + 100, 640 - 60, TextManager::getInstance()->getText("surveyinfo"), 255, 0.5f, Font::ALIGN_LEFT, 32, 64, 32);
}

void DemographicWindow::saveDemographics()
{
	SaveData::getInstance()->setValueInt("demographic", "age", (int) mAgeSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->setValueInt("demographic", "gender", (int) mGenderSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->setValueInt("demographic", "happiness", (int) mHappinessSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->setValueInt("demographic", "education", (int) mEducationSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->setValueInt("demographic", "location", (int) mLocationSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->setValueInt("demographic", "nativelanguage", (int) mNativeLanguageSelect.lock()->getSelectedOption()->getTagAsInt());
	SaveData::getInstance()->commit();
}

void DemographicWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mLocationSelect && eventType == SelectBox::EVENT_OPEN)
	{
		// When you first open the location select, we need to reset the options to the
		// continents.
		if (mLocationLevel == 1)
		{
			Reference<SelectBox> sel = (Reference<SelectBox>) object.lock();
			sel->setOptions(&MainMode::getInstance()->getLocationOptions()[0]);
			mLocationLevel = 0;
		}
	}	
		
	if (object == mLocationSelect && eventType == SelectBox::EVENT_CHANGE_SELECTION)
	{
		if (mLocationLevel == 0)
		{
			Reference<SelectBox> sel = (Reference<SelectBox>) object.lock();

			int optNum = (int) sel->getSelectedOption()->getTagAsInt();

			// If the second byte of the tag is equal to 0xFF, then this is a page selector
			if ((optNum & 0xFF00) == 0xFF00)
			{
				int pageNum = optNum & 0x00FF;

				sel->setOptions(&MainMode::getInstance()->getLocationOptions()[pageNum]);
				sel->open();
			}

			mLocationLevel = 1;
		}
	}

	if (object == mContinueButton && eventType == Button::EVENT_CLICK)
	{
		saveDemographics();
#ifdef USE_LOCATION
		MainMode::getInstance()->changeWindow(LocationConfirmWindow::create());	
#else
		MainMode::getInstance()->changeWindow(UserSetupWindow::create());	
#endif
	}

	if (object.lock()->getType() == SelectBox::getClassType())
	{
		if ((mAgeSelect.lock()->getSelectedOption() != NULL) && (mGenderSelect.lock()->getSelectedOption() != NULL)
			&& (mEducationSelect.lock()->getSelectedOption() != NULL) && (mHappinessSelect.lock()->getSelectedOption() != NULL)
			&& (mLocationSelect.lock()->getSelectedOption() != NULL) && (mLocationLevel == 1) 
			&& (mNativeLanguageSelect.lock()->getSelectedOption() != NULL))
		{
			mContinueButton.lock()->setVisible(true);
			mContinueButton.lock()->setInteractive(true);
		}
	}
}



Reference<UserSetupWindow> UserSetupWindow::create()
{
    Reference<UserSetupWindow> b(new UserSetupWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void UserSetupWindow::setup()
{
	if (SaveData::getInstance()->getValueInt("location", "enable", 0) == 1)
	{
		Base::startLocationCollection();
		mLocationTimer->restart();
		mState = STATE_LOCATION;
	}
	else
	{
		ServerComms::getInstance()->registerUser(NULL);
		mState = STATE_CREATE_USER;
	}


	// Getting to this screen means that the survey has been completed!
	
	// The original app had a slightly different set of demographics.  On the first run of
	// the new version, they will need to complete the demographics again.  This value '2'
	// says that they've completed version 2 of the survey.
	SaveData::getInstance()->setValueInt("config", "completedintro", 2);
	SaveData::getInstance()->commit();


	mSkipButton = Button::create(Vec2(320 - 192/2, 870), Vec2(192, 64), 2, Texture::getRes(RSC("button192")), mThis);
	mSkipButton.lock()->setTextSize(0.6f);
	mSkipButton.lock()->setTextColour(32, 64, 32);
	mSkipButton.lock()->setText(TextManager::getInstance()->getText("feskip"));
	mSkipButton.lock()->setVisible(false);
	mSkipButton.lock()->setInteractive(false);

	TransitionWindow::setup();
}

bool UserSetupWindow::update()
{
	switch (mState)
	{
		case STATE_LOCATION:
		{
			// Wait 20 seconds for the location to be found
			if (!Base::isLocationAvailable())
			{
				ServerComms::getInstance()->registerUser(NULL);
				mState = STATE_CREATE_USER;
			}
			else if ((mLocationTimer.getElapsed() > MAX_LOCATION_WAIT))
			{
				// Add skip button so GPS can be skipped after a fixed period
				mSkipButton.lock()->setVisible(true);
				mSkipButton.lock()->setInteractive(true);
			}
			else if (Base::isLocationCaptured())
			{
				// Save location for transmission later
				Vec2 location = Base::getDeviceLocation();

				SaveData::getInstance()->setValueFloat("location", "lat", location.x);
				SaveData::getInstance()->setValueFloat("location", "long", location.y);
				SaveData::getInstance()->commit();

				// Got location, now perform server registration
				ServerComms::getInstance()->registerUser(NULL);
				mState = STATE_CREATE_USER;

				// Remove the skip button so it can't be pressed
				mSkipButton.lock()->setVisible(false);
				mSkipButton.lock()->setInteractive(false);
			}
			break;
		}

		case STATE_CREATE_USER:
		{
			if (!ServerComms::getInstance()->isRunning())
			{
				mState = STATE_FINISHED;
			}		

			break;
		}

		case STATE_FINISHED:
		{
			// Once we're still not in the ease-in transition, we can ease-out!
			if (getTransitionState() == TransitionWindow::STATE_NONE)
			{
				MainMode::getInstance()->changeWindow(GameSelectWindow::create());
			}

			break;
		}

	}


	return TransitionWindow::update();
}

void UserSetupWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("fewait"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	if (mState == STATE_LOCATION)
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 330, 640, TextManager::getInstance()->getText("fegps"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	}
	else
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 330, 640, TextManager::getInstance()->getText("fesettingup"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	}
}


void UserSetupWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	TransitionWindow::onEvent(object, classType, eventType, eventData);

	if (object == mSkipButton && eventType == Button::EVENT_CLICK && mState == STATE_LOCATION)
	{
		// Save zero values because the capture was skipped
		SaveData::getInstance()->setValueFloat("location", "lat", -1);
		SaveData::getInstance()->setValueFloat("location", "long", -1);
		SaveData::getInstance()->commit();

		// Got location, now perform server registration
		ServerComms::getInstance()->registerUser(NULL);
		mState = STATE_CREATE_USER;

		// Remove the skip button so users can't press it again
		mSkipButton.lock()->setVisible(false);
		mSkipButton.lock()->setInteractive(false);
	}
}







Reference<LocationConfirmWindow> LocationConfirmWindow::create()
{
    Reference<LocationConfirmWindow> b(new LocationConfirmWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void LocationConfirmWindow::setup()
{
	mYesButton = Button::create(Vec2(320, 600), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mYesButton.lock()->setText(TextManager::getInstance()->getText("feyes"));
	mYesButton.lock()->setTextSize(0.6f);
	mYesButton.lock()->setTextColour(32, 64, 32);

	mNoButton = Button::create(Vec2(320 - 192, 600), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mNoButton.lock()->setText(TextManager::getInstance()->getText("feno"));
	mNoButton.lock()->setTextSize(0.6f);
	mNoButton.lock()->setTextColour(32, 64, 32);

	TransitionWindow::setup();
}

bool LocationConfirmWindow::update()
{

	return TransitionWindow::update();
}

void LocationConfirmWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("feyourlocation"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 120, 600, TextManager::getInstance()->getText("locconfirm"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
}

void LocationConfirmWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (eventType == Button::EVENT_CLICK && (object == mYesButton || object == mNoButton))
	{
		if (object == mYesButton)
		{
			SaveData::getInstance()->setValueInt("location", "enable", (int) 1);
		}
		else if (object == mNoButton)
		{
			SaveData::getInstance()->setValueInt("location", "enable", (int) 0);
		}

		// Once we've said yes or no, we can be considered to have completed the intro.  If the
		// next screen fails on location or server comms, the sequence won't be repeated.  In this
		// case, the user will be created when the player plays their first game.

		MainMode::getInstance()->changeWindow(UserSetupWindow::create());	
	}

	TransitionWindow::onEvent(object, classType, eventType, eventData);
}






Reference<DeleteSureWindow> DeleteSureWindow::create()
{
    Reference<DeleteSureWindow> b(new DeleteSureWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void DeleteSureWindow::setup()
{
	mDeleteDataButton = Button::create(Vec2(320, 600), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mDeleteDataButton.lock()->setText(TextManager::getInstance()->getText("feyes"));
	mDeleteDataButton.lock()->setTextSize(0.6f);
	mDeleteDataButton.lock()->setTextColour(32, 64, 32);

	mNoButton = Button::create(Vec2(320 - 192, 600), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mNoButton.lock()->setText(TextManager::getInstance()->getText("feno"));
	mNoButton.lock()->setTextSize(0.6f);
	mNoButton.lock()->setTextColour(32, 64, 32);

	mState = STATE_INPUT;

	TransitionWindow::setup();
}

bool DeleteSureWindow::update()
{
	return TransitionWindow::update();
}

void DeleteSureWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("feoptions"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	switch (mState)
	{
		case STATE_INPUT:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 150 + 25, 640 - 40, TextManager::getInstance()->getText("fewithdrawtext"), 255, 0.45f, Font::ALIGN_LEFT, 32, 64, 32);
			break;
		}

		case STATE_SUBMITTED_KILL:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 150 + 25, 640 - 20, TextManager::getInstance()->getText("fewithdrawsubmit"), 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}

		case STATE_RESULT:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 150 + 25, 640 - 40, mMessage.c_str(), 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}
	}

}

void DeleteSureWindow::submitKillRequest()
{
	ServerComms::getInstance()->submitKillRequest(this);
	mState = STATE_SUBMITTED_KILL;

	EntityManager::getInstance()->remove(mNoButton.lock());
	EntityManager::getInstance()->remove(mDeleteDataButton.lock());
}

void DeleteSureWindow::onKillRequestCompleted(bool success, HttpConnection& http)
{
	if (success)
	{
		TiXmlDocument* doc = http.getResponseDataAsXML();

        if (doc && (doc->Error() == 0))
        {
            TiXmlNode* killRequest = EasyXML::firstChildElementNamed(doc, "killrequest");
            TiXmlNode* success = EasyXML::firstChildElementNamed(killRequest, "success");
            TiXmlNode* message = EasyXML::firstChildElementNamed(killRequest, "message");

            mState = STATE_RESULT;

            if (killRequest)
            {
                const char* successText = EasyXML::getText(success);

                if (successText && !strcmp(successText, "1"))
                {
                    SaveData::getInstance()->removeValue("server", "userid");
                    SaveData::getInstance()->removeValue("server", "killcode");
                    SaveData::getInstance()->setValueInt("config", "submit", 0);
                    SaveData::getInstance()->commit();
                }

                if (message)
                {
                    mMessage = EasyXML::getText(message);
                }
                else
                {
                    mMessage = TextManager::getInstance()->getText("fewithdrawerror0");
                }
            }
            else
            {
                mMessage = TextManager::getInstance()->getText("fewithdrawerror1");
            }
        }
        else
        {
            mMessage = TextManager::getInstance()->getText("fewithdrawerror2");
        }
	}
	else
	{
		mMessage = TextManager::getInstance()->getText("fewithdrawerror3");
		mState = STATE_RESULT;
	}

	mContinueButton = Button::create(Vec2(320 - 192/2, 500), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mContinueButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mContinueButton.lock()->setTextSize(0.6f);
	mContinueButton.lock()->setTextColour(32, 64, 32);
}

void DeleteSureWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (eventType == Button::EVENT_CLICK && object == mDeleteDataButton)
	{
		submitKillRequest();
	}

	if (eventType == Button::EVENT_CLICK && object == mNoButton)
	{
		MainMode::getInstance()->changeWindow(OptionsWindow::create());
	}

	if (eventType == Button::EVENT_CLICK && object == mContinueButton)
	{
		MainMode::getInstance()->changeWindow(OptionsWindow::create());
	}
}






Reference<OptionsWindow> OptionsWindow::create()
{
    Reference<OptionsWindow> b(new OptionsWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

OptionsWindow::~OptionsWindow()
{
}

void OptionsWindow::setup()
{
	std::vector<SelectBox::SelectBoxOption> toggleOptions;
	toggleOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("feon"), (void *) 1));
	toggleOptions.push_back(SelectBox::SelectBoxOption(TextManager::getInstance()->getText("feoff"), (void *) 0));

	if (SaveData::getInstance()->getValueInt("server", "userid", -1) != -1)
	{
		sprintf(mUserId, "ID:%d", SaveData::getInstance()->getValueInt("server", "userid", -1));
	}
	else
	{
		strcpy(mUserId, "");
	}

	mMusicSelect = SelectBox::create(Vec2(640-320, 100), Vec2(320, 85), toggleOptions, 3, mThis);
	mMusicSelect.lock()->setSelectedOptionByTag((void *) (uint64_t) SaveData::getInstance()->getValueInt("config", "music", 1), false);

	mSfxSelect = SelectBox::create(Vec2(640-320, 200), Vec2(320, 85), toggleOptions, 3, mThis);
	mSfxSelect.lock()->setSelectedOptionByTag((void *) (uint64_t) SaveData::getInstance()->getValueInt("config", "sfx", 1), false);
	
	mSubmitDataSelect = SelectBox::create(Vec2(640-320, 300), Vec2(320, 85), toggleOptions, 3, mThis);
	mSubmitDataSelect.lock()->setSelectedOptionByTag((void *) (uint64_t) SaveData::getInstance()->getValueInt("config", "submit", 1), false);
/*
	std::vector<SelectBox::SelectBoxOption> ageOpts = MainMode::getInstance()->getAgeOptions();
	std::vector<SelectBox::SelectBoxOption> genderOpts = MainMode::getInstance()->getGenderOptions();

	mAgeSelect = SelectBox::create(Vec2(640-256, 400), Vec2(256, 85), ageOpts, 3, mThis);
	mAgeSelect.lock()->setSelectedOptionByTag((void *) SaveData::getInstance()->getValueInt("demographic", "age", 0), false);

	mGenderSelect = SelectBox::create(Vec2(640-256, 500), Vec2(256, 85), genderOpts, 3, mThis);
	mGenderSelect.lock()->setSelectedOptionByTag((void *) SaveData::getInstance()->getValueInt("demographic", "gender", 0), false);
*/
	mDeleteDataButton = Button::create(Vec2(320 - 192/2, 580), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mDeleteDataButton.lock()->setText(TextManager::getInstance()->getText("fewithdraw"));
	mDeleteDataButton.lock()->setTextSize(0.6f);
	mDeleteDataButton.lock()->setTextColour(32, 64, 32);

	mTermsButton = Button::create(Vec2(320 - 192/2, 800), Vec2(192, 64), 3, Texture::getRes(RSC("button192")), mThis);
	mTermsButton.lock()->setText(TextManager::getInstance()->getText("feviewterms"));
	mTermsButton.lock()->setTextSize(0.6f);
	mTermsButton.lock()->setTextColour(32, 64, 32);

	StackedWindow::setup();
}

bool OptionsWindow::update()
{
	return StackedWindow::update();
}

void OptionsWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, TextManager::getInstance()->getText("feoptions"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 100 + 25, 640, TextManager::getInstance()->getText("femusic"), 255, 0.50f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 200 + 25, 640, TextManager::getInstance()->getText("fesoundeffects"), 255, 0.50f, Font::ALIGN_LEFT, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 315 + 25, 640, TextManager::getInstance()->getText("feparticipate"), 255, 0.50f, Font::ALIGN_LEFT | Font::ALIGN_MIDDLE, 32, 64, 32);
	//Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 400 + 25, 640, "Your age", 255, 0.6f, Font::ALIGN_LEFT, 32, 64, 32);
	//Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 500 + 25, 640, "Your gender", 255, 0.6f, Font::ALIGN_LEFT, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 415 + 25, 640 - 50, TextManager::getInstance()->getText("fewithdrawtext"), 255, 0.55f, Font::ALIGN_LEFT, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 700 + 25, 640 - 50, TextManager::getInstance()->getText("feviewtermstext"), 255, 0.55f, Font::ALIGN_LEFT, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 960 - 40, 640 - 20, mUserId, 255, 0.4f, Font::ALIGN_LEFT, 32, 64, 32);
}

void OptionsWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (eventType == Button::EVENT_CLICK && object == mDeleteDataButton)
	{
		MainMode::getInstance()->changeWindow(DeleteSureWindow::create());
	}

	if (object.lock()->getType() == SelectBox::getClassType() &&  eventType == SelectBox::EVENT_CHANGE_SELECTION)
	{
		SaveData::getInstance()->setValueInt("config", "music", (int) mMusicSelect.lock()->getSelectedOption()->getTagAsInt());
		SaveData::getInstance()->setValueInt("config", "sfx", (int) mSfxSelect.lock()->getSelectedOption()->getTagAsInt());
		SaveData::getInstance()->setValueInt("config", "submit", (int) mSubmitDataSelect.lock()->getSelectedOption()->getTagAsInt());
	//	SaveData::getInstance()->setValueInt("demographic", "age", (int) mAgeSelect.lock()->getSelectedOption()->tag);
	//	SaveData::getInstance()->setValueInt("demographic", "gender", (int) mGenderSelect.lock()->getSelectedOption()->tag);
		SaveData::getInstance()->commit();

		MainMode::getInstance()->setOptions();
	}

	if (object == mTermsButton && eventType == Button::EVENT_CLICK)
	{		
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(TermsWindow::create());
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}



Reference<GameMoreInfoWindow> GameMoreInfoWindow::create()
{
    Reference<GameMoreInfoWindow> b(new GameMoreInfoWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void GameMoreInfoWindow::setup()
{
	mIntroText = TextScrollView::create(Vec2(10, 150), Vec2(640 - 20, 800), MainMode::getInstance()->getGameText("neuro"), 5, 0.6f, mThis);
	StackedWindow::setup();
}

bool GameMoreInfoWindow::update()
{
	return TransitionWindow::update();
}

void GameMoreInfoWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 15, 640, MainMode::getInstance()->getGameText("name").c_str(), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 50, 640, TextManager::getInstance()->getText("femoreinfo"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
}

void GameMoreInfoWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	StackedWindow::onEvent(object, classType, eventType, eventData);
}






Reference<GameStatsWindow> GameStatsWindow::create()
{
    Reference<GameStatsWindow> b(new GameStatsWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

GameStatsWindow::~GameStatsWindow()
{
    ServerComms::getInstance()->cancel();
}

void GameStatsWindow::setup()
{
	std::vector<SelectBox::SelectBoxOption> ageOpts = MainMode::getInstance()->getAgeOptions();
	ageOpts.insert(ageOpts.begin(), SelectBox::SelectBoxOption(TextManager::getInstance()->getText("feallages"), (void *) -1));

	std::vector<SelectBox::SelectBoxOption> genderOpts = MainMode::getInstance()->getGenderOptions();
	genderOpts.insert(genderOpts.begin(), SelectBox::SelectBoxOption(TextManager::getInstance()->getText("feboth"), (void *) -1));

	mAgeSelect = SelectBox::create(Vec2(0, 160), Vec2(320, 85), ageOpts, 3, mThis);
	mGenderSelect = SelectBox::create(Vec2(320, 160), Vec2(320, 85), genderOpts, 3, mThis);

	SelectBox::SelectBoxOption* ageOpt = &(*mAgeSelect.lock()->getOptions())[0];
	mAgeSelect.lock()->setSelectedOption(*ageOpt, false);

	SelectBox::SelectBoxOption* genderOpt = &(*mGenderSelect.lock()->getOptions())[0];
	mGenderSelect.lock()->setSelectedOption(*genderOpt, false);

	mGraph = SymbolGraph::create(Vec2(64, 280), Vec2(512, 256), 
				getZOrder() + 1, mThis);

	mGraph.lock()->setAxis(Texture::getRes(RSC("popgraph")), Texture::getRes(RSC("person")), 0, 100, 
		Rect2(Vec2(0,0), Vec2(512, 256)), Vec2(32, 32));

	mShowError = true;
    mErrorMessage = TextManager::getInstance()->getText("feconnecting");

	mCompletedHttp = NULL;

	getStats();

	mBestScore = -1;
	mBestScoreShowable = -1;
	mBestPercentile = 0;

	StackedWindow::setup();
}

bool GameStatsWindow::update()
{
	if (mCompletedHttp)
	{
		processStats();
		// TODO: delete this?
		mCompletedHttp = NULL;
	}
	return TransitionWindow::update();
}

void GameStatsWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	if (mBestScore != -1)
	{
		char score[32];
		char perc[32];
		sprintf(perc, "%d%%", mBestPercentile);

		if (mBestScoreShowable != -1)
		{
			sprintf(score, "%d", mBestScoreShowable);
		}
		else
		{
			sprintf(score, "%d", mBestScore);
		}

		Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + 160, wp.y + 450 + 80 + 30, 640, TextManager::getInstance()->getText("fepersonalbest"), 255, 0.5f, Font::ALIGN_CENTRE, 32, 64, 32);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + 160, wp.y + 450 + 80 + 60, 640, score, 255, 1.0f, Font::ALIGN_CENTRE, 32, 64, 32);

		Font::getRes(RSC("kidprint"))->draw(wp.x + 160, wp.y + 450 + 80 + 30, 640, TextManager::getInstance()->getText("feyouscored"), 255, 0.5f, Font::ALIGN_CENTRE, 32, 64, 32);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 160, wp.y + 450 + 80 + 50, 640, perc, 255, 1.0f, Font::ALIGN_CENTRE, 32, 64, 32);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 160, wp.y + 450 + 80 + 100, 640, TextManager::getInstance()->getText("feother"), 255, 0.5f, Font::ALIGN_CENTRE, 32, 64, 32);
	}
	else
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 450 + 80 + 30, 620, TextManager::getInstance()->getText("fenotplayed"), 255, 0.6f, Font::ALIGN_LEFT, 32, 64, 32);
	}

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320 / 2, wp.y + 120, 640, TextManager::getInstance()->getText("feage"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + (320 / 2), wp.y + 120, 640, TextManager::getInstance()->getText("fegender"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 15, 640, MainMode::getInstance()->getGameText("name").c_str(), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 50, 640, TextManager::getInstance()->getText("feseehowyou"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 700, 640 - 20, TextManager::getInstance()->getText("stats"), 255, 0.6f, Font::ALIGN_LEFT, 32, 64, 32);
    
    if (mShowError)
    {
        Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 400, 640 - 200, mErrorMessage.c_str(), 255, 0.6f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 255, 255, 255);
    }

}

void GameStatsWindow::getStats()
{
	SelectBox::SelectBoxOption* ageOpt = mAgeSelect.lock()->getSelectedOption();
	SelectBox::SelectBoxOption* genderOpt = mGenderSelect.lock()->getSelectedOption();
	
    ServerComms::getInstance()->cancel();
    
    mShowError = true;
    mErrorMessage = TextManager::getInstance()->getText("feconnecting");

    mGraph.lock()->clearElements();
    
	ServerComms::getInstance()->getGameStats(MainMode::getInstance()->getCurrentGame(), ageOpt->getTagAsInt(),
		(int) genderOpt->getTagAsInt(), this);
}

void GameStatsWindow::processStats()
{
    mShowError = false;
    
	// TODO: Check the age and gender is what was requested
	TiXmlDocument* doc = mCompletedHttp->getResponseDataAsXML();

	TiXmlNode* graph = NULL;
	TiXmlNode* values = NULL;
	TiXmlNode* error = NULL;

	if (doc && (doc->Error() == 0))
	{
		graph = EasyXML::firstChildElementNamed(doc, "graph");
		values = EasyXML::firstChildElementNamed(graph, "values", false);
		error = EasyXML::firstChildElementNamed(graph, "error", false);

		if (values)
		{
			mGraph.lock()->setDataFromXML(values);

			float best = SaveData::getInstance()->getValueFloat(
				Game::getGameShortName(MainMode::getInstance()->getCurrentGame()), "best", -1);

			float bestShowable = SaveData::getInstance()->getValueFloat(
				Game::getGameShortName(MainMode::getInstance()->getCurrentGame()), "bestshowable", -1);

			if (best != -1)
			{
				mGraph.lock()->addMarker(best, Texture::getRes(RSC("bscore")));
				mBestScore = best;
				mBestScoreShowable = bestShowable;
				mBestPercentile = mGraph.lock()->calculatePercentile(best);

				SelectBox::SelectBoxOption* ageOpt = mAgeSelect.lock()->getSelectedOption();
				SelectBox::SelectBoxOption* genderOpt = mGenderSelect.lock()->getSelectedOption();

				// Only save the overall percentile to the config file if we've got all options set
				// to show the whole population
				if (((int) ageOpt->getTagAsInt() == -1) && ((int) genderOpt->getTagAsInt() == -1))
				{
					// Write the percentile to the config file
					SaveData::getInstance()->setValueInt(Game::getGameShortName(MainMode::getInstance()->getCurrentGame()), "percentile", mBestPercentile);
					SaveData::getInstance()->commit();
				}
			}
		}
	}
	else
	{
		mShowError = true;
		mErrorMessage = TextManager::getInstance()->getText("fenoconnection");
	}

	if (error)
	{
		TiXmlNode* text = EasyXML::firstChildElementNamed(error, "text", false);

		if (text)
		{
			mShowError = true;
			mErrorMessage = std::string(EasyXML::getText(text));
		}
	}
}

void GameStatsWindow::onGetStatsCompleted(bool success, HttpConnection& http)
{
	if (success)
	{
		mCompletedHttp = &http;
	}
	else
	{
		mShowError = true;
		mErrorMessage = TextManager::getInstance()->getText("fenostats");
	}
}

void GameStatsWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (eventType == SelectBox::EVENT_CHANGE_SELECTION)
	{
		getStats();
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}





Reference<GameLoadWindow> GameLoadWindow::create()
{
    Reference<GameLoadWindow> b(new GameLoadWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void GameLoadWindow::setup()
{
	mStartButton = Button::create(Vec2(300 - 140/2, 880), Vec2(192, 64),
		getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mStartButton.lock()->setText(TextManager::getInstance()->getText("start"));
	mStartButton.lock()->setTextSize(0.6f);
	mStartButton.lock()->setTextColour(32, 64, 32);
	mStartButton.lock()->setVisible(false);
    mStartButton.lock()->setInteractive(false);

	MainMode::getInstance()->createGame(MainMode::getInstance()->getCurrentGame());

	std::string text;

	text = MainMode::getInstance()->getGameText("instruct");

	if (MainMode::getInstance()->isMovisensXSMode() &&
        MainMode::getInstance()->getCurrentGame() == Game::GAME_WORKING_MEMORY)
	{
		std::string trialTypeEnabled = Base::getMovisensXSConfigParameter("trialtypes");

		if (trialTypeEnabled != "")
		{
			if ((trialTypeEnabled.find('4') == std::string::npos) &&
					(trialTypeEnabled.find('5') == std::string::npos))
			{
				text = MainMode::getInstance()->getGameText("instructshort");
			}
		}
	}


	mIntroText = TextScrollView::create(Vec2(10, 90), Vec2(640 - 20, 780), text.c_str(), 5, 0.53f, mThis);

	mTimer.restart();
	mLoaded = false;

	TransitionWindow::setup();
}

bool GameLoadWindow::update()
{
	if ((getTransitionState() == TransitionWindow::STATE_NONE) && (!mLoaded))
	{
		MainMode::getInstance()->loadGame();
		mStartButton.lock()->setVisible(true);
        mStartButton.lock()->setInteractive(true);
		mLoaded = true;
	}

	return TransitionWindow::update();
}

void GameLoadWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 15, 640, MainMode::getInstance()->getGameText("name").c_str(), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 50, 640, TextManager::getInstance()->getText("howtoplay"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

	if (MainMode::getInstance()->getCurrentGame() == Game::GAME_RISK_HAPPINESS)
	{
		if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
		{
			Texture::getRes(RSC("rhinst-de"))->draw(
					wp.x + 320 - Texture::getRes(RSC("rhinst-de"))->getScaledWidth() / 2, wp.y + 455);
		}
		else
		{
			Texture::getRes(RSC("rhinst"))->draw(
					wp.x + 340 - Texture::getRes(RSC("rhinst"))->getScaledWidth() / 2, wp.y + 460);
		}
	}

	if (MainMode::getInstance()->getCurrentGame() == Game::GAME_CARD)
	{
		Texture::getRes(RSC("cdinst1"))->draw(wp.x + 320 - Texture::getRes(RSC("cdinst1"))->getScaledWidth() / 2, wp.y + 570);
		//Texture::getRes(RSC("cdinst2"))->draw(wp.x + 340 - Texture::getRes(RSC("cdinst2"))->getScaledWidth() / 2, wp.y + 650);
	}

	if (MainMode::getInstance()->getCurrentGame() == Game::GAME_WORKING_MEMORY)
	{
		mIntroText.lock()->setPos(Vec2(10, 150));
		Texture::getRes(RSC("wminst"))->draw(wp.x + 320 - Texture::getRes(RSC("wminst"))->getScaledWidth() / 2, wp.y + 550);
	}


	if (MainMode::getInstance()->getCurrentGame() == Game::GAME_FRUIT_TAP)
	{
		mIntroText.lock()->setPos(Vec2(10, 100));

		if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
		{
			Texture::getRes(RSC("ftinst-de"))->draw(wp.x + 320 - Texture::getRes(RSC("ftinst-de"))->getScaledWidth() / 2, wp.y + 470);
		}
		else
		{
			Texture::getRes(RSC("ftinst"))->draw(wp.x + 320 - Texture::getRes(RSC("ftinst"))->getScaledWidth() / 2,
												 wp.y + 470);
		}
	}


	if (MainMode::getInstance()->getCurrentGame() == Game::GAME_ATTENTIONAL_BLINK)
	{
		mIntroText.lock()->setPos(Vec2(10, 190));
	}

	if (!mLoaded)
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 880, 880, TextManager::getInstance()->getText("feloading"), 255, 1.0f, Font::ALIGN_CENTRE, 32, 64, 32);
	}
}

void GameLoadWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mStartButton)
	{
		mGameStartTimeStamp = TimeStamp::now();
		MainMode::getInstance()->startGame();
	}
}





Reference<GameIntroductionWindow> GameIntroductionWindow::create()
{
    Reference<GameIntroductionWindow> b(new GameIntroductionWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void GameIntroductionWindow::setup()
{
	mStatsButton = Button::create(Vec2(10, 880), Vec2(192, 64), 
		getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mStatsButton.lock()->setText(TextManager::getInstance()->getText("fecompare"));
	mStatsButton.lock()->setTextSize(0.6f);
	mStatsButton.lock()->setTextColour(32, 64, 32);

	mFindOutMoreButton = Button::create(Vec2(10 + 213, 880), Vec2(192, 64), 
		getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mFindOutMoreButton.lock()->setText(TextManager::getInstance()->getText("femoreinfo"));
	mFindOutMoreButton.lock()->setTextSize(0.6f);
	mFindOutMoreButton.lock()->setTextColour(32, 64, 32);

	mPlayButton = Button::create(Vec2(10 + (213 * 2), 880), Vec2(192, 64), 
		getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mPlayButton.lock()->setText(TextManager::getInstance()->getText("Play"));
	mPlayButton.lock()->setTextSize(0.6f);
	mPlayButton.lock()->setTextColour(32, 64, 32);

	mIntroText = TextScrollView::create(Vec2(60, 130), Vec2(640 - 120, 450), MainMode::getInstance()->getGameText("intro"), 5, 0.6f, mThis);

	mCharacterSarah = ((rand() % 2) == 0)? true: false;

	StackedWindow::setup();
}

bool GameIntroductionWindow::update()
{
	return TransitionWindow::update();
}

void GameIntroductionWindow::render()
{
	Vec2 wp = getWorldPos();

	if (mCharacterSarah)
	{
		Texture::getRes(RSC("sarahp"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
	}
	else
	{
		Texture::getRes(RSC("dennisp"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
	}
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, MainMode::getInstance()->getGameText("name").c_str(), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);


//	Texture::getRes(RSC("dennis"))->draw(wp.x + 0, wp.y + 600);
//	Texture::getRes(RSC("sarah"))->draw(wp.x + 640 - 256, wp.y + 600);
}

void GameIntroductionWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mPlayButton)
	{
		MainMode::getInstance()->changeWindow(GameLoadWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mStatsButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(GameStatsWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mFindOutMoreButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(GameMoreInfoWindow::create());
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}



Reference<GameSelectWindow> GameSelectWindow::create()
{
    Reference<GameSelectWindow> b(new GameSelectWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void GameSelectWindow::setup()
{
	mEnvelopeTimer.restart();
	mNewGlowTimer.restart();

	mScrollView = ScrollView::create(Vec2(0, 170), Vec2(640, 130 * 5), Vec2(640, 512 + 64), ScrollView::AXIS_Y, getZOrder() + 1, mThis);
	mScrollView.lock()->setDebugEnable(false);

	mMessageButton = Button::create(Vec2(640 - 100, 35), Vec2(128, 83),
		getZOrder() + 1, NULL, mThis);

	for (int r = 0; r < 6; r++)
	{
		char*  gameOrdering[8] = {"cc", "cd", "rd", "fs", "wm", "ft", "ab", "rh"};
		int percentile = SaveData::getInstance()->getValueInt(gameOrdering[r], "percentile", -1);

		if (SaveData::getInstance()->getValueInt(gameOrdering[r], "numplays", 0) == 0)
		{
			mNewButton[r] = Button::create(Vec2((640 - 160), (130 * r) - 5), Vec2(80, 64),
				getZOrder() + 3, Texture::getRes(RSC("newstar")), mScrollView);
			mNewButton[r].lock()->setSecondaryImage(Texture::getRes(RSC("newstarh")), 0, 0, 1.0f);
			mNewButton[r].lock()->setSecondaryColour(128, 128, 128, 128);
			mNewButton[r].lock()->setInteractive(false);
			mNewButton[r].lock()->setClickThrough(true);
		}
		else if (percentile != -1)
		{
			char str[128];
			sprintf(str, "%d%%", percentile);

			mScoreButton[r] = Button::create(Vec2((640 - 80), (130 * r) - 5), Vec2(80, 64),
				getZOrder() + 3, NULL, mScrollView);
			mScoreButton[r].lock()->setSecondaryImage(Texture::getRes(RSC("person")), -25, 5, 1.0f);
			mScoreButton[r].lock()->setSecondaryColour(255, 255, 255, 255);
			mScoreButton[r].lock()->setInteractive(false);
			mScoreButton[r].lock()->setText(str);
			mScoreButton[r].lock()->setTextSize(0.40f);
			mScoreButton[r].lock()->setTextColour(255, 255, 255);
			mScoreButton[r].lock()->setTextOffset(Vec2(-90, -15));
			mScoreButton[r].lock()->setClickThrough(true);
		}
	}

	mCardButton = Button::create(Vec2((640 - 512) / 2, 130 * 1), Vec2(512, 128),
		getZOrder() + 2, Texture::getRes(RSC("blackbox")), mScrollView);
	mCardButton.lock()->setText(TextManager::getInstance()->getText("cdname"));
	mCardButton.lock()->setTextSize(0.53f);
	mCardButton.lock()->setTextColour(255, 255, 255);
	mCardButton.lock()->setTextOffset(Vec2(64, 0));
	mCardButton.lock()->setSecondaryImage(Texture::getRes(RSC("risk")), 0, 0, 1.0f);
	mCardButton.lock()->setInteractive(true);

	mCoconutButton = Button::create(Vec2((640 - 512) / 2, 130 * 0), Vec2(512, 128),
		getZOrder() + 2, Texture::getRes(RSC("blackbox")), mScrollView);
	mCoconutButton.lock()->setText(TextManager::getInstance()->getText("ccname"));
	mCoconutButton.lock()->setTextSize(0.53f);
	mCoconutButton.lock()->setTextColour(255, 255, 255);
	mCoconutButton.lock()->setTextOffset(Vec2(64, 0));
	mCoconutButton.lock()->setSecondaryImage(Texture::getRes(RSC("pressure")), 0, 0, 1.0f);
	mCoconutButton.lock()->setInteractive(true);

	mWorkingMemoryButton = Button::create(Vec2((640 - 512) / 2, 130 * 2), Vec2(512, 128),
		getZOrder() + 2, Texture::getRes(RSC("blackbox")), mScrollView);
	mWorkingMemoryButton.lock()->setText(TextManager::getInstance()->getText("wmname"));
	mWorkingMemoryButton.lock()->setTextSize(0.53f);
	mWorkingMemoryButton.lock()->setTextColour(255, 255, 255);
	mWorkingMemoryButton.lock()->setTextOffset(Vec2(64, 0));
	mWorkingMemoryButton.lock()->setSecondaryImage(Texture::getRes(RSC("ring")), 0, 0, 1.0f);

	mFruitTapButton = Button::create(Vec2((640 - 512) / 2, 130 * 3), Vec2(512, 128),
				getZOrder() + 2, Texture::getRes(RSC("blackbox")), mScrollView);
	mFruitTapButton.lock()->setText(TextManager::getInstance()->getText("ftname"));
	mFruitTapButton.lock()->setTextSize(0.53f);
	mFruitTapButton.lock()->setTextColour(255, 255, 255);
	mFruitTapButton.lock()->setTextOffset(Vec2(64, 0));
	mFruitTapButton.lock()->setSecondaryImage(Texture::getRes(RSC("pearim")), 0, 0, 1.0f);

	mRewardHappinessButton = Button::create(Vec2((640 - 512) / 2, 130 * 4), Vec2(512, 128),
		getZOrder() + 2, Texture::getRes(RSC("blackbox")), mScrollView);
	mRewardHappinessButton.lock()->setText(TextManager::getInstance()->getText("rhname"));
	mRewardHappinessButton.lock()->setTextSize(0.53f);
	mRewardHappinessButton.lock()->setTextColour(255, 255, 255);
	mRewardHappinessButton.lock()->setTextOffset(Vec2(64, 0));
	mRewardHappinessButton.lock()->setSecondaryImage(Texture::getRes(RSC("spinnerim")), 0, 0, 1.0f);

/*
	mResultsScreenButton = Button::create(Vec2(10, -30), Vec2(640 - 10, 90),
		getZOrder() + 1, NULL, mThis);
	mResultsScreenButton.lock()->setText("Results Screen (for debugging only!)");
	mResultsScreenButton.lock()->setTextSize(0.5f);
	mResultsScreenButton.lock()->setTextColour(32, 64, 32);
*/
	mOptionsButton = Button::create(Vec2(25 + 30, 890 - 98), Vec2(212 - 60, 177),
		getZOrder() + 1, NULL, mThis);
	mOptionsButton.lock()->setText(TextManager::getInstance()->getText("feoptions"));
	mOptionsButton.lock()->setTextSize(0.45f);
	mOptionsButton.lock()->setTextColour(0, 0, 0);

	mAboutButton = Button::create(Vec2(212 + 30, 890 - 98), Vec2(212 - 60, 177),
				getZOrder() + 1, NULL, mThis);
	mAboutButton.lock()->setText(TextManager::getInstance()->getText("feabout"));
	mAboutButton.lock()->setTextSize(0.45f);
	mAboutButton.lock()->setTextColour(0, 0, 0);

	mWhatIsButton = Button::create(Vec2(432 - 25 + 20, 890 - 98), Vec2(212 - 40, 177),
				getZOrder() + 1, NULL, mThis);
	mWhatIsButton.lock()->setText(TextManager::getInstance()->getText("fewhatis"));
	mWhatIsButton.lock()->setTextSize(0.45f);
	mWhatIsButton.lock()->setTextColour(0, 0, 0);

	for (int r = 0; r < NUM_CLOUDS; r++)
	{
		mCloudPos[r] = Vec2(rand() % 640, 150 + rand() % 400);
	}

	StackedWindow::setup();

	MessageManager::getInstance()->checkForMessages();
}

bool GameSelectWindow::update()
{
#ifdef __ANDROID__
	// Handle the back button quitting from this screen on Android
	if (Button::getGlobalInputEnable() && Base::getKeyPressed(Base::KEY_BACK_BUTTON))
	{
		Base::requestExitToOS();
	}
#endif

	for (int r = 0; r < Game::GAME_COUNT; r++)
	{
		if (mNewButton[r].isValid())
		{
			Reference<Button> button = mNewButton[r].lock();

			float glow = (sin((mNewGlowTimer.getElapsed() + (0.5f * r)) * 8.0f) + 1.0f) * 0.25f;
			int value = (int) (64 + (glow * 128.0f));

			button->setSecondaryColour(value, value, value, value);
		}
	}

	return TransitionWindow::update();
}

void GameSelectWindow::render()
{
	Vec2 wp = getWorldPos();
    
	Texture::getRes(RSC("titlebg"))->draw(wp.x + 0, wp.y - MainMode::getVirtualOffsetY());
	Texture::getRes(RSC("logo"))->draw(wp.x + (640 - 385) / 2, wp.y + 0);

	if (!mScrollView.lock()->atTopExtent())
	{
		Texture::getRes(RSC("arrowup"))->draw(wp.x + 640 / 2 - 87/2, wp.y + 180 - 60 - (int) (mNewGlowTimer.getElapsed() * 15.0f) % 6);
	}

	if (!mScrollView.lock()->atBottomExtent())
	{
		Texture::getRes(RSC("arrowdn"))->draw(wp.x+ 640 / 2 - 87/2, 160 + wp.y + 512 + 64 + (int) (mNewGlowTimer.getElapsed() * 15.0f) % 6);
	}

	if (MessageManager::getInstance()->isNewMessage())
	{
		Vec2 pos(640 - 100, 35 + sinf(mEnvelopeTimer.getElapsed() * 3.0f) * 13.0f);
		mMessageButton.lock()->setPos(pos);

		//debugPrintf("Env posx: %f, %f\n", pos.x, pos.y);

		Texture::getRes(RSC("envlp"))->draw(wp.x + pos.x, wp.y + pos.y);
	
		int alpha = (int) (sinf(mEnvelopeTimer.getElapsed() * 6.0f) * 512.0f);
		Texture::getRes(RSC("envlp-g"))->draw(wp.x + pos.x, wp.y + pos.y, alpha, 1.0f, alpha, alpha, alpha);
	}
	else
	{
		Texture::getRes(RSC("envlp"))->draw(wp.x + mMessageButton.lock()->getPos().x, wp.y + mMessageButton.lock()->getPos().y);
	}

	for (int r = 0; r < NUM_CLOUDS; r++)
	{
		Texture::getRes(RSC("cloud"))->draw(wp.x + mCloudPos[r].x, wp.y + mCloudPos[r].y, 128, 0.2f + (550.0f - mCloudPos[r].y) * 0.004f);
		mCloudPos[r].x -= 0.4f + (550.0f - mCloudPos[r].y) / 500.0f;

		if (mCloudPos[r].x < -256)
		{
			mCloudPos[r] = Vec2(640, 150 + rand() % 400);
		}
	}
}

void GameSelectWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mWorkingMemoryButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_WORKING_MEMORY);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mFruitTapButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_FRUIT_TAP);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mAttentionalBlinkButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_ATTENTIONAL_BLINK);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mRewardHappinessButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_RISK_HAPPINESS);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mRadarButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_RADAR);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mCardButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_CARD);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mCoconutButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_COCONUT);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mFishButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_FISH);
		MainMode::getInstance()->changeWindow(GameIntroductionWindow::create());
	}


	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mResultsScreenButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->setCurrentGame(Game::GAME_WORKING_MEMORY);
		WeakReference<GameOverWindow> gow =	GameOverWindow::create();
		gow.lock()->setScore(35.0f, GameOverWindow::SCORE_DISPLAY_INT);

		MainMode::getInstance()->changeWindow(gow);
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mOptionsButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(OptionsWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mAboutButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(AboutWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mWhatIsButton)
	{
		STACK_CURRENT_WINDOW();
		IntroWindow::setupGameIntro();
		MainMode::getInstance()->changeWindow(IntroWindow::create());
	}

	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mMessageButton)
	{
		STACK_CURRENT_WINDOW();
		MainMode::getInstance()->changeWindow(MessageWindow::create());
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}

Reference<InvalidStartWindow> InvalidStartWindow::create()
{
    Reference<InvalidStartWindow> b(new InvalidStartWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void InvalidStartWindow::setup()
{
    TransitionWindow::setup();
	mExitButton = Button::create(Vec2(640-192 - 192, 720), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
	mExitButton.lock()->setTextSize(0.6f);
	mExitButton.lock()->setTextColour(32, 64, 32);
	mExitButton.lock()->setText("Exit");
}

bool InvalidStartWindow::update()
{

    return TransitionWindow::update();
}

void InvalidStartWindow::render()
{
    Vec2 wp = getWorldPos();

    Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
    Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 200, 640,
                                        "This app functions only as\npart of the movisensXS app.\n\nPlease start the movisensXS app from your app drawer.", 255, 0.75f, Font::ALIGN_CENTRE, 0, 0, 0);
}

void InvalidStartWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && eventType == Button::EVENT_CLICK && object == mExitButton)
	{
		Base::requestExitToOS();
	}
}


