#include "base.h"
#include "graphics.h"
#include "main.h"
#include "appmode.h"
#include "fade.h"
#include "particle.h"
#include "touchbutton.h"
#include "resourcemanager.h"
#include "sample.h"
//#include "magicparticles/MagicParticlesManager.h"
#include "TextManager.h"
#include "servercomms.h"
#include "logomode.h"
#include "messages.h"

#include "actions.h"
#include "random.h"
#include "FrontEndMode.h"
#include "MainMode.h"
#include "timer.h"
#include "socialshare.h"
#include "savedata.h"

// Define one of these symbols to run the specified mode on startup

//#define FE_TEST
#define MAIN_TEST

void init();
void display();

enum State {
	STATE_RUN
};


AppMode* currentAppMode = NULL;
State state = STATE_RUN;

bool mIsLargeScreenMode = false;
bool mIsIPadMode = false;
bool mFadeStarted = false;

bool isLargeScreenMode()
{
	return mIsLargeScreenMode;
}

bool isIPadMode()
{
	return mIsIPadMode;
}

void processOptions()
{
	
#ifdef __SDL__
	
	// If SDL version is being run, we use command line parameters to set
	// the iPhone 4 or original iPhone resolution.

	Base::setGameDataPath("data/", Base::PATH_TYPE_DATA);
	Base::setGameDataPath("data/", Base::PATH_TYPE_TEXTURE);
	Base::setGameDataPath("data/particles/", Base::PATH_TYPE_PARTICLES);

	if (true)
	{
		if (Base::isOptionEnabled("smallwindow"))
		{
			Base::setPhysicalScreenSize(640/2, 960/2);
			Base::setVirtualScreenSize(640, 960);
		}
		else if (Base::isOptionEnabled("iphone5"))
		{
			Base::setPhysicalScreenSize(367, 650);
			//Base::setPhysicalScreenSize(640, 1136);
			Base::setVirtualOffset(0, (1136 - 960) / 2);
			Base::setVirtualScreenSize(640, 1136);
		}
		else if (Base::isOptionEnabled("iphone3gs"))
		{
			Base::setPhysicalScreenSize(640, 960);
			//Base::setPhysicalScreenSize(640, 1136);
			Base::setVirtualOffset(0, 0);
			Base::setVirtualScreenSize(640, 960);
			Texture::setScaleOnLoad(2);
			Texture::setTextureResourceDrawScale(2);
		}
		else if (Base::isOptionEnabled("fullscreen"))
		{
			Base::setPhysicalScreenSize(640, 960);
			Base::setVirtualScreenSize(640, 960);
		}
		else
		{
			Base::setPhysicalScreenSize(640, 960);
			Base::setVirtualOffset(0, 0);
			Base::setVirtualScreenSize(640, 960);
		}

		//Base::setPhysicalScreenSize(853, 640);
        //Base::setVirtualScreenSize(853, 640);
	
		mIsLargeScreenMode = true;
	}
	else
	{
		// TODO: Enable downscaling of textures for small screens
		Base::setPhysicalScreenSize(320, 480);
		Base::setVirtualScreenSize(640, 960);
		Texture::setTextureResourceDrawScale(2.0f);
		Texture::setScaleOnLoad(2);
		mIsLargeScreenMode = false;
	}
#endif

#ifdef __IPHONE__

	// On the iPhone, the screen size is already set correctly, so we
	// just need to set the right data path.
	
	Base::setGameDataPath("data/", Base::PATH_TYPE_DATA);
	Base::setGameDataPath("data/", Base::PATH_TYPE_TEXTURE);
	Base::setGameDataPath("data/particles", Base::PATH_TYPE_PARTICLES);
	
	Base::setOrientation(Base::ORIENT_PORTRAIT, true);
	
	if ( ((Base::getScreenWidth() == 960) && (Base::getScreenHeight() == 640)))
	{
		mIsLargeScreenMode = false;
		Texture::setTextureResourceDrawScale(1.0f);
		Texture::setScaleOnLoad(1);
        Base::setVirtualScreenSize(960, 640);
	}
	else
	{
		mIsLargeScreenMode = true;
		Texture::setScaleOnLoad(1);
		Texture::setTextureResourceDrawScale(1.0f);
        Base::setVirtualScreenSize(960, 640);
	}
	
	if ((Base::getScreenWidth() == 768) && (Base::getScreenHeight() == 1024))
	{
		mIsIPadMode = true;
	}
	else 
	{
		mIsIPadMode = false;
	}


#endif

#ifdef __ANDROID__
	Base::setGameDataPath("", Base::PATH_TYPE_DATA);
	Base::setGameDataPath("", Base::PATH_TYPE_TEXTURE);
    Base::setVirtualScreenSize(640, 960);

	// Low end phones seem to run out of VRAM?  System RAM?
	if (Base::getScreenWidth() <= 320)
	{
		Texture::setTextureResourceDrawScale(2.0f);
		Texture::setScaleOnLoad(2);
	}
#endif
}

void loadGame()
{
	ResourceManager::getInstance()->load(0, "global/global.ini");
#ifndef __ANDROID__
	ResourceManager::getInstance()->load(0, "global/global_init.ini");
#endif
//	ResourceManager::getInstance()->load(98, "audio/globalsounds.ini");
}


void init()
{
	new SaveData();
	new Fade();
	new ParticleManager();
	new ResourceManager();
	new TextManager();
	new ServerComms("servercomms.xml");
	SampleManager::init();
	
	loadGame();
//	CursorManager::getInstance()->load();

	if (Base::isOptionEnabled("fullscreen"))
	{
		Base::setFullScreenEnable(true);
	}

	new ActionManager();
	
	HttpConnection::staticInit();

	new MessageManager();

	Base::srand(time(NULL));
	
	if (Base::isOptionEnabled("nomusic"))
	{
		Base::setMusicEnable(false);
	}
		
	if (Base::isOptionEnabled("nosfx"))
	{
		Base::setSoundEnable(false);
	}
    
    // On Windows, sets the window title
	Base::setWindowTitle("The Great Brain Experiment");

    // Set up the sharing system
    SocialShare::init();
    SocialShare::setTwitterData("zjWtQfQ1htOnlnxON3b9yg", "8ymLEtUznqvMDpXy9AANeQQnU13LDK7XuUl2MizHsK4");
    SocialShare::setFacebookData("147842765368009");
    SocialShare::finishStartup("The Great Brain Experiment", "http://www.thegreatbrainexperiment.com/");

#ifdef MAIN_TEST
#ifdef __ANDROID__
	currentAppMode = new LogoMode();
#else
	currentAppMode = new MainMode();
#endif
#endif

	currentAppMode->load();
	currentAppMode->init();
	
}

void updateGame()
{
	// RAG: TODO: Need to have a proper frame time for smooth movement
	const float dt = 1.0f/30.0f;
	ActionManager::getInstance()->update(dt);
	
	currentAppMode->update();
	ParticleManager::getInstance()->update();
	Fade::getInstance()->update();
	ServerComms::getInstance()->update();
	MessageManager::getInstance()->update();

	if (AppMode::getNextMode() != NULL)
	{
		if (!Fade::getInstance()->isFading())
		{
			if (!mFadeStarted)
			{
				Fade::getInstance()->startFadeOut(Fade::FADE_BLACK);
				mFadeStarted = true;
				TouchButton::setInputEnable(false);
			}
			else
			{
				debugPrintf("Deleting old mode\n");
				delete currentAppMode;
				currentAppMode = AppMode::getNextMode();
				debugPrintf("Initting new mode\n");
				currentAppMode->init();

				AppMode::changeMode(NULL);

				Fade::getInstance()->startFadeIn(Fade::FADE_BLACK);
				mFadeStarted = false;
				TouchButton::setInputEnable(true);
			}
		}
	}
	
	Base::eEvent e = Base::getEvent();
	
	switch (e)
	{
		case Base::EVENT_INTERRUPTION_START:
		{
			currentAppMode->interruptionBegin();
			break;
		}
			
		case Base::EVENT_INTERRUPTION_END:
		{
			currentAppMode->interruptionEnd();
			break;
		}

		case Base::EVENT_QUIT_TO_OS:
		{
#ifndef __IPHONE__
			delete currentAppMode;
			AppMode::changeMode(NULL);
			Base::requestExitToOS();
#endif
			break;
		}
			
		case Base::EVENT_NONE:
			break;
	}
	
	Base::clearEvent();
}


void update()
{
//	printf("Touch: %d\n", Base::isTouchDown());

	if (state == STATE_RUN)
	{
		updateGame();
	}
	
	TouchButton::callHandlers();
	Timer::updateAll();
}



void render()
{
	if (state == STATE_RUN)
	{
		currentAppMode->render();
		ParticleManager::getInstance()->render();
		Fade::getInstance()->render();
	}

#ifdef CAPTURE
	Texture* capture = new Texture(Base::getScreenWidth(), Base::getScreenHeight());
	capture->captureFrameBuffer(0, 0);

	char name[64];
	static int count = 0;

	sprintf(name, "capture%05d.png", count / 3);
	if ((count % 3) == 0)
	{
		capture->saveToPNG(name);
	}
	count++;
	delete capture;
#endif
	
}

void onExit()
{
	if (currentAppMode)
	{
		delete currentAppMode;
		currentAppMode = NULL;
	}
	
	delete ServerComms::getInstance();

	HttpConnection::staticDestroy();
	
	delete Fade::getInstance();
	delete ParticleManager::getInstance();
	delete TextManager::getInstance();
//	delete CursorManager::getInstance();
	delete ActionManager::getInstance();	
	delete SaveData::getInstance();
}

void onSuspend()
{
    if (currentAppMode)
    {
        currentAppMode->appSuspend();
    }
}

void onResume()
{
    if (currentAppMode)
    {
        currentAppMode->appResume();
    }
}


AppMode* AppMode::resumeFromFile(FILE* file)
{
	return NULL;
}


