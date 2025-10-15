#include "logomode.h"
#include "graphics.h"
#include "fade.h"
#include "mainmode.h"

LogoMode::LogoMode()
	: Singleton<LogoMode>(this)
{
	mLogoTexture = new Texture("logoscreen.png", Texture::getScaleOnLoad());
	Fade::getInstance()->startFadeIn(Fade::FADE_BLACK);
	mTimer.restart();
	mLoaded = false;
	mStartedFadeOut = false;
}

LogoMode::~LogoMode()
{
	delete mLogoTexture;
	glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
}

void LogoMode::init()
{

}

void LogoMode::update()
{
	if (!mLoaded && !Fade::getInstance()->isFading())
	{
		mLoaded = true;
		ResourceManager::getInstance()->load(0, "global/global_init.ini");
	}

	if (mLoaded && !Fade::getInstance()->isFading() && mTimer.getElapsed() > 2.0f)
	{
		changeMode(new MainMode());
	}
}

void LogoMode::render()
{
	glClearColor(1.0f, 1.0f, 1.0f, 1.0f);
	glClear(GL_COLOR_BUFFER_BIT);
	mLogoTexture->draw(0, 0);
}

