#include "ftgame.h"
#include "ftwindow.h"
#include "mainmode.h"
#include "easyxml.h"
#include "tinyxml/tinyxml.h"
#include <algorithm>


FTGame::FTGame()
	: Singleton<FTGame>(this)
{

}

FTGame::~FTGame()
{
	SampleManager::stopAllSounds();
	ResourceManager::getInstance()->unload(1);
}

void FTGame::load()
{
	ResourceManager::getInstance()->load(1, "ft/ftres.ini");
}

void FTGame::init()
{
	MainMode::getInstance()->changeWindow(FTGameWindow::create());
	Base::startMusic(2);
	addPlayCount();
}

void FTGame::update()
{

}

void FTGame::render()
{

}

