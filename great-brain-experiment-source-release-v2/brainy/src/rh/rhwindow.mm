#include "rhwindow.h"
#include "rhgame.h"
#include "MainMode.h"
#include "easyxml.h"
#include "TextManager.h"



Reference<RHHappinessWindow> RHHappinessWindow::create(WeakReference<Entity> parent, float hapinessStart)
{
    Reference<RHHappinessWindow> b(new RHHappinessWindow(Vec2(0, 0), Vec2(640, 960), 5, parent));
    b->init(b);
    b->setup(hapinessStart);
    return b;
}

RHHappinessWindow::~RHHappinessWindow()
{
	if (mButton.isValid())
	{
		EntityManager::getInstance()->remove(mButton.lock());
	}

	if (mSlider.isValid())
	{
		EntityManager::getInstance()->remove(mSlider.lock());
	}
}

void RHHappinessWindow::setup(float hapinessStart)
{
	mSlider = Slider::create(Vec2(30, 500), Vec2(580, 256), 0.0f, 1.0f, 0.01f, 6, mThis);
	mSlider.lock()->setHandleTexture(Texture::getRes(RSC("shandle")));
	mSlider.lock()->setSliderTexture(Texture::getRes(RSC("slider")));
	mSlider.lock()->setValue(hapinessStart);

	mButton = Button::create(Vec2(320 - (192/2), 700), Vec2(192, 64), 7, Texture::getRes(RSC("button192")), mThis);
	mButton.lock()->setText(TextManager::getInstance()->getText("rhcontinue"));
	mButton.lock()->setTextSize(0.6f);
	mButton.lock()->setTextColour(32, 64, 32);
	mButton.lock()->setAlwaysUpdate(true);
	mButton.lock()->setAlwaysRender(true);

	TransitionWindow::setup();
}


bool RHHappinessWindow::update()
{

	return TransitionWindow::update();
}

void RHHappinessWindow::render()
{
	char str[256];

	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("clipboard"))->draw(wp.x, wp.y);

    strcpy(str, TextManager::getInstance()->getText("rhhowhappy"));

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 350, 640, str, 255, 0.5f, Font::ALIGN_CENTRE, 32, 64, 32);	


	Font::getRes(RSC("kidprint"))->draw(wp.x + 30 + 40, wp.y + 590, 640, TextManager::getInstance()->getText("rhveryunhappy"), 255, 0.5f, Font::ALIGN_LEFT, 32, 64, 32);	

	Font::getRes(RSC("kidprint"))->draw(wp.x + 610 - 40, wp.y + 590, 640, TextManager::getInstance()->getText("rhveryhappy"), 255, 0.5f, Font::ALIGN_RIGHT, 32, 64, 32);	
}

void RHHappinessWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (eventType == EVENT_CLICK)
	{
		triggerEvent(EVENT_TYPE_FINISHED, NULL);
		transitionOut();
	}
	else
	{
		mParent.lock()->onEvent(object, classType, eventType, eventData);
	}
}




Reference<Spinner> Spinner::create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent)
{
    Reference<Spinner> b(new Spinner(pos - size / 2.0f, size, z, parent));
    b->init(b);
    b->setup();
    return b;
}

Spinner::~Spinner()
{

}

void Spinner::setup()
{
	mValueLeft = 0;
	mValueRight = 0;
	mSpinnerMiddle = mPos + mSize / 2.0f;

	mAngle = 0;
	mVelocity = 0;
	mSpinning = false;
	mValueEmpty = false;
	mSpinFinish = false;
	mBounceScale = 0;
	mDirectionRight = true;

	Window::setup();

	setSelectable(true);
	setAlwaysUpdate(true);
	setAlwaysRender(true);

}

void Spinner::setValues(int left, int right)
{
	mValueLeft = left;
	mValueRight = right;
}

bool Spinner::getDirection()
{
	return mDirectionRight;
}

bool Spinner::update()
{
	if ((getSelectedObject() == mThis) || (mSpinning))
	{
		if (ABS(mVelocity) > 0.001f)
		{
			SampleManager::setVolume(mSound, 1.0f - CLAMP(ABS(mVelocity) * 1.0f, 0.0f, 0.5f));
		}
		else
		{
			SampleManager::setVolume(mSound, 0.0f);
		}

		SampleManager::setPlaybackRate(mSound, 0.4f + CLAMP((ABS(mVelocity) * 0.9f), 0.0f, 0.3f));
	}

	if (getSelectedObject() == mThis)
	{
		Vec2 touch = Vec2(Base::getTouchX(), Base::getTouchY());

		Vec2 offs = touch - (getWorldPos() + mSize / 2.0f);
    
        if (Base::isTouchDown())
        {
            float ang = atan2(offs.y, offs.x) + (PI / 2.0f);

            float diffAng = ang;
            
            if (fabsf(mAngle - ang) > PI)
            {
                if (diffAng < mAngle)
                {
                    diffAng += 2.0f * PI;
                }
                else
                {
                    diffAng -= 2.0f * PI;
                }
            }
            
/*            if (ang - mAngle > PI)
            {
                diffAng -= 2.0f + PI;
            }*/

            mVelocity = (mVelocity / 2.0f) + ((diffAng - mAngle) / 2.0f);

            mAngle = ang;
        }
        else
        {
            mVelocity = (mVelocity / 2.0f);
        }

		if (Base::isTouchReleased() && (!mSpinning))
		{
			deselect();

			// Is the spinner below the speed threshold?
#ifdef LAB_TEST_VERSION
			// On the lab test version, no speed threshold is used (because it's harder to drag with a mouse)
			if (false)
#else
			if (ABS(mVelocity) < 0.025f)
#endif
			{
				// Then don't start a spin
				mVelocity = 0;
				SampleManager::stop(mSound);
			}
			else
			{
				// Start the spin

				if (mVelocity < 0)
				{
					mVelocity = -1.0f;
					mDirectionRight = false;
				}
				else
				{
					mVelocity = 1.0f;
					mDirectionRight = true;
				}

				mAngle = ((float) (rand() % 50) / 50.0f) * (2.0f * PI);
#ifdef LAB_TEST_VERSION
				mSpinVarianceTimer.setPeriod(1.0f);	// Random time between 0 and 2 seconds.
#else
				mSpinVarianceTimer.setPeriod(0.2f + ((rand() % 100) / 50.0f));	// Random time between 0 and 2 seconds.
#endif
				mSpinVarianceTimer.restart();
                
               // debugPrintf("Variance: %fs\n", mSpinVarianceTimer.getPeriod());

				triggerEvent(EVENT_SPIN, NULL);

				mSpinning = true;
			}
		}
	}
	else
	{
		if (mSpinning)
		{
			if (mSpinVarianceTimer.isExpired())
			{
				mVelocity *= 0.968f;
			}

			mAngle += mVelocity;

			if (fabsf(mVelocity) < 0.001f)
			{
				mVelocity = 0.0f;
				triggerEvent(EVENT_SPIN_FINISH, NULL);
				mSpinning = false;
				mSpinFinish = true;
				SampleManager::stop(mSound);
			}
		}
	}

    if ((getSelectedObject() != mThis) && (!mSpinning) && (!mSpinFinish))
	{
		if (mAngle > PI)
		{
			mAngle += ((2 * PI) - mAngle) * 0.5f;
		}
		else
		{
			mAngle *= 0.5f;
		}
	}

	return true;
}

void Spinner::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mThis) && (eventType == Button::EVENT_SELECT))
	{
		mSound = Sample::getRes(RSC("ratchet"))->play(1.0f, 1.0f, true, true);
	}
	else
	{
		if (getParent().isValid())
		{
			getParent().lock()->onEvent(mThis, getClassType(), eventType, NULL);
		}
	}
}

Spinner::eSide Spinner::getCurrentSide()
{
	float turns = (int) (mAngle / (2.0f * PI));
	float wholeAngle = turns * 2.0f * PI;

	float singleTurn = mAngle - wholeAngle;

	if (singleTurn < 0)
	{
		singleTurn += 2.0f * PI;
	}
	
	if ((singleTurn > 0) && (singleTurn < PI))
	{
		return SIDE_RIGHT;
	}
	else
	{
		return SIDE_LEFT;
	}
}

float Spinner::getAngle()
{
	float turns = (int) (mAngle / (2.0f * PI));
	float wholeAngle = turns * 2.0f * PI;

	float singleTurn = mAngle - wholeAngle;

	if (singleTurn < 0)
	{
		singleTurn += 2.0f * PI;
	}

	return singleTurn;
}

void Spinner::prizeText(char* str, int amount, bool gain)
{
	if (amount == -999)
	{
		strcpy(str, "");
	}
	else if (amount == 0)
	{
		sprintf(str, "%s\n%d", (gain? TextManager::getInstance()->getText("rhgain"): TextManager::getInstance()->getText("rhlose")), ABS(amount) );
	}
	else
	{
		sprintf(str, "%s\n%d", ((amount > 0)? TextManager::getInstance()->getText("rhgain"): TextManager::getInstance()->getText("rhlose")), ABS(amount) );
	}
}

void Spinner::setValueEmpty(bool en)
{
	mValueEmpty = en;
}

void Spinner::render()
{

	char left[32];
	char right[32];

	Spinner::prizeText(left, mValueLeft, true);
	Spinner::prizeText(right, mValueRight, false);

	Vec2 wp = getWorldPos();

	int side = getCurrentSide();

	if (!mSpinFinish)
	{
		Font::getRes(RSC("kidprint"))->draw(wp.x + mSize.x / 2 - mSize.x / 4 - 10, wp.y + mSize.y / 2, 300, left, side == SIDE_LEFT? 255: 128, 0.42f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 0, 0, 0);
		Font::getRes(RSC("kidprint"))->draw(wp.x + mSize.x / 2 + mSize.x / 4 + 10 - 4, wp.y + mSize.y / 2, 300, right, side == SIDE_RIGHT? 255: 128, 0.42f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 0, 0, 0);
	}

	Vec2 parentPos = mParent.lock()->getPos();

	glPushMatrix();
	glTranslatef(parentPos.x + mSpinnerMiddle.x, parentPos.y + mSpinnerMiddle.y, 0);
	glRotatef(mAngle / (2.0f * PI) * 360.0f, 0.0f, 0.0f, 1.0f);
	glTranslatef(-parentPos.x - mSpinnerMiddle.x, -parentPos.y - mSpinnerMiddle.y, 0);
	


	Vec2 middle(128, 138);

	Texture::getRes(RSC("spinner"))->draw(parentPos.x + mSpinnerMiddle.x - middle.x, parentPos.y + mSpinnerMiddle.y - middle.y, 255, 1.0f, 255, 255, 255);
	
	glPopMatrix();


	if (mSpinFinish)
	{
		mBounceScale += (0.3f - mBounceScale) * 0.2f;

		if (side == SIDE_LEFT)
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + mSize.x / 2 - mSize.x / 4, wp.y + mSize.y / 2, 300, left, 255, 0.42f + mBounceScale, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 32, 96, 32);
		}

		if (side == SIDE_RIGHT)
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + mSize.x / 2 + mSize.x / 4 - 4, wp.y + mSize.y / 2, 300, right, 255, 0.42f + mBounceScale, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 96, 32, 32);
		}
	}
}


Reference<RHGameWindow> RHGameWindow::create()
{
    Reference<RHGameWindow> b(new RHGameWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

RHGameWindow::~RHGameWindow()
{
}

void RHGameWindow::setup()
{
	//RHGame::getInstance()->getGameScoring().createLevel();

	mRewardButton = Button::create(Vec2(483 - 128, 481 - 128), Vec2(256, 256), 4, NULL, mThis);
	mRewardButton.lock()->setTextColour(0, 0, 0);
	mRewardButton.lock()->setTextSize(0.42f);

	mSpinner = Spinner::create(Vec2(162, 481), Vec2(256, 256), 4, mThis);

	mTransferScore = 0;

	mFlashSection = SECTION_NONE;

	setAlwaysUpdate(true);
	setAlwaysRender(true);

	GameWindow::setup();	
}

void RHGameWindow::startFlashing()
{
	mFlashTimer.setPeriod(1.0f);
	mFlashTimer.setRepeat(true);
	mFlashTimer.setHandler(this);
	mFlashTimer.restart();
}

void RHGameWindow::stopFlashing()
{
	mFlashTimer.stop();
	mFlashSection = SECTION_NONE;
}

void RHGameWindow::timerExpired(Timer* timer, int category, void* data)
{
	if (mFlashSection == SECTION_RISK)
	{
		mFlashSection = SECTION_REWARD;
	}
	else
	{
		mFlashSection = SECTION_RISK;
	}
}

void RHGameWindow::setRHState(eRHState rhState)
{
	switch (rhState)
	{
		case RH_STATE_INPUT:
		{
			WeakReference<BounceImage> be = BounceImage::create(Vec2(320, 70), Vec2(256, 256), TextManager::getInstance()->getText("rhplayprompt"), 3.0f, 5, mThis);
			be.lock()->setTextColour(255, 255, 255);
			be.lock()->setScale(0.7f);

			startFlashing();
			break;
		}

		case RH_STATE_SPINNING:
		{
			RHGame::getInstance()->getGameScoring().setDescisionTime(mRHStateTimer.getElapsed());
			mSpinner.lock()->setInteractive(false);
			mRewardButton.lock()->setInteractive(false);
			setScreenFade(SECTION_REWARD);
			stopFlashing();
			mFlashSection = SECTION_RISK;
			break;
		}

		case RH_STATE_SPINNER_RESULT:
		{
			RHGame::getInstance()->getGameScoring().setSpinnerStats(mRHStateTimer.getElapsed(), 
				mSpinner.lock()->getAngle(), mSpinner.lock()->getDirection());

			mSpinner.lock()->setInteractive(false);
			mSpinner.lock()->setValueEmpty(true);
			mRewardButton.lock()->setInteractive(false);

			if (mSpinner.lock()->getCurrentSide() == Spinner::SIDE_RIGHT)
			{
				BounceImage::create(Vec2(320, 220), Vec2(256, 256), Texture::getRes(RSC("cross")), 1.0f, 5, mThis);
				Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);
				RHGame::getInstance()->getGameScoring().setTrialResult(RHGameScoring::RESULT_SPINNER_LOSE);
			}
			else
			{
				BounceImage::create(Vec2(320, 220), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.0f, 5, mThis);
				Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);
				RHGame::getInstance()->getGameScoring().setTrialResult(RHGameScoring::RESULT_SPINNER_WIN);
			}
			break;
		}

		case RH_STATE_REWARD_RESULT:
		{
			stopFlashing();
			mFlashSection = SECTION_REWARD;

			RHGame::getInstance()->getGameScoring().setDescisionTime(mRHStateTimer.getElapsed());
			setScreenFade(SECTION_RISK);
			mSpinner.lock()->setInteractive(false);
			mRewardButton.lock()->setInteractive(false);
			RHGame::getInstance()->getGameScoring().setTrialResult(RHGameScoring::RESULT_REWARD_TAKEN);
			//BounceImage::create(Vec2(320, 480), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.0f, 5, mThis);
			//Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);
			break;
		}

		case RH_STATE_TRIAL_FINISH:
		{
			break;
		}

		case RH_STATE_SHOW_WINDOW:
		{
			RHHappinessWindow::create(mThis, mTrial->happyStartValue);	
			break;
		}

		case RH_STATE_GAME_FINISHED:
		{
			if (RHGame::getInstance()->getGameScoring().isLastTrial())
			{
				BounceImage::create(Vec2(320, 100), Vec2(256, 256), TextManager::getInstance()->getText("rhgamefinished"), 2.0f, 9, mThis);
			}

			break;
		}
	}

	mRHState = rhState;
	mRHStateTimer.restart();
}

void RHGameWindow::setTrial(RHGameScoring::Trial& trial)
{
	mTrial = &trial;

	char text[32];
	Spinner::prizeText(text, trial.rewardAmount, true);
	mRewardButton.lock()->setText(text);

	mSpinner.lock()->setValues(mTrial->riskWinAmount, mTrial->riskLoseAmount);

	if (mTrial->happyAskBefore)
	{
		setRHState(RH_STATE_SHOW_WINDOW);
	}
	else
	{
		setRHState(RH_STATE_INPUT);
	}
}

void RHGameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mSpinner) && (eventType == Spinner::EVENT_SPIN))
	{
		setRHState(RH_STATE_SPINNING);
	}

	if ((object == mSpinner) && (eventType == Spinner::EVENT_SPIN_FINISH))
	{
      //  debugPrintf("Spin time: %fs\n", mRHStateTimer.getElapsed());
		setRHState(RH_STATE_SPINNER_RESULT);
	}

	if ((object == mRewardButton) && (eventType == Button::EVENT_CLICK))
	{
		setRHState(RH_STATE_REWARD_RESULT);
	}

	if ((object.lock()->getType() == RHHappinessWindow::getClassType())
		&& (eventType == RHHappinessWindow::EVENT_TYPE_FINISHED))
	{
		WeakReference<RHHappinessWindow> win = (WeakReference<RHHappinessWindow>) (object);
		RHGame::getInstance()->getGameScoring().setHappyAskResult(win.lock()->getHappiness(), mRHStateTimer.getElapsed());

		if (mTrial->happyAskAfter)
		{
			if (RHGame::getInstance()->getGameScoring().isLastTrial())
			{
				setRHState(RH_STATE_GAME_FINISHED);
			}
			else
			{
				RHGame::getInstance()->trialFinished();
			}
		}
		else
		{
			setRHState(RH_STATE_INPUT);
		}
	}

	GameWindow::onEvent(object, classType, eventType, eventData);
}

void RHGameWindow::setScreenFade(eSection section)
{
	mFadeSection = section;
	mFadeTimer.restart();
}

bool RHGameWindow::update()
{
	switch (mRHState)
	{
		case RH_STATE_SPINNER_RESULT:
		{
			int amount = mSpinner.lock()->getCurrentSide() == Spinner::SIDE_RIGHT? mTrial->riskLoseAmount: mTrial->riskWinAmount;

			if (mTransferScore == amount)
			{
				setRHState(RH_STATE_TRIAL_FINISH);
			}
			else
			{
				static int ping = 0;
				ping++;

				if (amount > 0) 
				{
					mTransferScore += 1;
					RHGame::getInstance()->getGameScoring().addScore(1);
					if ((ping % 2) == 0)
					{
						Sample::getRes(RSC("money"))->play(0.2f, 1.0f);
					}
				}
				else
				{
					mTransferScore -= 1;
					RHGame::getInstance()->getGameScoring().addScore(-1);
					if ((ping % 2) == 0)
					{
						Sample::getRes(RSC("money"))->play(0.2f, 0.5f);
					}
				}
		
				if (mSpinner.lock()->getCurrentSide() == Spinner::SIDE_LEFT)
				{
					mSpinner.lock()->setValues(mTrial->riskWinAmount/* - mTransferScore*/, -999);
				}
				else
				{
					mSpinner.lock()->setValues(-999, mTrial->riskLoseAmount /*- mTransferScore*/);
				}
			}

		
			break;
		}

		case RH_STATE_REWARD_RESULT:
		{
			int amount = mTrial->rewardAmount;

			if (mTransferScore == amount)
			{
				setRHState(RH_STATE_TRIAL_FINISH);
			}
			else
			{
				static int ping = 0;
				ping++;

				if (amount > 0) 
				{
					mTransferScore += 1;
					RHGame::getInstance()->getGameScoring().addScore(1);
					if ((ping % 2) == 0)
					{
						Sample::getRes(RSC("money"))->play(0.1f, 1.0f);
					}
				}
				else
				{
					mTransferScore -= 1;
					RHGame::getInstance()->getGameScoring().addScore(-1);
					if ((ping % 2) == 0)
					{
						Sample::getRes(RSC("money"))->play(0.1f, 0.5f);
					}
				}
		
				int val = mTrial->rewardAmount - mTransferScore;
			}
			break;
		}

		case RH_STATE_TRIAL_FINISH:
		{
			if (mRHStateTimer.getElapsed() > 1.0f)
			{
				if (mTrial->happyAskAfter)
				{
					setRHState(RH_STATE_SHOW_WINDOW);
				}
				else
				{
					RHGame::getInstance()->trialFinished();
					setRHState(RH_STATE_NONE);
				}
			}
			break;
		}


		case RH_STATE_GAME_FINISHED:
		{
			if (RHGame::getInstance()->getGameScoring().isLastTrial() && mRHStateTimer.getElapsed() > 2.5f)
			{
				RHGame::getInstance()->trialFinished();
				setRHState(RH_STATE_NONE);
			}
			break;
		}
	}

	return TransitionWindow::update();
}

void RHGameWindow::onPause()
{

}

void RHGameWindow::onUnpause()
{

}

void RHGameWindow::exitGame(bool defaultBehaviour)
{
#ifdef LAB_TEST_VERSION
	RHGame::getInstance()->endGame();
#else
	GameWindow::exitGame(defaultBehaviour);
#endif
}

void RHGameWindow::render()
{
	Vec2 wp = getWorldPos();

//	glClear(GL_COLOR_BUFFER_BIT);

	switch (mFlashSection)
	{
		default:
		{
			Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
			break;
		}

		case SECTION_RISK:
		{
			Texture::getRes(RSC("bgleft"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
			break;
		}

		case SECTION_REWARD:
		{
			Texture::getRes(RSC("bgright"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());
			break;
		}
	}

	Font::getRes(RSC("kidprint"))->draw(wp.x + 496, wp.y + 752, 300, TextManager::getInstance()->getText("rhscore"), 255, 0.65f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 139/2, 118/2, 72/2);
	
	char str[32];
	sprintf(str, "%d", RHGame::getInstance()->getGameScoring().getScore());
	Font::getRes(RSC("kidprint"))->draw(wp.x + 496, wp.y + 802, 300, str, 255, 0.95f, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, 139/2, 118/2, 72/2);
}

