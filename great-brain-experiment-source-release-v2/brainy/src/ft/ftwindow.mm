#include "ftwindow.h"
#include "ftgame.h"
#include "mainmode.h"
#include "easyxml.h"
#include "gameoverwindow.h"
#include "particleeffects.h"
#include "TextManager.h"

Reference<Fruit> Fruit::create(Vec2 pos, Vec2 size, float height, float time, int z, WeakReference<Entity> parent)
{
    Reference<Fruit> b(new Fruit(pos, size, z, parent));
    b->init(b);
    b->setup(height, time);
    return b;
}

Fruit::~Fruit()
{

}

void Fruit::setup(float height, float time)
{
	int fruit = rand() % 2;

	mGoBad = false;

	char name[32];
	sprintf(name, "fruit%d", fruit + 1);
	mFruitTexture = Texture::getRes(RSC(name));

	sprintf(name, "fruit%db", fruit + 1);
	mBadFruitTexture = Texture::getRes(RSC(name)); 

	sprintf(name, "fruit%di", fruit + 1);
	mInformedFruitTexture = Texture::getRes(RSC(name)); 

	sprintf(name, "fruit%ds", fruit + 1);
	mSplatTexture = Texture::getRes(RSC(name)); 

	sprintf(name, "fruit%dbs", fruit + 1);
	mBadSplatTexture = Texture::getRes(RSC(name)); 

	mStartPos = mPos;

	mAngle = ((rand() % 10) - 5) * 0.05f;
	mRotationSpeed = ((rand() % 10) - 5) * 0.002f;

//	mFallTimer.restart();
	mFallTimer.setPeriod(time);
	mFallTimer.stop();
	mFallTimer.clearExpired();

	mGoBadTimer.stop();
	mGoBadTimer.clearExpired();

	mHeight = height;

	mInformed = false;
	mGoneBad = false;

	mScale = 0.0f;
	mScaleMom = 0.1f;

	Window::setup();	
}

void Fruit::drop()
{
	mFallTimer.restart();
}

void Fruit::explode()
{
	DebrisParticle::createExplosion(getPos().x + getSize().x / 2,
		getPos().y + getSize().y / 2, 6, mGoneBad? mBadSplatTexture: mSplatTexture );
}

bool Fruit::update()
{
	mPos = mStartPos + ( Vec2(0, mHeight) * (mFallTimer.getElapsed() / mFallTimer.getPeriod()) );
	mScaleMom += (1.0f - mScale) * 0.2f;
	mScaleMom *= 0.8f;
	mScale += mScaleMom;

	if (mFallTimer.getState() == Timer::STATE_RUNNING)
	{
		mAngle += mRotationSpeed;
	}

	if (mFallTimer.isExpired())
	{
		EntitySearch search(FTGameWindow::getClassType());

		if (search.isMore())
		{
			WeakReference<FTGameWindow> window = search.getNext();
			window.lock()->setFruitLost(mThis);
		}
	}

	if (mFallTimer.isExpired())
	{
		explode();
	}


	return !mFallTimer.isExpired();
}

void Fruit::render()
{
	Vec2 wp = getWorldPos();

	Vec2 pos = Vec2(wp.x + mFruitTexture->getScaledWidth() / 2.0f, wp.y + mFruitTexture->getScaledHeight() / 2.0f);

	glPushMatrix();
	glTranslatef(pos.x, pos.y, 0);

	glScalef(mScale, mScale, 1.0f);
	glRotatef(mAngle / (2.0f * PI) * 360.0f, 0.0f, 0.0f, 1.0f);
	glTranslatef(-pos.x, -pos.y, 0);
	
	Vec2 middle(22, 144);

	if (mGoBad && ((mFallTimer.getElapsed() * 1000.0f) > mGoBadDelay))
	{
		if (mGoBadTimer.getState() == Timer::STATE_STOPPED)
		{
			mGoBadTimer.restart();
			Sample::getRes(RSC("gobad"))->play(1.0f, 1.0f);
			mGoneBad = true;
		}

		float fxPos = mGoBadTimer.getElapsed() / 0.2f;


		if (fxPos < 1.0f)
		{
			float w = mBadFruitTexture->getScaledWidth();
			float h = mBadFruitTexture->getScaledHeight();
			int alpha = (int) (255.0f - (fxPos * 255.0f));
			mBadFruitTexture->draw(wp.x - 0.25f * fxPos * w, wp.y - 0.25f * fxPos * h, alpha, 1.0f + (0.5f * fxPos), alpha, alpha, alpha);
		}

		mBadFruitTexture->draw(mPos.x, wp.y);
	}
	else
	{
		if (!mInformed)
		{
			mFruitTexture->draw(wp.x, wp.y);
		}
		else
		{
			mInformedFruitTexture->draw(wp.x, wp.y);
		}
	}

	glPopMatrix();
}






Reference<FTGameWindow> FTGameWindow::create()
{
    Reference<FTGameWindow> b(new FTGameWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

FTGameWindow::~FTGameWindow()
{
	ParticleManager::getInstance()->clearAll();
}

void FTGameWindow::setup()
{
	FTGame::getInstance()->getGameScoring().createLevel();

	mInformedGoBadDelay = 350;
	mUninformedGoBadDelay = 350;
	mTouchTime = 650;
	mInputWindow = 150;
	mInformedHintShown = false;

	mTreeTop = Button::create(Vec2(0, 0), Vec2(0, 0), 4, Texture::getRes(RSC("treetop")), mThis);
	mTreeTop.lock()->setAlwaysRender(true);
	mTreeTop.lock()->setAlwaysUpdate(true);

	setFTState(FT_STATE_GET_READY);

	mTreeTimer.restart();

	GameWindow::setup();	
}

void FTGameWindow::setFTState(eFTState ftState)
{
	switch (ftState)
	{
		case FT_STATE_GET_READY:
		{
			BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("ftgetready"), 1.0f, 5, mThis);
			break;
		}


		case FT_STATE_WAITING:
		{
			FTGame::getInstance()->getGameScoring().setGoBadDelay(mTrial.informed? mInformedGoBadDelay: mUninformedGoBadDelay);
			createFruit();
			break;
		}

		case FT_STATE_TRIAL_FINISH:
		{
			if (mTrial.stop)
			{
				if (mTrial.informed)
				{
					mInformedGoBadDelay += mSuccess? -50: 50;

					if (mInformedGoBadDelay > FT_MAX_DELAY)
					{
						mInformedGoBadDelay = FT_MAX_DELAY;
					}
				}
				else
				{
					mUninformedGoBadDelay += mSuccess? -50: 50;

					if (mUninformedGoBadDelay > FT_MAX_DELAY)
					{
						mUninformedGoBadDelay = FT_MAX_DELAY;
					}
				}


				debugPrintf("Current delay time: informed: %d uninformed: %d\n", (int) mInformedGoBadDelay, (int) mUninformedGoBadDelay);
			}
			break;
		}

		case FT_STATE_LEVEL_FINISH:
		{
			BounceImage::create(Vec2(320, 400), Vec2(256, 256), TextManager::getInstance()->getText("ftgamefinished"), 2.0f, 5, mThis);
			break;
		}
	}

	mFTState = ftState;
	mFTStateTimer.restart();
}

void FTGameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	GameWindow::onEvent(object, classType, eventType, eventData);
}

void FTGameWindow::createFruit()
{
    if (mFruit[0].isValid())
    {
        EntityManager::getInstance()->remove(mFruit[0].lock());
    }

    if (mFruit[1].isValid())
    {
        EntityManager::getInstance()->remove(mFruit[1].lock());
    }

//    if (!mTrial.right)
    {
        mFruit[0] = Fruit::create(Vec2(100, 170), Vec2(128, 128), 600.0f, 1.4f, 3, mThis);
//        mFruit[1].reset();
    }
//    else
    {
 //       mFruit[0].reset();
        mFruit[1] = Fruit::create(Vec2(625 - 150 - 64, 170), Vec2(128, 128), 600.0f, 1.4f, 3, mThis);
    }

	Sample::getRes(RSC("boing"))->play(1.0f, 1.0f);

	if (mTrial.informed)
	{
		mFruit[mTrial.right? 1: 0].lock()->setInformed();
		Sample::getRes(RSC("inform"))->play(1.0f, 1.0f);
	}

	if (mTrial.stop)
	{
		mFruit[mTrial.right? 1: 0].lock()->setGoBadDelay(mTouchTime - (mTrial.informed? mInformedGoBadDelay: mUninformedGoBadDelay));
	}

}

void FTGameWindow::dropFruit()
{
	mHandPos = 170 + (mTouchTime / 1400.0f) * 500.0f;
	mElapsedTime = 0;

	if (mFruit[0].isValid() && !mTrial.right)
	{
        mFruit[0].lock()->drop();
    }

    if (mFruit[1].isValid() && mTrial.right)
    {
        mFruit[1].lock()->drop();
    }

	Sample::getRes(RSC("snap"))->play(1.0f, 1.0f);
}

void FTGameWindow::onPause()
{
	mFTStateTimer.pause();

	EntitySearch search(Fruit::getClassType());

	while (search.isMore())
	{
		WeakReference<Fruit> fruit = (WeakReference<Fruit>) search.getNext();
		
		fruit.lock()->pause();
	}
}

void FTGameWindow::onUnpause()
{
	mFTStateTimer.resume();

	EntitySearch search(Fruit::getClassType());

	while (search.isMore())
	{
		WeakReference<Fruit> fruit = (WeakReference<Fruit>) search.getNext();
		
		if (fruit.isValid())
		{
			fruit.lock()->unPause();
		}
	}	
}

void FTGameWindow::readInputs()
{
	bool leftKey = false;
	bool rightKey = false;
#ifdef __SDL__
	leftKey |= Base::getKeyPressed(SDLK_LEFT);
	rightKey |= Base::getKeyPressed(SDLK_RIGHT);
#endif

    for (int r = 0; r < Base::getTouchCount(); r++)
    {
        Base::TouchInfo* touch = &Base::getTouches()[r];

        if ((touch->stage == Base::TOUCH_STAGE_PRESSED) && (touch->pos.y > 65) && (!isPaused()))
        {
            if (touch->pos.x < 320)
            {
                if (!mTrial.right)
                {
                    leftKey = true;
                }
            }
            else
            {
                if (mTrial.right)
                {
                    rightKey = true;
                }
            }
        }
        
    }
    
    
	bool timingCorrect = false;
	float time;

	if (!mTrial.right && mFruit[0].isValid())
	{
		time = mFruit[0].lock()->getTimeElapsed();
	}
	else if (mTrial.right && mFruit[1].isValid())
	{
		time = mFruit[1].lock()->getTimeElapsed();
	}
	else
	{
		// No fruits, no need to continue
		return;
	}


	
	mElapsedTime = time;
    
    bool tooSoon = false;

	if ((time > mTouchTime - mInputWindow) && (time <= mTouchTime + mInputWindow))
	{
		timingCorrect = true;
	}
    else
    {
        tooSoon = time <= mTouchTime - mInputWindow;
    }

	if (leftKey && !mTrial.right)
	{
		FTGame::getInstance()->getGameScoring().setKeyTime(false, time);
	}

	if (rightKey && mTrial.right)
	{
		FTGame::getInstance()->getGameScoring().setKeyTime(true, time);
	}

	if (leftKey && timingCorrect && mFruit[0].isValid())
	{
		if (mTrial.stop && !mTrial.right)
		{
            if (mFTState == FT_STATE_DROPPING)
            {
                BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("ftdonttouch"), 1.0f, 5, mThis);
            }

			setTrialFailed();
		}

		mFruit[0].lock()->explode();
		EntityManager::getInstance()->remove(mFruit[0].lock());
		Sample::getRes(RSC("hit"))->play(1.0f, 1.0f);
	}	
	if (rightKey && timingCorrect && mFruit[1].isValid())
	{
		if (mTrial.stop && mTrial.right)
		{
            if (mFTState == FT_STATE_DROPPING)
            {
                BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("ftdonttouch"), 1.0f, 5, mThis);
            }
            
			setTrialFailed();
		}

		mFruit[1].lock()->explode();
		EntityManager::getInstance()->remove(mFruit[1].lock());
		Sample::getRes(RSC("hit"))->play(1.0f, 1.0f);
	}
    if ((leftKey || rightKey) && !timingCorrect)
    {
        if (mFTState == FT_STATE_DROPPING)
        {
            if (tooSoon)
            {
                BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("fttoosoon"), 1.0f, 5, mThis);
            }
            else
            {
                BounceImage::create(Vec2(320, 300), Vec2(256, 256), TextManager::getInstance()->getText("fttoolate"), 1.0f, 5, mThis);
            }
        }

        setTrialFailed();
    }
}

void FTGameWindow::setFruitLost(WeakReference<Fruit> fruit)
{
	// Not a drop trial, so you were meant to catch both fruits - fail
	if (!mTrial.stop)
	{
        if (mFTState == FT_STATE_DROPPING)
        {
            BounceImage::create(Vec2(320, 340), Vec2(256, 256), TextManager::getInstance()->getText("ftinside"), 1.0f, 5, mThis);
        }

		Sample::getRes(RSC("ground"))->play(1.0f, 1.0f);
		setTrialFailed();
	}

	// A stop trial where you were meant to catch the left fruit, you dropped it, so fail
	if (mTrial.stop && mTrial.right && fruit == mFruit[0])
	{
        if (mFTState == FT_STATE_DROPPING)
        {
            BounceImage::create(Vec2(320, 340), Vec2(256, 256), TextManager::getInstance()->getText("ftinside"), 1.0f, 5, mThis);
        }

		Sample::getRes(RSC("ground"))->play(1.0f, 1.0f);
		setTrialFailed();
    }

	// A stop trial where you were meant to catch the right fruit, you dropped it, so fail
	if (mTrial.stop && !mTrial.right && fruit == mFruit[1])
	{
        if (mFTState == FT_STATE_DROPPING)
        {
            BounceImage::create(Vec2(320, 340), Vec2(256, 256), TextManager::getInstance()->getText("ftinside"), 1.0f, 5, mThis);
        }

		Sample::getRes(RSC("ground"))->play(1.0f, 1.0f);
		setTrialFailed();
	}
}

void FTGameWindow::setTrialFailed()
{
	if (mFTState == FT_STATE_DROPPING)
	{
		debugPrintf("Trial failed!\n");
		mSuccess = false;
		setFTState(FT_STATE_TRIAL_FINISH);
		BounceImage::create(Vec2(320, 200), Vec2(256, 256), Texture::getRes(RSC("cross")), 1.0f, 5, mThis);
		Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);
	}
}

void FTGameWindow::setTrialSucceeded()
{
	if (mFTState == FT_STATE_DROPPING)
	{
		debugPrintf("Trial succeeded!\n");
		mSuccess = true;
		setFTState(FT_STATE_TRIAL_FINISH);

		if (mTrial.stop)
		{
			FTGame::getInstance()->getGameScoring().setTrialResult(true, mTrial.informed? mInformedGoBadDelay: mUninformedGoBadDelay);
			//debugPrintf("Time: %d\n", (int) mGoBadDelay);
		}
		else
		{
			FTGame::getInstance()->getGameScoring().setTrialResult(true, mElapsedTime - mTouchTime);
			debugPrintf("Time: %d\n", (int) (mElapsedTime - mTouchTime));
		}

		BounceImage::create(Vec2(320, 200), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.0f, 5, mThis);
		Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);
	}
}


bool FTGameWindow::update()
{
//	mTreeTop.lock()->setPos(Vec2(0, 0) + Vec2(sinf(mTreeTimer.getElapsed() * 0.5f) * 10.0f, 0));

	switch (mFTState)
	{
		case FT_STATE_GET_READY:
		{
			if (mFTStateTimer.getElapsed() > 1.0f)
			{
				mTrial = FTGame::getInstance()->getGameScoring().getNextTrial();


				setFTState(FT_STATE_WAITING);
			}
			break;
		}

		case FT_STATE_WAITING:
		{
			if (mTrial.informed && !mInformedHintShown)
			{
				BounceImage::create(Vec2(320, 450), Vec2(256, 256), TextManager::getInstance()->getText("ftonlyside"), 4.0f, 5, mThis);
				mHintTimer.setPeriod(4);
				mHintTimer.restart();
				mInformedHintShown = true;
			}

			if (mHintTimer.isExpired() && mFTStateTimer.getElapsed() > mTrial.delay / 1000.0f)
			{
				dropFruit();
				setFTState(FT_STATE_DROPPING);
			}
			
			break;
		}

		case FT_STATE_DROPPING:
		{
			readInputs();

			// Once both fruits are gone, we've won, since all failure cases are handled elsewhere
			if ((!mFruit[0].isValid() && !mTrial.right) || ((!mFruit[1].isValid()) && mTrial.right))
			{
				setTrialSucceeded();
			}


			break;
		}


		case FT_STATE_TRIAL_FINISH:
		{
			if (mFTStateTimer.getElapsed() > 1.0f)
			{
				if (FTGame::getInstance()->getGameScoring().isGameFinished())
				{
					setFTState(FT_STATE_LEVEL_FINISH);
				}
				else
				{
					mTrial = FTGame::getInstance()->getGameScoring().getNextTrial();
					setFTState(FT_STATE_WAITING);
				}
			}
			break;
		}
		
		case FT_STATE_LEVEL_FINISH:
		{
			if (mFTStateTimer.getElapsed() > 2.5f)
			{
				FTGame::getInstance()->getGameScoring().finishGame();
				WeakReference<GameOverWindow> go = GameOverWindow::create();
				float score = FTGame::getInstance()->getGameScoring().getScore();
				go.lock()->setGame(FTGame::getInstance());
				go.lock()->setScore(score, GameOverWindow::SCORE_DISPLAY_INT);
				char str[256];
				sprintf(str, TextManager::getInstance()->getText("ftsocial"),
					(int) score);

				go.lock()->setSocialPost(str);
				MainMode::getInstance()->changeWindow(go);

				setFTState(FT_STATE_NONE);
			}

			break;
		}
	}

	return TransitionWindow::update();
}

void FTGameWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
//	Texture::getRes(RSC("test"))->draw(0, mHandPos);
//	Texture::getRes(RSC("treetop"))->draw(0, 0);
}

