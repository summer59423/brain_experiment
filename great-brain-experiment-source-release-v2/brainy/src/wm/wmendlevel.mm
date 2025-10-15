#include "wmendlevel.h"
#include "wmgame.h"
#include "mainmode.h"
#include "gameoverwindow.h"
#include "textmanager.h"
#import "../../../engine/src/system/TextManager.h"
#import "../../../engine/src/system/graphics.h"
#import "../../../engine/src/system/rect2.h"
#import "../../../engine/src/system/button.h"
#include <vector>

Reference<Graph> Graph::create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent)
{
    Reference<Graph> b(new Graph(pos, size, z, parent));
    b->init(b);
    b->setup();
    return b;
}
	
void Graph::setup()
{
	setInteractive(false);
	Window::setup();
}

void Graph::setAxis(Texture* graphTex, Rect2 dataArea, Rect2 graphArea)
{
	mGraphTex = graphTex;
	mGraphArea = graphArea;
	mDataArea = dataArea;
}

void Graph::setData(std::vector<GraphPoint> data)
{
	mData = data;
}

bool Graph::update()
{
	return true;
}

void Graph::render()
{
	Vec2 pos = getWorldPos();

	Vec2 graphSize = mGraphArea.getBottomRight() - mGraphArea.getTopLeft();
	Vec2 dataSize = mDataArea.getBottomRight() - mDataArea.getTopLeft();
	Vec2 graphTopLeft = getWorldPos() + mGraphArea.getTopLeft();
	Vec2 graphBottomRight = getWorldPos() + mGraphArea.getBottomRight();

	Vec2 scale = graphSize / dataSize;
	scale.y = -scale.y;

	mGraphTex->draw(pos.x, pos.y);

	for (std::vector<GraphPoint>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		GraphPoint& point = *it;
		Vec2 plotPos = Vec2(graphTopLeft.x, graphBottomRight.y) + (point.position * scale);

		point.texture->draw(plotPos.x - point.texture->getWidth() / 2.0f, 
			plotPos.y - point.texture->getHeight() / 2.0f, 255, 1.0f, point.red, point.green, point.blue);
	}
}



Reference<WMEndLevelWindow> WMEndLevelWindow::create()
{
    Reference<WMEndLevelWindow> b(new WMEndLevelWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void WMEndLevelWindow::setup()
{
	mContinueButton = Button::create(Vec2(320 - 192/2, 700), Vec2(192, 64), 
				getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mContinueButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mContinueButton.lock()->setTextSize(0.6f);
	mContinueButton.lock()->setTextColour(32, 64, 32);

	mGraph = Graph::create(Vec2(64, 200), Vec2(512, 256), getZOrder() + 1, mThis);

	if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
	{
        mGraph.lock()->setAxis(Texture::getRes(RSC("axis-de")), Rect2(Vec2(0, 0), Vec2(7, 13)),
                               Rect2(Vec2(26, 17), Vec2(491, 230)));
    }
    else
    {
        mGraph.lock()->setAxis(Texture::getRes(RSC("axis")), Rect2(Vec2(0, 0), Vec2(7, 13)),
                               Rect2(Vec2(26, 17), Vec2(491, 230)));
    }

	std::vector<Graph::GraphPoint> graph;

	std::vector<float> score = WMGame::getInstance()->getGameScoring().getLevelScores();

	int level = 0;
	for (std::vector<float>::iterator p = score.begin(); p != score.end(); p++)
	{
		Graph::GraphPoint gp = Graph::GraphPoint(Vec2(level, *p), Texture::getRes(RSC("point")));
		
		if (level == score.size() - 1)
		{
			gp.setColour(0, 255, 0);
		}

		graph.push_back(gp);
		level++;
	}

	mGraph.lock()->setData(graph);

	TransitionWindow::setup();
}

bool WMEndLevelWindow::update()
{

	return TransitionWindow::update();
}

void WMEndLevelWindow::render()
{
   // void draw(int x, int y, int width, const char* string, int alpha = 255, float scale = 1.0f, u32 align = ALIGN_LEFT, int red = 255, int green = 255, int blue = 255, TexturePage* texturePage = NULL, int* texPageLookup = NULL);
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	if (WMGame::getInstance()->getGameScoring().isGameFinished())
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 15, 640, TextManager::getInstance()->getText("ccgameover"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);

		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 500, 620, TextManager::getInstance()->getText("wmgameover"), 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
	}
	else
	{
		int level = WMGame::getInstance()->getGameScoring().getCurrentLevel();

		char str[32];
		sprintf(str, TextManager::getInstance()->getText("levelxcomplete"), level + 1);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 15, 640, str, 255, 0.6f, Font::ALIGN_CENTRE, 32, 64, 32);
			
		Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + 500, 620, TextManager::getInstance()->getText("wmnextlevel"), 255, 0.6f, Font::ALIGN_LEFT, 32, 64, 32);
	}
}

void WMEndLevelWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mContinueButton && eventType == Button::EVENT_CLICK)
	{
		if (WMGame::getInstance()->getGameScoring().isGameFinished())
		{
			WeakReference<GameOverWindow> gameOver = GameOverWindow::create();
			std::vector<float> scores = WMGame::getInstance()->getGameScoring().getLevelScores();
			float score = scores[scores.size() - 1] * 100.0f;
			gameOver.lock()->setGame(WMGame::getInstance());
			gameOver.lock()->setScore((int) score, GameOverWindow::SCORE_DISPLAY_INT);

			char str[256];
			sprintf(str, "I scored %d points on 'How much can I remember?' in The Great Brain Experiment!  Can you beat me?", 
					(int) score);

			gameOver.lock()->setSocialPost(str);

			MainMode::getInstance()->changeWindow(gameOver);
		}
		else
		{
			MainMode::getInstance()->changeWindow(WMGameWindow::create());
		}
	}
}
