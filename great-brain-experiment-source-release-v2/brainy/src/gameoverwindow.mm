#include "base.h"
#include "gameoverwindow.h"
#include "socialshare.h"
#include "mainmode.h"
#include <algorithm>
#include "servercomms.h"
#include "easyxml.h"
#include "frontendwindows.h"
#include "savedata.h"
#include "rh/rhgame.h"
#include "TextManager.h"
#import "../../engine/src/system/graphics.h"
#include <cfloat>

Reference<SymbolGraphMarker> SymbolGraphMarker::create(Vec2 pos, int z, Texture* tex, 
														 WeakReference<Entity> parent)
{
    Reference<SymbolGraphMarker> b(new SymbolGraphMarker(pos, Vec2(0, 0), z, parent));
    b->init(b);
    b->setup(tex);
    return b;
}

void SymbolGraphMarker::setup(Texture* tex)
{
	mMiddle = mPos;

	setPos(mMiddle - Vec2(tex->getScaledWidth() / 2, tex->getScaledHeight() / 2));
	setSize(Vec2(tex->getScaledWidth(), tex->getScaledHeight()));

	Window::setup();
	mTimer.restart();

	mTexture = tex;

}

bool SymbolGraphMarker::update()
{

	return true;
}

void SymbolGraphMarker::render()
{
	Vec2 pos = getWorldPos();

	mTexture->draw(pos.x, pos.y);
}





Reference<SymbolGraphElement> SymbolGraphElement::create(Vec2 pos, Vec2 size, int z, Texture* tex, 
														 WeakReference<Entity> parent)
{
    Reference<SymbolGraphElement> b(new SymbolGraphElement(pos, size, z, parent));
    b->init(b);
    b->setup(tex);
    return b;
}

void SymbolGraphElement::setup(Texture* tex)
{
	mTexture = tex;
	Window::setup();

	if ((rand() % 2) == 0)
	{
		mCurrentPos = Vec2(-640-(rand() % 400), (rand() % 300) - 150);
	}
	else
	{
		mCurrentPos = Vec2(640+(rand() % 400), (rand() % 300) - 150);
	}

	mTimer.restart();
	mTimer.setElapsed(rand() % 10);

	mStepTimer.setPeriod(2.0f);
	mStepTimer.setRepeat(true);
	mStepTimer.restart();
	mStepTimer.setElapsed((rand() % 20) * 0.1f);
}

bool SymbolGraphElement::update()
{
	Vec2 offs = (-mCurrentPos) / 3.0f;

	if (offs.x > 8)
	{
		offs.x = 8;
	}
	if (offs.x < -8)
	{
		offs.x = -8;
	}
	if (offs.y > 2)
	{
		offs.y = 2;
	}
	if (offs.y < -2)
	{
		offs.y = -2;
	}

	mCurrentPos += offs;

	mBounceOffs = Vec2(0, offs.length() * ABS(sinf(mTimer.getElapsed() * 15.0f) * 2.5f));

	return true;
}

void SymbolGraphElement::render()
{
	Vec2 pos = getWorldPos();
	mTexture->draw(pos.x + mCurrentPos.x, pos.y + mCurrentPos.y - mBounceOffs.y);
}



Reference<SymbolGraph> SymbolGraph::create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent)
{
    Reference<SymbolGraph> b(new SymbolGraph(pos, size, z, parent));
    b->init(b);
    b->setup();
    return b;
}

void SymbolGraph::setup()
{
	Window::setup();
}

void SymbolGraph::setAxis(Texture* graphTex, Texture* elementTex, float dataMin, float dataMax, 
						  Rect2 graphArea, Vec2 elementSize)
{
	mGraphTex = graphTex;
	mElementTex = elementTex;
	mDataMin = dataMin;
	mDataMax = dataMax;
	mGraphArea = graphArea;
	mElementSize = elementSize;
}

bool SymbolGraph::sortByX(GraphPoint a, GraphPoint b)
{
	return (a.position.x < b.position.x);
}

void SymbolGraph::addMarker(float value, Texture* tex)
{
	if (value <= mDataMin)
	{
		value = mDataMin;
	}

	if (value >= mDataMax)
	{
		value = mDataMax;
	}

	Vec2 markerPos = Vec2(
		((value - mDataMin) / (mDataMax - mDataMin)) * (mGraphArea.getBottomRight().x - mGraphArea.getTopLeft().x) + mElementSize.x / 2.0f,
		mSize.y / 2.0f);

	WeakReference<SymbolGraphMarker> marker = 
		SymbolGraphMarker::create(markerPos, getZOrder() + 5, tex, mThis);	
}

void SymbolGraph::setData(std::vector<GraphPoint> data)
{
	mData = data;
	
	// Sort into X order
	std::sort(mData.begin(), mData.end(), &SymbolGraph::sortByX);

	createElements();
}

void SymbolGraph::setDataFromXML(TiXmlNode* node)
{
	mData.clear();

	mDataMin = EasyXML::getAttributeFloat(node, "datamin", false, 0);
	mDataMax = EasyXML::getAttributeFloat(node, "datamax", false, 100);

	TiXmlNode* value = EasyXML::firstChildElementNamed(node, "value");

	while (value)
	{
		float score = EasyXML::getAttributeFloat(value, "score", false, 0);
		float count = EasyXML::getAttributeFloat(value, "count", false, 0);

		GraphPoint point(Vec2(score, count));

		mData.push_back(point);

		value = value->NextSibling("value");
	}

	// Sort into X order
	std::sort(mData.begin(), mData.end(), &SymbolGraph::sortByX);

	for (std::vector<GraphPoint>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		GraphPoint p = *it;
		debugPrintf("%f, %f\n", p.position.x, p.position.y);
	}

	createElements();
}

float SymbolGraph::getGraphHeightAtX(float x)
{
	GraphPoint* prev = NULL;

	for (std::vector<GraphPoint>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		GraphPoint* current = &*it;

		if (current->position.x >= x)
		{
			float prevX = prev? prev->position.x: 0;
			float prevY = prev? prev->position.y: 0;
			float prop;

			if (current->position.x - prevX < FLT_EPSILON)
			{
				prop = 1;
			}
			else
			{
				prop = (x - prevX) / (current->position.x - prevX);
			}

			return prevY + (prop * (current->position.y - prevY));
		}

		prev = &*it;
	}

	return 0;
}

void SymbolGraph::clearElements()
{
    EntityManager::getInstance()->removeAllWithParent(mThis.lock());
}

int SymbolGraph::calculatePercentile(int value)
{    
	double total = 0;
    
    const int SAMPLES = 200;

	double binSize = (mDataMax - mDataMin) / ((float) (SAMPLES));

	int group = SAMPLES;
	double groupTotal = -1;

	for (int r = 0; r <= SAMPLES; r++)
	{
		float y = getGraphHeightAtX(mDataMin + (r * binSize));
		if ((mDataMin + (r * binSize) >= value) && (group == SAMPLES))
		{
			group = r;
			groupTotal = total;
			debugPrintf("group: %d  groupTotal: %f\n", r, groupTotal);
		}
		total += y;
		debugPrintf("r: %d  X: %f  Total: %f  Y: %f\n", r, mDataMin + (r * binSize), total, y);
	}

	if (groupTotal == -1)
	{
		groupTotal = total;
	}

	if (total < FLT_EPSILON)
	{
		return 100;
	}
	else
	{
		return (int) (((groupTotal / total) * 100.0f) + 0.5f);
	}
}

void SymbolGraph::createElements()
{
    clearElements();
    
	float bins = (mGraphArea.getBottomRight().x - mGraphArea.getTopLeft().x) / mElementSize.x;
	float binSize = (mDataMax - mDataMin) / (bins - 1);

	

	std::vector<int> binElements;
	binElements.resize(bins);

	double elementValue = 2.5f;

	double leftOverValue = 0.0f;
	int leftOverBinCount = 0;
	int leftOverBinTotal = 0;

	// Normalise area under graph to 100
	std::vector<double> values;

	double total = 0;

	for (int r = 0; r < bins; r++)
	{
		float value = getGraphHeightAtX(mDataMin + r * binSize);

		static int SAMPLES = 5.0f;

		// HACK: Smooth out the results
		double offset = binSize / SAMPLES;
		double t = 0;

		for (double s = -SAMPLES/2.0; s < SAMPLES/2.0; s++)
		{
			t += getGraphHeightAtX(mDataMin + r * binSize + (offset * s));
		}
		
		t /= SAMPLES;

		values.push_back(t);
		total += t;
		debugPrintf("%d: %f   x=%f\n", r, values[r], mDataMin + r * binSize);
	}


	double scaleFactor = 100.0f / total;

	for (int r = 0; r < bins; r++)
	{
		values[r] *= scaleFactor;
	}

	for (int r = 0; r < bins; r++)
	{
		double value = values[r];
		
/*		while (value >= elementValue - FLT_EPSILON)
		{
			value -= elementValue;
			binElements[r]++;
		}*/

		int elements = (int) (value / elementValue);
		value -= (elements * elementValue);
		binElements[r] += elements;


		leftOverValue += value;
		leftOverBinCount++;
		leftOverBinTotal += r;

		if (leftOverValue >= elementValue - FLT_EPSILON)
		{
			int el = leftOverBinTotal / leftOverBinCount;
			binElements[el] += leftOverValue / elementValue;
			leftOverValue -= elementValue;
			leftOverBinCount = 0;
			leftOverBinTotal = 0;
		}
	}
	
	// Final blob

	if (leftOverValue >= elementValue / 2.0f)
	{
		int el = leftOverBinTotal / leftOverBinCount;
		binElements[el]++;
	}

	int tot = 0;
	for (int r = 0; r < bins; r++)
	{
		tot += binElements[r];
		debugPrintf("%f  %d   %d\n", values[r], binElements[r], tot);
	}

	// Add elements to hex grid

	float gridCellsY = (mGraphArea.getBottomRight().y - mGraphArea.getTopLeft().y) / mElementSize.y;


	for (int x = 0; x < bins; x++)
	{
		float yOffs = x % 2? mElementSize.y / 2.0f: 0;
		float maxCells = x % 2? gridCellsY - 1: gridCellsY;

		if (binElements[x] <= maxCells)
		{
			std::vector<int> filled;

			for (int r = 0; r < maxCells; r++)
			{
				filled.push_back(r);
			}

			for (int y = 0; y < binElements[x]; y++)
			{
				Vec2 randomOffs = Vec2((rand() % 12) - 6, (rand() % 12) - 6);

				int pos = rand() % filled.size();
				int yPos = filled[pos];
				filled.erase(std::remove(filled.begin(), filled.end(), yPos), filled.end());

				debugPrintf("x: %d  y: %d\n", x, yPos);

				Vec2 elPos = Vec2(x * mElementSize.x, yPos * mElementSize.y + yOffs) + randomOffs;

				WeakReference<SymbolGraphElement> el = SymbolGraphElement::create(elPos, Vec2(0, 0), getZOrder() + 1 + rand() % 2, mElementTex, mThis);
				el.lock()->setAlwaysRender(true);
				el.lock()->setAlwaysUpdate(true);
			}
		}
		else
		{
			// To many elements, so just create a long line of thingies
			for (int y = 0; y < binElements[x]; y++)
			{
				Vec2 randomOffs = Vec2((rand() % 12) - 6, (rand() % 12) - 6);

				float spacing = (float) (mGraphArea.getBottomRight().y - mGraphArea.getTopLeft().y - (mElementSize.y * 0.5f)) / (float) binElements[x];
				Vec2 elPos = Vec2(x * mElementSize.x, y * spacing + yOffs) + randomOffs;

				WeakReference<SymbolGraphElement> el = SymbolGraphElement::create(elPos, Vec2(0, 0), getZOrder() + 1 + rand() % 2, mElementTex, mThis);
				el.lock()->setAlwaysRender(true);
				el.lock()->setAlwaysUpdate(true);
			}
		}
	}

}

bool SymbolGraph::update()
{
	return true;
}


void SymbolGraph::render()
{
	Vec2 pos = getWorldPos();
	mGraphTex->draw(pos.x, pos.y);
}



Reference<GameOverWindow> GameOverWindow::create()
{
    Reference<GameOverWindow> b(new GameOverWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

GameOverWindow::~GameOverWindow()
{
    ServerComms::getInstance()->cancel();
}

void GameOverWindow::setup()
{
	TransitionWindow::setup();

	mReplayButton = Button::create(Vec2(10, 880), Vec2(192, 64), 
				getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mReplayButton.lock()->setTextSize(0.6f);
	mReplayButton.lock()->setTextColour(32, 64, 32);
	mReplayButton.lock()->setText("Replay");

	mShareButton = Button::create(Vec2(10 + 213, 880), Vec2(192, 64), 
				getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mShareButton.lock()->setTextSize(0.6f);
	mShareButton.lock()->setTextColour(32, 64, 32);
	mShareButton.lock()->setText("Share");
	mShareButton.lock()->setInteractive(false);

	mExitButton = Button::create(Vec2(10 + 213 * 2, 880), Vec2(192, 64), 
				getZOrder() + 1, Texture::getRes(RSC("button192")), mThis);
	mExitButton.lock()->setTextSize(0.6f);
	mExitButton.lock()->setTextColour(32, 64, 32);
	mExitButton.lock()->setText(TextManager::getInstance()->getText("exit"));

	mGraph = SymbolGraph::create(Vec2(64, 220), Vec2(512, 256), 
				getZOrder() + 1, mThis);
	mGraph.lock()->setAxis(Texture::getRes(RSC("popgraph")), Texture::getRes(RSC("person")), 0, 100, 
		Rect2(Vec2(0,0), Vec2(512, 256)), Vec2(32, 32));

//	mDebriefText = TextScrollView::create(Vec2(10, 600), Vec2(640 - 20, 280), MainMode::getInstance()->getGameText("debrief"), 5, mThis);

	mScorePercentile = -1;

	mShowError = true;
    mErrorMessage = "Connecting to server...";

	mBestScore = false;

	mPercentileSocial = false;

	mGetStatsFinished = false;

/*	std::vector<SymbolGraph::GraphPoint> data;

	data.push_back(SymbolGraph::GraphPoint(Vec2(0, 0)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(20, 10)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(40, 20)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(50, 60)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(60, 20)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(80, 10)));
	data.push_back(SymbolGraph::GraphPoint(Vec2(100, 0)));

	mGraph.lock()->setData(data);
*/

	//	mGraph.lock()->addMarker(55, Texture::getRes(RSC("cscore")));
//	mGraph.lock()->addMarker(75, Texture::getRes(RSC("bscore")));

	mScore = 0;
	mScoreDisplay = SCORE_DISPLAY_ONE_DP;

	if (MainMode::getInstance()->isMovisensXSMode())
	{
		mReplayButton.lock()->setVisible(false);
		mReplayButton.lock()->setInteractive(false);

		mShareButton.lock()->setVisible(false);
		mShareButton.lock()->setInteractive(false);

		mGraph.lock()->setVisible(false);

		mErrorMessage = "";

		changeState(STATE_SUBMIT_SCORE);
	}

#ifdef LAB_TEST_VERSION
	mReplayButton.lock()->setVisible(false);
	mReplayButton.lock()->setInteractive(false);

	mShareButton.lock()->setVisible(false);
	mShareButton.lock()->setInteractive(false);

	mGraph.lock()->setVisible(false);
#endif
}


void GameOverWindow::setScore(float score, GameOverWindow::eScoreDisplay scoreDisplay, float showableScore)
{
	mScore = score; 
	mScoreDisplay = scoreDisplay; 
	mShowableScore = showableScore;

	float best = SaveData::getInstance()->getValueFloat(
		Game::getGameShortName(mGame->getGameId()), "best", -1);

	float bestShowable = SaveData::getInstance()->getValueFloat(
		Game::getGameShortName(mGame->getGameId()), "bestshowable", -1);

	if (best == -1 || best < mScore)
	{
		mBestScore = true;
		best = mScore;
		bestShowable = showableScore;
		mBestTimer.restart();
	}

	SaveData::getInstance()->setValueFloat(Game::getGameShortName(mGame->getGameId()), "best", best);

	if (bestShowable != -1)
	{
		SaveData::getInstance()->setValueFloat(Game::getGameShortName(mGame->getGameId()), "bestshowable", bestShowable);
	}

	SaveData::getInstance()->commit();

	mBestScoreValue = best;

	if (showableScore == -1)
	{
		scoreToString(mScore, mScoreString);
		scoreToString(mBestScoreValue, mBestScoreString);
	}
	else
	{
		scoreToString(mShowableScore, mScoreString);
		scoreToString(bestShowable, mBestScoreString);
	}
}


bool GameOverWindow::update()
{
	switch (mState)
	{
		case STATE_SUBMIT_SCORE:
		{
			mGame->submitScore();

			if (MainMode::getInstance()->isMovisensXSMode())
            {
			    changeState(STATE_READY);
            }
            else
            {
                changeState(STATE_WAIT_SCORE);
            }

			break;
		}

		case STATE_WAIT_SCORE:
		{
			if (!ServerComms::getInstance()->isRunning())
			{
				// Finished submitting, so get stats
				// TODO: Fill in correct age, gender
#ifndef LAB_TEST_VERSION
				ServerComms::getInstance()->getGameStats(mGame->getGameId(), -1, -1, this);
				changeState(STATE_WAIT_STATS);
#else
				changeState(STATE_READY);
				mShowError = false;
#endif
			}
			break;
		}

		case STATE_WAIT_STATS:
		{
			if (mGetStatsFinished)
			{
				processStats();
				changeState(STATE_READY);
			}

			break;
		}

		case STATE_READY:
		{

			break;
		}
	}

	return TransitionWindow::update();
}

void GameOverWindow::onGetStatsCompleted(bool success, HttpConnection& http)
{
	if (success)
	{
		mGetStatsFinished = true;
		mHttpFinished = &http;
	}
    else
    {
        mShowError = true;
        mErrorMessage = "Unable to connect to server.\nPlease check your internet connection.";
		changeState(STATE_READY);
    }
}

void GameOverWindow::processStats()
{
    mShowError = false;

	TiXmlDocument* doc = mHttpFinished->getResponseDataAsXML();

	// TODO: Check the age and gender is what was requested

    if (doc && doc->Error() == 0)
    {
        TiXmlNode* graph = EasyXML::firstChildElementNamed(doc, "graph");
        TiXmlNode* values = EasyXML::firstChildElementNamed(graph, "values", false);
        TiXmlNode* error = EasyXML::firstChildElementNamed(graph, "error", false);

        if (values)
        {
            mGraph.lock()->setDataFromXML(values);

            mGraph.lock()->addMarker(mScore, Texture::getRes(RSC("cscore")));
            mScorePercentile = mGraph.lock()->calculatePercentile(mScore);

            if (mBestScoreValue != -1)
            {
                mGraph.lock()->addMarker(mBestScoreValue, Texture::getRes(RSC("bscore")));
            }

			// Write the percentile to the config file if it's the best so far
			if (mBestScore)
			{
				SaveData::getInstance()->setValueInt(Game::getGameShortName(mGame->getGameId()), "percentile", mScorePercentile);
				SaveData::getInstance()->commit();
			}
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
    else
    {
        mShowError = true;
        mErrorMessage = "Invalid response from server.";
    }
        
}

void GameOverWindow::changeState(eState state)
{
	mState = state;
	mStateTimer.restart();
}

void GameOverWindow::scoreToString(float score, char* string)
{
	switch (mScoreDisplay)
	{
		case SCORE_DISPLAY_ONE_DP:
		{
			sprintf(string, "%0.1f", score);
			break;
		}

		case SCORE_DISPLAY_INT:
		{
			sprintf(string, "%d", (int) score);
			break;
		}
	}
}

void GameOverWindow::render() {
//	    void draw(int x, int y, int width, const char* string, int alpha = 255, float scale = 1.0f, u32 align = ALIGN_LEFT, int red = 255, int green = 255, int blue = 255, TexturePage* texturePage = NULL, int* texPageLookup = NULL);

	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x + 0, wp.y - MainMode::getVirtualOffsetY());
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640,
										MainMode::getInstance()->getGameText("name").c_str(), 255, 0.6f,
										Font::ALIGN_CENTRE, 32, 64, 32);

#ifndef LAB_TEST_VERSION

	if (mScorePercentile != -1) {
		char str[100];
		sprintf(str, "%d%%", mScorePercentile);

		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 500, 640, "You are better than", 255, 0.55f,
											Font::ALIGN_CENTRE, 32, 64, 32);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 530, 640, str, 255, 0.7f, Font::ALIGN_CENTRE, 32, 64,
											32);
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 570, 640, "of other players.", 255, 0.55f,
											Font::ALIGN_CENTRE, 32, 64, 32);
	}

	int yOffs = 0;

	if (MainMode::getInstance()->isMovisensXSMode()) {
		yOffs = 150;
	}
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 80 + 30 + yOffs, 640,
										TextManager::getInstance()->getText("yourscore"), 255, 0.5f, Font::ALIGN_CENTRE,
										32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 80 + 60 + yOffs, 640, mScoreString, 255, 1.0f,
										Font::ALIGN_CENTRE, 32, 64, 32);

	if (!MainMode::getInstance()->isMovisensXSMode())
	{
		if (mBestScore)
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + 160, wp.y + 80 + 85 + yOffs, 220,
												TextManager::getInstance()->getText("yournewrecord"), 255,
												0.6f + sinf(mBestTimer.getElapsed() * 2.0f) * 0.05f,
												Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE);
		}
		else
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + 160, wp.y + 80 + 30 + yOffs, 640,
												TextManager::getInstance()->getText("personalbest"), 255, 0.5f,
												Font::ALIGN_CENTRE);
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320 + 160, wp.y + 80 + 60 + yOffs, 640, mBestScoreString, 255,
												1.0f, Font::ALIGN_CENTRE);
		}
	}
#else
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 180 + 30, 640, TextManager::getInstance()->getText("yourscore"), 255, 0.5f, Font::ALIGN_CENTRE, 32, 64, 32);
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 180 + 60, 640, mScoreString, 255, 1.5f, Font::ALIGN_CENTRE, 32, 64, 32);
#endif

	if (mShowError)
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 350, 480, mErrorMessage.c_str(), 255, 0.6f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE);
	}
}

void GameOverWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mShareButton && eventType == Button::EVENT_CLICK)
	{
		if (mPercentileSocial)
		{
			if (mState == STATE_READY)
			{
				char post[256];
				sprintf(post, mSocialPost.c_str(), mScorePercentile);
				SocialShare::post(post, MainMode::getInstance()->getSocialURL(), MainMode::getInstance()->getSocialImage(), MainMode::getInstance()->getSocialImageURL());
			}
		}
		else
		{
			SocialShare::post(mSocialPost, MainMode::getInstance()->getSocialURL(), MainMode::getInstance()->getSocialImage(), MainMode::getInstance()->getSocialImageURL());
		}
	}

	if (object == mReplayButton && eventType == Button::EVENT_CLICK)
	{
		mGame->init();
	}

	if (object == mExitButton && eventType == Button::EVENT_CLICK)
	{
#ifdef LAB_TEST_VERSION
		exit(0);
#endif

		if (MainMode::getInstance()->isMovisensXSMode())
        {
		    Base::requestExitToOS();
        }

        MainMode::getInstance()->exitGame();
		StackedWindow::clearStack();   
		MainMode::getInstance()->changeWindow(GameSelectWindow::create());
	}
}
