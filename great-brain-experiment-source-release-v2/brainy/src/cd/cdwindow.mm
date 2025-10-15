#include "cdwindow.h"
#include "cdgame.h"
#include "mainmode.h"
#include "easyxml.h"
#include <algorithm>
#include "gameoverwindow.h"
#include "scorecounter.h"
#include "system/textmanager.h"
#import "../../../engine/src/system/TextManager.h"

Reference<CDLevelIntro> CDLevelIntro::create(CDGameScoring::Trial& trial)
{
    Reference<CDLevelIntro> b(new CDLevelIntro(Vec2(0, 0), Vec2(640, 960), 5, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup(trial);
    return b;
}

CDLevelIntro::~CDLevelIntro()
{

}

void CDLevelIntro::setup(CDGameScoring::Trial& trial)
{
	mTrial = &trial;
	TransitionWindow::setup();
	
	mButton = Button::create(Vec2(320 - (192/2), 860), Vec2(192, 64), 7, Texture::getRes(RSC("button192")), mThis);
	mButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mButton.lock()->setTextSize(0.6f);
	mButton.lock()->setTextColour(32, 64, 32);
	mButton.lock()->setAlwaysUpdate(true);
	mButton.lock()->setAlwaysRender(true);
}


bool CDLevelIntro::update()
{

	return TransitionWindow::update();
}

void CDLevelIntro::render()
{
	char str[512];
	char title[256];

	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - 88);

	Texture::getRes(RSC("clipboard"))->draw(wp.x, wp.y);
	
	Texture* example = NULL;

	switch (mTrial->trialType)
	{
		case CDGameScoring::TR_HIGH_CARD:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel1"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule1"));

			if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("bigcard-de"));
            }
            else
            {
                example = Texture::getRes(RSC("bigcard"));
            }
			break;
		}

		case CDGameScoring::TR_TOTAL_HIGH:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel2"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule2"));

            if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("bigadd-de"));
            }
            else
            {
                example = Texture::getRes(RSC("bigadd"));
            }
			break;
		}

		case CDGameScoring::TR_PRODUCT_HIGH:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel3"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule3"));

            if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("bigmult-de"));
            }
            else
            {
                example = Texture::getRes(RSC("bigmult"));
            }
			break;
		}

		case CDGameScoring::TR_LOW_CARD:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel1"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule4"));

            if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("smlcard-de"));
            }
            else
            {
                example = Texture::getRes(RSC("smlcard"));
            }
			break;
		}

		case CDGameScoring::TR_TOTAL_LOW:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel2"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule5"));

            if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("smladd-de"));
            }
            else
            {
                example = Texture::getRes(RSC("smladd"));
            }
			break;
		}

		case CDGameScoring::TR_PRODUCT_LOW:
		{
			sprintf(title, "%s", TextManager::getInstance()->getText("cdlevel3"));
			sprintf(str, "%s", TextManager::getInstance()->getText("cdrule6"));


            if (TextManager::getInstance()->getCurrentLanguage() == TextManager::langDe)
            {
                example = Texture::getRes(RSC("smlmult-de"));
            }
            else
            {
                example = Texture::getRes(RSC("smlmult"));
            }
			break;
		}
	}

	//Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 200, 640 - 120, title, 255, 0.8f, Font::ALIGN_CENTRE, 32, 64, 32);	
	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 195, 450, str, 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);	

	if (example)
	{
		example->draw(wp.x + 320 - example->getScaledWidth() / 2.0f, wp.y + 255);
	}
}


void CDLevelIntro::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mButton) && (eventType == EVENT_CLICK))
	{
		MainMode::getInstance()->changeWindow(CDGameWindow::create(*mTrial));
	}
}




Reference<CDCard> CDCard::create(Vec2 pos, CDGameScoring::Card cardInfo, WeakReference<Entity> parent)
{
	Reference<CDCard> b(new CDCard(pos, Vec2(218, 305), 4, parent));
	b->init(b);
	b->setup(cardInfo);
	return b;
}

void CDCard::setup(CDGameScoring::Card card)
{
	mCard = card;

	setAlwaysUpdate(true);
	setAlwaysRender(true);

	mPointsDisplay = 0;

	char img[32];
	sprintf(img, "card-%c%d", CDGameScoring::SUIT_CHAR[card.suit], card.number);
	mCardFront = Texture::getRes(RSC(img));

	mFaceUp = false;

	Button::setup(Texture::getRes(RSC("cardback")));

	mPointsDisplay = ScoreCounter::create(getSize() / 2 - Vec2(96/2, 96/2), Vec2(96, 96), getZOrder() + 2, mThis);
	mPointsDisplay->setScore(123);
	mPointsDisplay->setImage(Texture::getRes(RSC("coin")));
}

void CDCard::turnFront()
{
	setTexture(mCardFront);
	mFaceUp = true;
	Sample::getRes(RSC("flip"))->play();
	mCardFlipTimer.setPeriod(0.15f);
	mCardFlipTimer.restart();
}

void CDCard::setGreyed(bool greyed)
{
	mGreyed = greyed;
}

void CDCard::setPointsDisplay(int points)
{
	mPointsDisplay->setScore(points);
	mPointsDisplay->setVisible(points != 0);
}

void CDCard::drawCard(Texture* tex, float scale)
{
	Vec2 wp = getWorldPos();
	tex->draw(wp.x + ((1.0f - scale) * getSize().x / 2), wp.y, scale * getSize().x, getSize().y, 0.0f, 0.0f, tex->getScaledWidth(), tex->getScaledHeight(),
			255, 1.0f, 255, 255, 255);
}

void CDCard::render()
{
	Vec2 wp = getWorldPos();

	int a = mGreyed? 64: 255;

	if (mCardFlipTimer.getState() == Timer::STATE_RUNNING)
	{
		float pos = mCardFlipTimer.getElapsed() / mCardFlipTimer.getPeriod();

//			void draw(float x, float y, float width, float height, float s1 = 0.0f, float t1 = 0.0f, float s2 = 1.0f,
//			float t2 = 1.0f, int alpha = 255, float scale = 1.0f, int red = 255, int green = 255, int blue = 255);
		if (pos < 0.5f)
		{
			float scale = 1.0f - (pos * 2.0f);
			Texture* tex = Texture::getRes(RSC("cardback"));
			drawCard(tex, scale);
		}
		else
		{
			float scale = ((pos - 0.5f) * 2.0f);
			Texture* tex = mTexture;
			drawCard(tex, scale);
		}
	}
	else
	{
		mTexture->draw(wp.x, wp.y, a, 1.0f, a, a, a);
	}
//
	if (isInteractive() && mPointsDisplay->getScore() == 0)
	{
		Texture* coin = Texture::getRes(RSC("coin"));
		coin->draw(wp.x + getSize().x / 2 - coin->getScaledWidth() / 2, wp.y + getSize().y / 2 - coin->getScaledHeight() / 2);
		Font::getRes(RSC("kidprint"))->draw(wp.x + getSize().x / 2, wp.y + getSize().y / 2 - 
			Font::getRes(RSC("kidprint"))->getStringHeight(TextManager::getInstance()->getText("cdfree"))*0.35f/2, 150, TextManager::getInstance()->getText("cdfree"), 255, 0.35f, Font::ALIGN_CENTRE, 0, 0, 0);
	}

	// TODO: Coin icon?

/*	char str[256];
	if (mPointsDisplay != 0)
	{
		sprintf(str, "%d", mPointsDisplay);
		Font::getRes(RSC("kidprint"))->draw(wp.x + getSize().x / 2, wp.y + 60, 150, str, 255, 1.0f, Font::ALIGN_CENTRE, 0, 0, 0);
	}*/
}

const Vec2 CARD_LOCATION[4] = {Vec2(48, 165), Vec2(270, 165), Vec2(48, 615), Vec2(270, 615)};
const Vec2 ROW_COUNTER_LOCATION[2] = {Vec2(510, 165 + 100), Vec2(510, 615 + 100)};
const Vec2 ROW_SELECT_LOCATION[2] = {Vec2(48 - 10, 165 - 8), Vec2(48 - 10, 615 - 8)};
const int CARD_TURN_COST[4] = {0, 10, 15, 20};
const int CARD_WIN_POINTS = 60;
const int CARD_LOSE_POINTS = -50;


Reference<CDGameWindow> CDGameWindow::create(CDGameScoring::Trial& trial)
{
    Reference<CDGameWindow> b(new CDGameWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup(trial);
    return b;
}

CDGameWindow::~CDGameWindow()
{
}

void CDGameWindow::setup(CDGameScoring::Trial& trial)
{
	mTrial = trial;
	mCardsTurned = 0;

	for (int r = 0; r < 4; r++)
	{
		mCard[r] = CDCard::create(CARD_LOCATION[r], mTrial.card[r], mThis);
	}

	mRoundWinnings = ScoreCounter::create(Vec2(320 - 60 + 100, 520), Vec2(96, 96), 7, mThis);
	mRoundWinnings->setScore(CARD_WIN_POINTS);
	mRoundWinnings->setSound(NULL);
	mRoundWinnings->setColour(32, 32, 23);
	mRoundWinnings->setImage(Texture::getRes(RSC("coin")));
	mRoundWinnings->setSecondImage(Texture::getRes(RSC("tick")), Vec2(16, -40));
	mRoundWinnings->setVisible(false);

	mRoundLosings = ScoreCounter::create(Vec2(320 - 60 - 100 - 96, 520), Vec2(96, 96), 7, mThis);
	mRoundLosings->setScore(CARD_LOSE_POINTS);
	mRoundLosings->setSound(NULL);
	mRoundLosings->setColour(32, 32, 23);
	mRoundLosings->setImage(Texture::getRes(RSC("coin")));
	mRoundLosings->setSecondImage(Texture::getRes(RSC("cross")), Vec2(16, -40));
	mRoundLosings->setVisible(false);

	mPlayerScore = ScoreCounter::create(Vec2(320 + 170, -10), Vec2(96, 96), 4, mThis);
	mPlayerScore->setScore(CDGame::getInstance()->getGameScoring().getScore());
	mPlayerScore->setColour(32, 32, 23);
	mPlayerScore->setImage(Texture::getRes(RSC("coin")));

	mGuessButton = Button::create(Vec2(320 - 192/2 - 60, 480), Vec2(192, 128), 
		getZOrder() + 1, Texture::getRes(RSC("button128")), mThis);
	mGuessButton->setText(TextManager::getInstance()->getText("cdmakeaguess"));
	mGuessButton->setTextSize(0.5f);
	mGuessButton->setTextColour(TEXT_RED, TEXT_GREEN, TEXT_BLUE);
	mGuessButton->setVisible(false);
    mGuessButton->setInteractive(false);

	mRowButton[0] = Button::create(CARD_LOCATION[0], Vec2(450, 330), 5, NULL, mThis);
	mRowButton[1] = Button::create(CARD_LOCATION[2], Vec2(450, 330), 5, NULL, mThis);
	mRowButton[0]->setClickThrough(true);
	mRowButton[1]->setClickThrough(true);

	for (int r = 0; r < 2; r++)
	{
		mRowCounter[r] = ScoreCounter::create(ROW_COUNTER_LOCATION[r], Vec2(96, 94), 6, mThis);
		mRowCounter[r]->setVisible(false);
		mRowCounter[r]->setSound(NULL);
		mRowCounter[r]->setImage(Texture::getRes(RSC("rowcrc")));
		mRowCounter[r]->setImageColour(32, 32, 192);
		mRowCounter[r]->setColour(CDGameWindow::TEXT_RED, CDGameWindow::TEXT_GREEN, CDGameWindow::TEXT_BLUE);
	}

	for (int r = 0; r < 4; r++)
	{
		mCard[r]->setGreyed(false);
		mCard[r]->setInteractive(false);
		mCard[r]->setPointsDisplay(0);
	}

	if (CDGame::getInstance()->getGameScoring().isFirstTrial())
	{
		setCDState(CD_STATE_INTRO);
	}
	else
	{
		setCDState(CD_STATE_SELECT);
	}

	mSelectedRow = -1;

	GameWindow::setup();	
}


void CDGameWindow::setCDState(eCDState cdState)
{
	switch (cdState)
	{
		case CD_STATE_INTRO:
		{	
			mInstructions = BounceImage::create(Vec2(270, 110), Vec2(900, 256), TextManager::getInstance()->getText("cdpicturecards"), 2.0f, TEXT_RED, TEXT_GREEN, TEXT_BLUE, 9, mThis);
			mInstructions->setScale(0.70f);
			break;
		}

		case CD_STATE_SELECT:
		{

			if (mCardsTurned != 0)
			{
				if (mCardsTurned == 1)
				{
					mInstructions = BounceImage::create(Vec2(270, 110), Vec2(900, 256), TextManager::getInstance()->getText("cdturnthecards"), -1.0f, TEXT_RED, TEXT_GREEN, TEXT_BLUE, 9, mThis);
					mInstructions->setScale(0.70f);
				}
				else
				{
					mInstructions = BounceImage::create(Vec2(270, 110), Vec2(900, 256), TextManager::getInstance()->getText("cdturnacard"), -1.0f, TEXT_RED, TEXT_GREEN, TEXT_BLUE, 9, mThis);
					mInstructions->setScale(0.70f);
				}

				mGuessButton->setInteractive(true);
				mGuessButton->setVisible(true);
				mRoundWinnings->setVisible(true);
				mRoundLosings->setVisible(true);
			}
			else
			{
				mInstructions = BounceImage::create(Vec2(270, 110), Vec2(900, 256), TextManager::getInstance()->getText("cdturnoverthecard"), -1.0f, TEXT_RED, TEXT_GREEN, TEXT_BLUE, 9, mThis);
				mInstructions->setScale(0.70f);
			}


			setupTurnCardState();		
			break;
		}

		case CD_STATE_MAKE_GUESS:
		{
			const char* message;

			switch (mTrial.trialType)
			{
				case CDGameScoring::TR_PRODUCT_HIGH:
				{
                    message = TextManager::getInstance()->getText("cdwhichbigmult");
					break;
				}

				case CDGameScoring::TR_TOTAL_HIGH:
				{
                    message = TextManager::getInstance()->getText("cdwhichbigadd");
					break;
				}

				case CDGameScoring::TR_HIGH_CARD:
				{
                    message = TextManager::getInstance()->getText("cdwhichbig");
					break;
				}

				case CDGameScoring::TR_PRODUCT_LOW:
				{
                    message = TextManager::getInstance()->getText("cdwhichsmallmult");
					break;
				}

				case CDGameScoring::TR_TOTAL_LOW:
				{
                    message = TextManager::getInstance()->getText("cdwhichsmalladd");
					break;
				}

				case CDGameScoring::TR_LOW_CARD:
				{
                    message = TextManager::getInstance()->getText("cdwhichsmall");
					break;
				}

				default:
				{
					ASSERT(0);
					break;
				}
			}

			mInstructions->dismiss();

			mInstructions = BounceImage::create(Vec2(270, 110), Vec2(256, 256), message, -1.0f, 255, 255, 255, 9, mThis);
			mInstructions->setScale(0.55f);

			for (int r = 0; r < 4; r++)
			{
				mCard[r]->setGreyed(false);
				mCard[r]->setInteractive(false);
				mCard[r]->setPointsDisplay(0);
			}

			mGuessButton->setVisible(false);
			mGuessButton->setInteractive(false);

			mRowButton[0]->setClickThrough(false);
			mRowButton[1]->setClickThrough(false);
				
			break;
		}

		case CD_STATE_TURN_CARD:
		{
			mGuessButton->setInteractive(false);
			mInstructions->dismiss();
			break;
		}

		case CD_STATE_REVEAL_CARDS:
		{
			mRowButton[0]->setClickThrough(true);
			mRowButton[1]->setClickThrough(true);
			mInstructions->dismiss();
			mRevealTimer.setPeriod(0.2f);
			mRevealTimer.setRepeat(true);
			mRevealTimer.restart();
			mRevealTimer.setHandler(this);
			break;
		}		

		case CD_STATE_COUNT_RESULT:
		{
			startCountResult();
			break;
		}

		case CD_STATE_TRIAL_RESULT:
		{

			// Highlight the row counter that won/lost the round
			if (CDGame::getInstance()->getGameScoring().getWinningRow() == 1)
			{
				mRowCounter[0]->setImageColour(192, 32, 32);
				mRowCounter[1]->setImageColour(32, 192, 32);
			}
			else
			{
				mRowCounter[1]->setImageColour(192, 32, 32);
				mRowCounter[0]->setImageColour(32, 192, 32);
			}

			if (CDGame::getInstance()->getGameScoring().getWinningRow() == mSelectedRow)
			{
				BounceImage::create(Vec2(275, 550), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.5f, 9, mThis);
				Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);

				// Give the player their points
				int points = mRoundWinnings->getScore();
				mPlayerScore->addPoints(points);
				CDGame::getInstance()->getGameScoring().addScore(points);
				mRoundWinnings->moveTo(mPlayerScore->getPos(), 0.5f);

				// Get rid of the losing score
				EntityManager::getInstance()->remove(mRoundLosings);

				CDGame::getInstance()->getGameScoring().setTrialResult(true);
			}
			else
			{
				BounceImage::create(Vec2(260, 550), Vec2(256, 256), Texture::getRes(RSC("cross")), 1.5f, 9, mThis);
				Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);

				// Give the player their (lost) points
				int points = mRoundLosings->getScore();
				mPlayerScore->addPoints(points);
				CDGame::getInstance()->getGameScoring().addScore(points);
				mRoundLosings->moveTo(mPlayerScore->getPos(), 0.5f);

				// Get rid of the winnings score
				EntityManager::getInstance()->remove(mRoundWinnings);

				CDGame::getInstance()->getGameScoring().setTrialResult(false);
			}

			break;
		}

		case CD_STATE_GAME_FINISHED:
		{
			BounceImage::create(Vec2(270, 110), Vec2(256, 256), TextManager::getInstance()->getText("cdgamecompleted"), 1.5f, TEXT_RED, TEXT_GREEN, TEXT_BLUE, 9, mThis);
			break;
		}
	}

	mCDState = cdState;
	mCDStateTimer.restart();
}

void CDGameWindow::startCountResult()
{
	mRowCounter[0]->setVisible(true);
	mRowCounter[0]->setScore(0);
	mRowCounter[0]->addPoints(CDGame::getInstance()->getGameScoring().getRowResult(mTrial, 0));

	mRowCounter[1]->setVisible(true);
	mRowCounter[1]->setScore(0);
	mRowCounter[1]->addPoints(CDGame::getInstance()->getGameScoring().getRowResult(mTrial, 1));
}

void CDGameWindow::setupTurnCardState()
{
	int points = -CARD_TURN_COST[mCardsTurned];

	for (int r = 0; r < 4; r++)
	{
		mCard[r]->setGreyed(!mCard[r]->isFaceUp());
		mCard[r]->setInteractive(false);
		mCard[r]->setPointsDisplay(0);
	}

	if (mCardsTurned <= 1)
	{
		// The first two cards that are turned over is forced.
		// After that, they can turn over any card.

		bool found = false;
		
		do
		{
			int card = rand() % 4;

			if (!mCard[card]->isFaceUp())
			{
				mCard[card]->setGreyed(false);
				mCard[card]->setInteractive(true);
				mCard[card]->setPointsDisplay(points);

				if (mCardsTurned == 1)
				{
					CDGame::getInstance()->getGameScoring().setSecondCard(card);
				}

				found = true;
			}
		}
		while (!found);
	}
	else
	{
		for (int r = 0; r < 4; r++)
		{
			if (!mCard[r]->isFaceUp())
			{
				mCard[r]->setGreyed(false);
				mCard[r]->setInteractive(true);
				mCard[r]->setPointsDisplay(points);
			}
		}
	}
}

void CDGameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mGuessButton) && (eventType == Button::EVENT_CLICK))
	{
		CDGame::getInstance()->getGameScoring().setGuessTime(mCDStateTimer.getElapsed());
		setCDState(CD_STATE_MAKE_GUESS);
	}

	if ( (eventType == Button::EVENT_CLICK) && ((mRowButton[0] == object) || (object == mRowButton[1])) )
	{
		mSelectedRow = (object == mRowButton[0])? 0: 1;
		Sample::getRes(RSC("choose"))->play();
		mSelectTimer.setPeriod(0.25f);
		mSelectTimer.restart();
		CDGame::getInstance()->getGameScoring().setDecisionTime(mCDStateTimer.getElapsed());
		setCDState(CD_STATE_REVEAL_CARDS);
	}

	if (eventType == Button::EVENT_CLICK)
	{
		bool cardClicked = false;

		for (int r = 0; r < 4; r++)
		{
			if (object == mCard[r])
			{
				cardClicked = true;
				mCard[r]->turnFront();

/*				if (mCard[r]->getCardData().number == 1)
				{
					// Display a reminder that aces are low
					Reference<BounceImage> bi = BounceImage::create(Vec2(270, 110), Vec2(900, 256), "Aces are always worth 1", 1.5, 0, 0, 0, 9, mThis);
					bi->setScale(0.70f);
				}*/

				mCardsTurned++;
				mPlayerScore->addPoints(mCard[r]->getPointsDisplay());
				CDGame::getInstance()->getGameScoring().addScore(mCard[r]->getPointsDisplay());
				mCard[r]->getScoreCounter()->moveTo(mPlayerScore->getPos(), 0.4f);
				CDGame::getInstance()->getGameScoring().addCardTurned(r, mCDStateTimer.getElapsed());
				setCDState(CD_STATE_TURN_CARD);
			}
		}

		if (cardClicked)
		{
			for (int r = 0; r < 4; r++)
			{
				mCard[r]->setInteractive(false);

				if (object != mCard[r])
				{
					mCard[r]->setPointsDisplay(0);
				}
			}
		}
	}

	GameWindow::onEvent(object, classType, eventType, eventData);
}

void CDGameWindow::onPause()
{
	mCDStateTimer.pause();
}

void CDGameWindow::onUnpause()
{
	mCDStateTimer.resume();
}

void CDGameWindow::timerExpired(Timer* timer, int category, void* data)
{
	if ((mCDState == CD_STATE_REVEAL_CARDS) && (timer == &mRevealTimer))
	{
		for (int r = 0; r < 4; r++)
		{
			if (!mCard[r]->isFaceUp())
			{
				mCard[r]->turnFront();
				break;
			}
		}
	}
}


bool CDGameWindow::update()
{
	switch (mCDState)
	{
		case CD_STATE_INTRO:
		{
			if (mCDStateTimer.getElapsed() > 2.5f)
			{
				setCDState(CD_STATE_SELECT);
			}
			break;
		}

		case CD_STATE_TURN_CARD:
		{
			if (mCDStateTimer.getElapsed() > 1.5f)
			{
				if (mCardsTurned < 4)
				{
					setCDState(CD_STATE_SELECT);
				}
				else
				{
					setCDState(CD_STATE_MAKE_GUESS);
				}
			}
			break;
		}

		case CD_STATE_REVEAL_CARDS:
		{
			if (mCDStateTimer.getElapsed() > 1.5f)
			{
				setCDState(CD_STATE_COUNT_RESULT);
			}

			break;
		}

		case CD_STATE_COUNT_RESULT:
		{
			if (mCDStateTimer.getElapsed() > 1.0f)
			{
				setCDState(CD_STATE_TRIAL_RESULT);
			}

			break;
		}

		case CD_STATE_TRIAL_RESULT:
		{
			if ( (mCDStateTimer.getElapsed() > 2.5f) && (!mPlayerScore->isChanging()) )
			{
				if (CDGame::getInstance()->getGameScoring().isGameFinished())
				{
					setCDState(CD_STATE_GAME_FINISHED);
				}
				else
				{
					CDGame::getInstance()->finishTrial();
					setCDState(CD_STATE_NONE);
				}
			}

			break;
		}

		case CD_STATE_GAME_FINISHED:
		{
			if (mCDStateTimer.getElapsed() > 1.5f)
			{
				CDGame::getInstance()->finishTrial();
				setCDState(CD_STATE_NONE);
			}

			break;
		}
	}

	return TransitionWindow::update();
}

void CDGameWindow::render()
{
	Vec2 wp = getWorldPos();
	Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - 88);
	

//	    void draw(int x, int y, int width, const char* string, int alpha = 255, float scale = 1.0f, u32 align = ALIGN_LEFT, int red = 255, int green = 255, int blue = 255, TexturePage* texturePage = NULL, int* texPageLookup = NULL, u16* wrappedText = NULL);

	Font::getRes(RSC("kidprint"))->draw(wp.x + 480, wp.y + 15, 200, TextManager::getInstance()->getText("cdscore"), 255, 0.7f, Font::ALIGN_RIGHT, TEXT_RED, TEXT_GREEN, TEXT_BLUE);

	const char* message;

	switch (mTrial.trialType)
	{
		case CDGameScoring::TR_PRODUCT_HIGH:
		case CDGameScoring::TR_PRODUCT_LOW:
		{
			message = TextManager::getInstance()->getText("cdmultiply");
			break;
		}

		case CDGameScoring::TR_TOTAL_HIGH:
		case CDGameScoring::TR_TOTAL_LOW:
		{
            message = TextManager::getInstance()->getText("cdadd");
			break;
		}

		case CDGameScoring::TR_HIGH_CARD:
		{
            message = TextManager::getInstance()->getText("cdbiggest");
			break;
		}

		case CDGameScoring::TR_LOW_CARD:
		{
            message = TextManager::getInstance()->getText("cdsmallest");
			break;
		}

		default:
		{
			ASSERT(0);
			break;
		}
	}

	if (mRowCounter[0]->isVisible())
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + mRowCounter[0]->getPos().x + 5 + mRowCounter[0]->getSize().x / 2,
			wp.y + mRowCounter[0]->getPos().y - 70, 200, message, 255, 0.43f, Font::ALIGN_CENTRE, TEXT_RED, TEXT_GREEN, TEXT_BLUE);

		Font::getRes(RSC("kidprint"))->draw(wp.x + mRowCounter[1]->getPos().x + 5 + mRowCounter[1]->getSize().x / 2,
			wp.y + mRowCounter[1]->getPos().y - 70, 200, message, 255, 0.43f, Font::ALIGN_CENTRE, TEXT_RED, TEXT_GREEN, TEXT_BLUE);
	}

	if (mCDState == CD_STATE_MAKE_GUESS)
	{
		Texture::getRes(RSC("selectmask"))->draw(wp.x, wp.y - 88);
	}

	if (mSelectedRow != -1)
	{
		Texture::getRes(RSC("rowsel"))->draw(wp.x + ROW_SELECT_LOCATION[mSelectedRow].x, wp.y + ROW_SELECT_LOCATION[mSelectedRow].y);

		if (mSelectTimer.getState() == Timer::STATE_RUNNING)
		{
			Texture* rowSel = Texture::getRes(RSC("rowsel"));

			int alpha = 255 - (mSelectTimer.getElapsed() / mSelectTimer.getPeriod()) * 255;

			float scale = 1.0f + (mSelectTimer.getElapsed() / mSelectTimer.getPeriod() * 0.15f);
			
			Vec2 offset = Vec2(rowSel->getScaledWidth(), rowSel->getScaledHeight()) * (scale - 1.0f) / 2;

			Texture::getRes(RSC("rowsel"))->draw(wp.x + ROW_SELECT_LOCATION[mSelectedRow].x - offset.x, wp.y + ROW_SELECT_LOCATION[mSelectedRow].y - offset.y, alpha, scale, alpha, alpha, alpha);
		}

		Texture::getRes(RSC("rowsel"))->draw(wp.x + ROW_SELECT_LOCATION[mSelectedRow].x, wp.y + ROW_SELECT_LOCATION[mSelectedRow].y);
	}
}

