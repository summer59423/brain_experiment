
#include "FrontEndMode.h"
#include "base.h"
#include "graphics.h"
#include "HTTPConnection.h"
#include "tinyxml/tinyxml.h"
#include "easyxml.h"
#include "socialshare.h"
#include "entitymanager.h"
#include "textwindow.h"

HttpConnection* connection;

FrontEndMode::FrontEndMode()
	: Singleton<FrontEndMode>(this)
{
}

FrontEndMode::~FrontEndMode()
{
    EntityManager::getInstance()->removeAll();
    delete EntityManager::getInstance();
}

void FrontEndMode::init()
{
	new EntityManager();
	EntityManager::getInstance()->setUpdateExtent(Vec2(0, 0), Vec2(640, 960));
	EntityManager::getInstance()->setRenderExtent(Vec2(0, 0), Vec2(640, 960));

	mWindow = Window::create(Vec2(000, 200), Vec2(400, 400), 4, WeakReference<Entity>(NULL));

	mSlider = Slider::create(Vec2(000, 000), Vec2(640, 50), 0, 10, 1, 4, WeakReference<Entity>(NULL));
	
	mScrollView = ScrollView::create(Vec2(0, 0), Vec2(640, 960), Vec2(640, 300), ScrollView::AXIS_Y, 5, mWindow);
	mScrollView.lock()->setDebugEnable(true);
		
	mYesButton = Button::create(Vec2(50, 300), Vec2(150, 150), 9, Texture::getRes(RSC("test")),
            mScrollView);
    mYesButton.lock()->setText("Hello World");

	std::vector<SelectBox::SelectBoxOption> opts;

	opts.push_back(SelectBox::SelectBoxOption("Male", (void *) 0));
	opts.push_back(SelectBox::SelectBoxOption("Female", (void *) 1));
	opts.push_back(SelectBox::SelectBoxOption("Both", (void *) 2));

	mSelect = SelectBox::create(Vec2(50, 350), Vec2(400, 40), opts, 7, WeakReference<Entity>(NULL));

	std::vector<SelectBox::SelectBoxOption> ageOpts;
	
	ageOpts.push_back(SelectBox::SelectBoxOption("18-30", (void *) 1));
	ageOpts.push_back(SelectBox::SelectBoxOption("31-45", (void *) 2));
	ageOpts.push_back(SelectBox::SelectBoxOption("46-60", (void *) 3));
	ageOpts.push_back(SelectBox::SelectBoxOption("61 and over", (void *) 4));

	mAgeSelect = SelectBox::create(Vec2(50, 400), Vec2(400, 40), ageOpts, 7, WeakReference<Entity>(NULL));

}

void FrontEndMode::update()
{
	EntityManager::getInstance()->update();
	
	Button::staticUpdate();
}

void FrontEndMode::render()
{
	glClearColor(1.0f, 0.0f, 0.0f, 1.0f);
	glClear(GL_COLOR_BUFFER_BIT);
	EntityManager::getInstance()->render();
	
	Rect2 clip(Vec2(0, 0), Vec2(960, 640));
	bool res = mYesButton.lock()->getClipExtent(clip);

}

