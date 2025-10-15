#include "ccwindow.h"
#include "ccgame.h"
#include "mainmode.h"
#include "easyxml.h"
#include <algorithm>
#include "gameoverwindow.h"
#include "vertexbuffer.h"
#include "particleeffects.h"
#include "TextManager.h"

static const float LEFT_COCONUT_X = 0.0f;
static const float LEFT_COCONUT_Y = 2.6f;
static const float LEFT_COCONUT_Z = -15.0f;

static const float RIGHT_COCONUT_X = 3.0f;
static const float RIGHT_COCONUT_Y = 2.6f;
static const float RIGHT_COCONUT_Z = -15.0f;

static const float LEFT_ROBOT_X = 0.0f;
static const float LEFT_ROBOT_Y = 1.7f;
static const float LEFT_ROBOT_Z = -15.0f;

static const int LEFT_DEBRIS_SCREEN_X = 320;
static const int LEFT_DEBRIS_SCREEN_Y = 190;

static const int RIGHT_DEBRIS_SCREEN_X = 447;
static const int RIGHT_DEBRIS_SCREEN_Y = 190;

static const float TOO_SLOW_TIME_OUT = 7.0f;
static const float HURRY_UP_TIME_OUT = 4.0f;


const int Robot::mCoconutOffset[Robot::STATE_MAX] = {0, 20, 0};

Reference<Robot> Robot::create(Vec2 pos, int robotNum, float z, WeakReference<Entity> parent)
{
    Reference<Robot> b(new Robot(pos, Vec2(200, 200), z, parent));
    b->init(b);
    b->setup(robotNum);
    return b;
}

Robot::~Robot()
{

}

void Robot::setup(int robotNum)
{
	mRobotNum = robotNum;

	char str[32];

	sprintf(str, "robot%d-1", robotNum);
	mRobotTex[STATE_NEUTRAL] = Texture::getRes(RSC(str));

	sprintf(str, "robot%d-2", robotNum);
	mRobotTex[STATE_HAPPY] = Texture::getRes(RSC(str));

	sprintf(str, "robot%d-3", robotNum);
	mRobotTex[STATE_ANGRY] = Texture::getRes(RSC(str));
	
	mTimer.setPeriod(0.25f);

	mState = STATE_NEUTRAL;
}

bool Robot::update()
{
	return true;
}

void Robot::setState(Robot::eState state)
{
	mNextState = state;
	mTimer.restart();
}

void Robot::render()
{
	Vec2 wp = getWorldPos();

	if (mTimer.isExpiredThisFrame())
	{
		mState = mNextState;
	}

	if (mTimer.getState() == Timer::STATE_RUNNING)
	{
		int alpha = (int) ((mTimer.getElapsed() / mTimer.getPeriod()) * 255.0f);

		mRobotTex[mState]->draw(wp.x, wp.y, 255 - alpha, 1.0f, 255 - alpha, 255 - alpha, 255 - alpha);
		mRobotTex[mNextState]->draw(wp.x, wp.y, alpha, 1.0f, alpha, alpha, alpha);

		if ((mNextState != STATE_HAPPY) && (mState != STATE_HAPPY))
		{
			Texture::getRes(RSC("coco"))->draw(wp.x + 195, wp.y - 68 + mCoconutOffset[mState], 255 - alpha, 1.0f, 255 - alpha, 255 - alpha, 255 - alpha);
			Texture::getRes(RSC("coco"))->draw(wp.x + 195, wp.y - 68 + mCoconutOffset[mNextState], alpha, 1.0f, alpha, alpha, alpha);
		}
	}
	else
	{
		mRobotTex[mState]->draw(wp.x, wp.y, 255, 1.0f, 255, 255, 255);

		if (mState != STATE_HAPPY)
		{
			Texture::getRes(RSC("coco"))->draw(wp.x + 195, wp.y - 68 + mCoconutOffset[mState]);
		}
	}
}




Timer CurveButton::mFailTimer;

Reference<CurveButton> CurveButton::create(Vec2 pos, int index, int size, WeakReference<Entity> parent)
{
    Reference<CurveButton> b(new CurveButton(pos - Vec2(size/2, size/2), Vec2(size, size), 4, parent));
    b->init(b);
    b->setup(index);
    return b;
}

void CurveButton::setup(int index)
{
	mIndex = index;
	mInputEnable = false;
	setAlwaysUpdate(true);
	setAlwaysRender(true);
	mTimer.restart();
	mAnimTimer.setPeriod(0.2f);
	mState = STATE_NORMAL;
}

bool CurveButton::containsPoint(Vec2 pos)
{
	Vec2 buttonPos = getWorldPos() + Vec2(mSize.x, mSize.y)/2;

	return ((pos - buttonPos).lengthSquared() < (mSize.x / 2) * (mSize.x / 2));
}

bool CurveButton::touchBegan(Vec2 pos)
{
	Vec2 buttonPos = getWorldPos() + Vec2(mSize.x, mSize.y)/2;
	Vec2 touchPos = pos;

	if (containsPoint(touchPos) &&
		(mState != STATE_CORRECT) && (mState != STATE_INCORRECT))
	{
		CCGame::getInstance()->getGameScoring().setButtonTouchRadius(mIndex, (touchPos - buttonPos).length());
		return true;
	}

	return false;
}

bool CurveButton::update()
{
/*	if ((Base::getTouchCount() > 0) && (mInputEnable))
	{
		Base::TouchInfo* touch = Base::getTouches();

		Vec2 buttonPos = getWorldPos() + Vec2(mSize.x, mSize.y)/2;
		Vec2 touchPos = touch->pos;

		if ((touch->stage == Base::TOUCH_STAGE_PRESSED) && 
			containsPoint(touchPos) &&
			(mState != STATE_CORRECT) && (mState != STATE_INCORRECT))
		{
			CCGame::getInstance()->getGameScoring().setButtonTouchRadius(mIndex, (touchPos - buttonPos).length());
			triggerEvent(EVENT_TRIGGERED, (void *) mIndex);
		}
	}*/

	return true;
}

void CurveButton::setCorrect()
{
	mState = STATE_CORRECT;
	mAnimTimer.restart();

	char soundName[32];
	sprintf(soundName, "tone%d", mIndex + 1);
	Sample::getRes(RSC(soundName))->play(1.0f, 1.0f);
}

void CurveButton::setIncorrect()
{
	mState = STATE_INCORRECT;
	mAnimTimer.restart();
}

void CurveButton::startTimer(float time, TimerHandler* handler)
{
	mFailTimer.setPeriod(time);
	mFailTimer.restart();
	mFailTimer.setHandler(handler);
	mFailTimer.setCategory(1);
}

void CurveButton::stopTimer()
{
	mFailTimer.stop();
}

void CurveButton::setNext()
{
	mState = STATE_NEXT;
	mAnimTimer.restart();
}

void CurveButton::render()
{
	Vec2 wp = getWorldPos();
	Texture* ball = Texture::getRes(RSC("swcircle"));

	float scale = 1.0f; 
	float alpha = 255;

	float red = 255, green = 255, blue = 255;

	glPushMatrix();

	switch (mState)
	{
		case STATE_NORMAL:
		{
			scale = 1.0f + (sinf(mTimer.getElapsed() * 3.0f) * 0.02f);
			break;
		}

		case STATE_NEXT:
		{

			glTranslatef(wp.x + mSize.x / 2, wp.y + mSize.y / 2, 0);
			glRotatef(mTimer->getElapsed() * 50.0f, 0.0f, 0.0f, 1.0f);
			glTranslatef(-(wp.x + mSize.x / 2), -(wp.y + mSize.y / 2), 0);

			scale = 1.0f;

			break;
		}

		case STATE_CORRECT:
		{
			alpha = 255 - (mAnimTimer.getElapsed() * (256.0f / mAnimTimer.getPeriod()));
			scale = 1.0f * (1.0f + mAnimTimer.getElapsed() * 10.0f);
			break;
		}

		case STATE_INCORRECT:
		{
			alpha = 255 - (mAnimTimer.getElapsed() * (256.0f / mAnimTimer.getPeriod()));
			scale = 1.0f - mAnimTimer.getElapsed() * 4.0f;
			break;
		}
	
	}

	float offset = (scale - 1.0f) * mSize.x / 2;
	ball->draw(wp.x - offset, wp.y - offset, (int) alpha, getSize().x * scale / ball->getScaledWidth(), (int) (red * alpha) >> 8, (int) (green * alpha) >> 8, (int) (blue * alpha) >> 8);

	if ( ((mState == STATE_NORMAL) || (mState == STATE_NEXT)) )
	{
		float size = 1.0f;
		float time = 0.0f;
		
		if (mFailTimer.getState() == Timer::STATE_RUNNING) 
		{
			size = 1.0f - (mFailTimer.getElapsed() / mFailTimer.getPeriod());
			time = mFailTimer.getElapsed() / mFailTimer.getPeriod();
		}
		
		float offset = (size - 1.0f) * mSize.x / 2;

		Texture* tmCircle = Texture::getRes(RSC("tmcircle"));

//		alpha = (alpha/ 255;


		int timeRed =  +(int) (time * 255.0f);
		int timeGreen = 255 - (int) (time * 255.0f);
		int timeBlue = 0;

		tmCircle->draw(wp.x - offset, wp.y - offset, (int) alpha, getSize().x * size / tmCircle->getScaledWidth(), (int) (timeRed * red * alpha) >> 16, (int) (timeGreen * green * alpha) >> 16, (int) (timeBlue * blue * alpha) >> 16);
	}

	glPopMatrix();
}

CurveButton::~CurveButton()
{
}


Reference<InputCurve> InputCurve::create(Curve* curve, float timeLimit, float pointRadius, WeakReference<Entity> parent)
{
    Reference<InputCurve> b(new InputCurve(Vec2(0, 0), Vec2(0, 0), 2, parent));
    b->init(b);
    b->setup(curve, timeLimit, pointRadius);
    return b;
}

void InputCurve::setup(Curve* curve, float timeLimit, float pointRadius)
{
	mCurve = curve;
	setAlwaysUpdate(true);
	setAlwaysRender(true);
	mTimeLimit = timeLimit;
	mState = STATE_SHOW;
	mNextButton = 0;
	mShowBg = false;
	mAnimTimer.setPeriod(1.0f);
	mAnimTimer.setRepeat(true);
	mAnimTimer.restart();

	showBg();

	for (int r = 0; r < MAX_BUTTONS; r++)
	{
		if (mCurveButton[r].isValid())
		{
			EntityManager::getInstance()->remove(mCurveButton[r].lock());
			mCurveButton[r].reset();
		}
	}

	for (int r = 0; r < mCurve->getNumInputPoints(); r++)
	{
		Vec2 pos = mCurve->getPosition(r) * Vec2(400.0f, 475.0f) + Vec2(320.0f, 400.0f);

		mCurveButton[r] = CurveButton::create(pos, r, pointRadius, mThis);
		mCurveButton[r].lock()->setInputEnable(false);

		CCGame::getInstance()->getGameScoring().addTrialButtonPos(pos);
	}
}

void InputCurve::timerExpired(Timer* timer, int category, void* data)
{
	failedInput();
}

bool InputCurve::update()
{
	if ((mState == STATE_WAITING_FOR_TOUCH) || (mState == STATE_SWIPING))
	{
		if ((Base::getTouchCount() > 0))
		{
			Base::TouchInfo* touch = Base::getTouches();

			if (touch->stage == Base::TOUCH_STAGE_PRESSED)
			{

				Vec2 touchPos = touch->pos;

				bool result = false;
				int index = -1;

				for (int r = 0; r < mCurve->getNumInputPoints(); r++)
				{
					bool btn = mCurveButton[r].lock()->touchBegan(touchPos);;
					result |= btn;

					debugPrintf("Result: %d\n", btn);

					if (btn)
					{
						index = mCurveButton[r].lock()->getIndex();
					}
				}

				debugPrintf("Index: %d\n", index);

				if (result == false)
				{
					failedInput();
				}
				else
				{
					CCGame::getInstance()->getGameScoring().addTrialTouchPos(touchPos);
					triggerEvent(EVENT_BUTTON_PRESSED, NULL);
					onEvent(mCurveButton[index], CurveButton::getClassType(), CurveButton::EVENT_TRIGGERED, (void *) (uint64_t) index);
				}
			}
		}
	}
	
	switch (mState)
	{
		case STATE_WAITING_FOR_TOUCH:
		{
			if (Base::isTouchDown())
			{
				mState = STATE_SWIPING;
				triggerEvent(EVENT_SWIPE_STARTED, NULL);
				CurveButton::startTimer(1.2f, this);
			}
			break;
		}

		case STATE_SWIPING:
		{

			break;
		}
	}

	return true;
}

void InputCurve::render()
{
	Vec2 wp = getWorldPos();

	int maxAlpha = 192;
	int alpha = 0;

	if (mBgTimer.getState() == Timer::STATE_RUNNING)
	{
		if (mShowBg)
		{
			alpha = (int) (mBgTimer.getElapsed() / mBgTimer.getPeriod() * (float) maxAlpha);
		}
		else
		{
			alpha = maxAlpha - (int) (mBgTimer.getElapsed() / mBgTimer.getPeriod() * (float) maxAlpha);
		}

		Texture::getRes(RSC("bgfade"))->draw(wp.x, wp.y - 88, alpha, 1.0f, alpha, alpha, alpha);
	}
	else
	{
		if (mShowBg)
		{
			Texture::getRes(RSC("bgfade"))->draw(wp.x, wp.y - 88, maxAlpha, 1.0f, maxAlpha, maxAlpha, maxAlpha);
		}
	}

	if ((mState != STATE_FAILED) && (mState != STATE_COMPLETE))
	{
		mCurve->draw(Vec2(400.0f, 475.0f), wp + Vec2(320.0f, 400.0f), mAnimTimer.getElapsed() / mAnimTimer.getPeriod());
	}

}

void InputCurve::startInput()
{
	mState = STATE_WAITING_FOR_TOUCH;
	mNextButton = 0;
	mCurveButton[0].lock()->setNext();

	for (int r = 0; r < mCurve->getNumInputPoints(); r++)
	{
		mCurveButton[r].lock()->setInputEnable(true);
	}
}

void InputCurve::showBg()
{
	if (!mShowBg)
	{
		mBgTimer.setPeriod(0.5f);
		mBgTimer.restart();
		mShowBg = true;
	}
}

void InputCurve::removeBg()
{
	if (mShowBg)
	{
		mBgTimer.setPeriod(0.5f);
		mBgTimer.restart();
		mShowBg = false;
	}
}

void InputCurve::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((classType == CurveButton::getClassType()) && (eventType == CurveButton::EVENT_TRIGGERED))
	{
		int index = (int)(size_t) eventData;

		if (index == mNextButton)
		{
			WeakReference<CurveButton> button = (WeakReference<CurveButton>) (object);
			button.lock()->setCorrect();

			if (mNextButton == mCurve->getNumInputPoints() - 1)
			{
				// Last button pressed!  Success!
				mState = STATE_COMPLETE;
				mTimer.stop();
				removeBg();
				CurveButton::stopTimer();
				triggerEvent(EVENT_SWIPE_SUCCEEDED, NULL);
			}
			else
			{
				mNextButton++;
				mTimer.restart();

				mCurveButton[mNextButton].lock()->setNext();
			}
		}
		else
		{
			// Wrong button was pressed
			WeakReference<CurveButton> button = (WeakReference<CurveButton>) (object);
			button.lock()->setIncorrect();
			failedInput();
		}
	}

	Entity::onEvent(object, classType, eventType, eventData);
}

void InputCurve::failedInput()
{
	mState = STATE_FAILED;
	mTimer.stop();
	triggerEvent(EVENT_SWIPE_FAILED, NULL);
	removeBg();
	CurveButton::stopTimer();

	for (int r = 0; r < mCurve->getNumInputPoints(); r++)
	{
		mCurveButton[r].lock()->setInputEnable(false);
		mCurveButton[r].lock()->setIncorrect();
	}
}


InputCurve::~InputCurve()
{
	for (int r = 0; r < MAX_BUTTONS; r++)
	{
		if (mCurveButton[r].isValid())
		{
			EntityManager::getInstance()->remove(mCurveButton[r].lock());
			mCurveButton[r].reset();
		}
	}
}




Curve::Curve()
{

}

Curve::~Curve()
{

}

void Curve::init(float width, int numInputPoints, float angle)
{
	mNumInputPoints = numInputPoints;

	float totalAngle = (angle / 360.0f) * 2.0f * PI;

	float middleX = 0;
	float pixWidth = 1.0f;

	float startY = 0;
	float height = 1;

	float yStep = height / (float) NUM_POINTS;

	Vec2 curve[NUM_POINTS];
	float angleVal[NUM_POINTS];
	float totalDistance = 0;

	for (int r = 0; r < NUM_POINTS; r++)
	{
		float ang = (totalAngle / (float) NUM_POINTS) * (float) r;

		angleVal[r] = ang;
		curve[r] = Vec2((sinf(ang) * width * pixWidth / 2.0f) + middleX, 
			startY + height - (yStep * r) );

		if (r != 0)
		{
			totalDistance += (curve[r] - curve[r-1]).length();
		}
	}

	float* inputAngle = new float[mNumInputPoints + 1];

	float distPerPoint = totalDistance / mNumInputPoints;

	float distance = 0;
	int curInputPoint = 1;

	inputAngle[0] = 0.0f;
	Vec2 prevPoint;

	for (int r = 0; r < NUM_POINTS; r++)
	{
		float ang = (totalAngle / (float) NUM_POINTS) * (float) r;

		curve[r] = Vec2((sinf(ang) * width * pixWidth / 2.0f) + middleX, 
			startY + height - (yStep * r) );
		
		if (r != 0)
		{
			distance += (curve[r] - curve[r-1]).length();
		}

		if (distance >= curInputPoint * distPerPoint)
		{
			inputAngle[curInputPoint] = ang;
			curInputPoint++;
		}
	}


	int pointsPerInput = NUM_POINTS / (mNumInputPoints - 1);

	for (int r = 0; r < NUM_POINTS; r++)
	{
		int inpPoint = r / pointsPerInput;
		float frac = (float) ( r % pointsPerInput ) / (float) (pointsPerInput);

		float ang = inputAngle[inpPoint] + ((inputAngle[inpPoint + 1] - inputAngle[inpPoint]) * frac);

		mPoint[r] = Vec2((sinf(ang) * width * pixWidth / 2.0f) + middleX, 
			startY + height - (yStep * r) );
	}

	delete [] inputAngle;
}

Vec2 Curve::getPosition(float val)
{
	float pointsPerInputPoint = (float) NUM_POINTS / (float) (mNumInputPoints - 1);
	
	int idx = (int) (val * pointsPerInputPoint);

	if (idx >= NUM_POINTS)
	{
		idx = NUM_POINTS - 1;
	}

	return mPoint[idx];
}

void Curve::draw(Vec2 scale, Vec2 offset, float textureOffset)
{
	int verts = ((mNumInputPoints + 8) / 0.15f) * 12;

	VertexBuffer vb(VertexBuffer::POLY_TYPE_TRIANGLES, 
		VertexBuffer::VERTEX_POSITION | VertexBuffer::VERTEX_TEX_COORDS, verts);

	Texture* lineTex = Texture::getRes(RSC("linetex"));

	vb.setTexture(lineTex);
	vb.setBufferColour(1.0f, 1.0f, 1.0f, 1.0f);

	float width = 20;

	float texU1 = 0;
	float texU2 = 1.0f;

	for (float r = 0; r < mNumInputPoints; r+=0.15f)
	{
		Vec2 p1 = getPosition(r) * scale + offset;
		Vec2 p2 = getPosition(r + 0.15f) * scale + offset;
		Vec2 p3 = getPosition(r + 0.30f) * scale + offset;

		Vec2 dir = (p2 - p1);
		dir.normalise();

		Vec2 dir2 = (p3 - p2);
		dir2.normalise();

		Vec2 offs = Vec2(-dir.y, dir.x) * width;
		Vec2 offs2 = Vec2(-dir2.y, dir2.x) * width;

		float texV1 = 1.0f - textureOffset + r * 0.25f;
		float texV2 = 1.0f - textureOffset + (r + 0.2f) * 0.25f;

		// Tri 1
		vb.addPosition(p1 - offs);
		vb.addTexCoords(Vec2(texU1, texV1));

		vb.addPosition(p1 + offs);
		vb.addTexCoords(Vec2(texU2, texV1));

		vb.addPosition(p2 + offs2);
		vb.addTexCoords(Vec2(texU2, texV2));

		vb.nextPrimitive();

		// Tri 2
		vb.addPosition(p1 - offs);
		vb.addTexCoords(Vec2(texU1, texV1));

		vb.addPosition(p2 + offs2);
		vb.addTexCoords(Vec2(texU2, texV2));

		vb.addPosition(p2 - offs2);
		vb.addTexCoords(Vec2(texU1, texV2));

		vb.nextPrimitive();
	}

	vb.render();	
}

void Curve::debugDraw(Vec2 scale, Vec2 offset)
{
	Texture* ball = Texture::getRes(RSC("ball"));

	for (float r = 0; r < mNumInputPoints; r+=0.2f)
	{
		Vec2 p = getPosition(r);

		ball->draw((p.x * scale.x) + offset.x - ball->getScaledWidth() / 4, (p.y * scale.y) + offset.y - ball->getScaledHeight() / 4, 128, 0.5f, 0, 128, 128);	
	}

	for (float r = 0; r < mNumInputPoints; r++)
	{
		Vec2 p = getPosition(r);

//		ball->draw(p.x - ball->getWidth() / 2, p.y - ball->getHeight() / 2, 255, 1.0f, 255, 0, 255);	
	}
}


Reference<Ball> Ball::create(Transform3DView* transform3D, WeakReference<Entity> parent)
{
    Reference<Ball> b(new Ball(Vec2(0, 0), Vec2(0, 0), 7, parent));
    b->init(b);
    b->setup(transform3D);
    return b;
}

void Ball::setup(Transform3DView* transform3D)
{
	mTransform3D = transform3D;
	setAlwaysUpdate(true);
	setAlwaysRender(true);
	mCurve = NULL;
	mLineActive = false;
}


bool Ball::update()
{
	if (!mLineActive)
	{
		if (mTimer.getState() == Timer::STATE_RUNNING)
		{
			Vec2 finalCurvePos = mCurve->getPosition(mCurve->getNumInputPoints() - 1);
		
			float amount = mTimer.getElapsed() / mTimer.getPeriod();

			Vec2 pos = mCurve->getPosition(amount * (mCurve->getNumInputPoints() - 1));
			pos -= finalCurvePos;

			float y = sinf(amount * PI) * 0.4f;

			setPos3D(pos.x * 2.0f + mFinalX, y + mFinalY, (pos.y * 20.0f) + mFinalZ);
			//setPos3D(0, 1.2f, -10);
		}

		if (mTimer.isExpiredThisFrame())
		{
			triggerEvent(EVENT_ARC_FINISHED, NULL);
		}
	}

	if (mLineActive)
	{
		if (mTimer.getState() == Timer::STATE_RUNNING)
		{
			float pos = mTimer.getElapsed() / mTimer.getPeriod();
			mBallX = mStartX + (pos * mVelX);
			mBallY = mStartY + (pos * mVelY);
			mBallZ = mStartZ + (pos * mVelZ);
		}
		else if (mTimer.getState() == Timer::STATE_STOPPED)
		{
			setVisible(false);
		}
	}


	return true;
}

void Ball::setPos3D(float x, float y, float z)
{
	mBallX = x;
	mBallY = y;
	mBallZ = z;
}

void Ball::startArc(Curve* curve, float time, float finalX, float finalY, float finalZ)
{
	mCurve = curve;
	mTimer.setPeriod(time);
	mTimer.restart();
	mTimer.setCategory(1);

	mFinalX = finalX;
	mFinalY = finalY;
	mFinalZ = finalZ;
	
	mLineActive = false;
}

void Ball::startLine(float velX, float velY, float velZ, float time)
{
	mTimer.setPeriod(time);
	mTimer.restart();

	mVelX = velX;
	mVelY = velY;
	mVelZ = velZ;

	mStartX = mBallX;
	mStartY = mBallY;
	mStartZ = mBallZ;

	mLineActive = true;
}

void Ball::render()
{
	float ballX, ballY, ballZ;
	float reflectX, reflectY, reflectZ;
	float shadowX, shadowY, shadowZ;

	ballX = mBallX;
	ballY = mBallY;
	ballZ = mBallZ;

	reflectX = ballX;
	reflectY = 1 - (mBallY - 1);
	reflectZ = ballZ;

	shadowX = ballX;
	shadowY = 1.0f;
	shadowZ = ballZ;

	Vec2 ballPos;
	float ballSize;
	mTransform3D->transformPoint(ballX, ballY, ballZ, 1.0f, ballPos, ballSize);

	Vec2 ballShadowPos;
	float ballShadowSize;
	mTransform3D->transformPoint(shadowX, shadowY, shadowZ, 1.0f, ballShadowPos, ballShadowSize);

	Vec2 ballReflectPos;
	float ballReflectSize;
	mTransform3D->transformPoint(reflectX, reflectY, reflectZ, 1.0f, ballReflectPos, ballReflectSize);

	Texture* ball = Texture::getRes(RSC("ball"));

	ball->draw(ballReflectPos.x - ballReflectSize /2, ballReflectPos.y - ballReflectSize /2, 64, (float) (ballReflectSize / ball->getScaledWidth()), 80, 80, 80);

	Texture* shadow = Texture::getRes(RSC("shadow"));
	float ballShadowScale = ((ballY - 1) / 3.0f);
	ballShadowSize *= 0.5f + ballShadowScale;
	int alpha = (int) (40.0f - (ballShadowScale * 32.0f));

	//	ball->draw(ballShadowPos.x - ballShadowSize / 2, Base::getScreenHeight() - -ballShadowPos.y - ballShadowSize / 2, alpha, 4.0f /*(float) (ballShadowSize / shadow->getWidth())*/, alpha, alpha, alpha);

	//shadow->draw(ballShadowPos.x - ballSize/2, Base::getScreenHeight() - ballShadowPos.y - ballSize / 2, 255, (float) (ballSize / ball->getWidth()), 255, 255, 255);

	ball->draw(ballPos.x - ballSize/2, ballPos.y - ballSize / 2, 255, (float) (ballSize / ball->getScaledWidth()), 255, 255, 255);
}

Ball::~Ball()
{

}




Reference<CCGameWindow> CCGameWindow::create()
{
    Reference<CCGameWindow> b(new CCGameWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

CCGameWindow::~CCGameWindow()
{
}

void CCGameWindow::setup()
{
	CCGame::getInstance()->getGameScoring().createGame();

	mTimer.restart();

	mBall = Ball::create(&m3DView, mThis);
	mBall->setPos3D(0, 0, 0);
	mBall->setVisible(false);

	mBgFade = true;

	mScoreCounter = ScoreCounter::create(Vec2(520, 0), Vec2(96, 96), 9, mThis);
	mScoreCounter->setImage(Texture::getRes(RSC("coin")));
	mScoreCounter->setScore(CCGame::getInstance()->getGameScoring().getScore());
	mScoreCounter->setNegativeAllowed(false);

	mRobot = Robot::create(Vec2(64, 246 - 88), 1, 1, mThis);

	setCCState(CC_STATE_LEVEL_INTRO);

	GameWindow::setup();	
}


void CCGameWindow::setCCState(eCCState ccState)
{
	switch (ccState)
	{
		case CC_STATE_SELECT_DIFFICULTY:
		{
			mBgFade = true;

			mTrial = CCGame::getInstance()->getGameScoring().getNextTrial();

			mRobot.lock()->setState(Robot::STATE_NEUTRAL);

			mPlayThisTrialMessage = BounceImage::create(Vec2(320, 90), Vec2(256, 256), TextManager::getInstance()->getText("ccwillyoutakeshot"), -1.0f, 255, 255, 255, 9, mThis);
			mPlayThisTrialMessage.lock()->setScale(0.7f);
		
			mCurve.init(mTrial.amplitude, mTrial.numPoints, mTrial.angle);
			
			if (mInputCurve.isValid())
			{
				EntityManager::getInstance()->remove(mInputCurve);
			}

			mInputCurve = InputCurve::create(&mCurve, 150.0f, mTrial.pointRadius, mThis);
			
			int offs = -600;

			mYesButton = Button::create(Vec2(320 - 192, 730 + offs), Vec2(192, 192), 
				6, Texture::getRes(RSC("buttonsq")), mThis);
			mYesButton.lock()->setText(TextManager::getInstance()->getText("ccyes"));
			mYesButton.lock()->setTextSize(0.6f);
			mYesButton.lock()->setTextColour(255, 255, 255);
			mYesButton.lock()->setVisible(true);
			mYesButton.lock()->setInteractive(true);

			mNoButton = Button::create(Vec2(320, 730 + offs), Vec2(192, 192), 
				6, Texture::getRes(RSC("buttonsq")), mThis);
			mNoButton.lock()->setText(TextManager::getInstance()->getText("ccno"));
			mNoButton.lock()->setTextSize(0.6f);
			mNoButton.lock()->setTextColour(255, 255, 255);
			mNoButton.lock()->setVisible(true);
			mNoButton.lock()->setInteractive(true);

			mWinCounter = ScoreCounter::create(Vec2(320 - 192, 820 + offs), Vec2(96, 96), 7, mThis);
			mWinCounter.lock()->setImage(Texture::getRes(RSC("coin")));
			mWinCounter.lock()->setScore(mTrial.winScore);
			mWinCounter.lock()->setSecondImage(Texture::getRes(RSC("tick")), Vec2(16, -32));

			mLoseCounter = ScoreCounter::create(Vec2(320 - 192 + 32 + 64, 820 + offs), Vec2(96, 96), 7, mThis);
			mLoseCounter.lock()->setImage(Texture::getRes(RSC("coin")));
			mLoseCounter.lock()->setScore(mTrial.loseScore);
			mLoseCounter.lock()->setSecondImage(Texture::getRes(RSC("cross")), Vec2(16, -32));


			mNoCounter = ScoreCounter::create(Vec2(320 + 96/2, 820 + offs), Vec2(96, 96), 7, mThis);
			mNoCounter.lock()->setImage(Texture::getRes(RSC("coin")));
			mNoCounter.lock()->setScore(mTrial.skipScore);

			break;
		}

		case CC_STATE_LEVEL_INTRO:
		{
			char str[128];
			sprintf(str, TextManager::getInstance()->getText("cclevelx"), CCGame::getInstance()->getGameScoring().getLevel() + 2);
			BounceImage::create(Vec2(320, 400), Vec2(256, 256), str, 1.5f, 9, mThis);
			break;
		}

		case CC_STATE_SWIPE:
		{
			mPrompt = BounceImage::create(Vec2(320, 220), Vec2(256, 256), TextManager::getInstance()->getText("cctakeshot"), 3.5f, 9, mThis);
			mHurried = false;

			EntityManager::getInstance()->remove(mYesButton.lock());
			EntityManager::getInstance()->remove(mNoButton.lock());
			mInputCurve->startInput();
			break;
		}

		case CC_STATE_SUCCEEDED:
		case CC_STATE_FAILED:
		case CC_STATE_PASSED:
		{
			mBgFade = false;

			if (ccState == CC_STATE_SUCCEEDED)
			{
				mBall->setVisible(true);
				mBall->startArc(&mCurve, 0.9f, LEFT_COCONUT_X, LEFT_COCONUT_Y, LEFT_COCONUT_Z);
			}
			else if (ccState == CC_STATE_FAILED)
			{
				mBall->setVisible(true);
				mBall->startArc(&mCurve, 0.9f, LEFT_ROBOT_X, LEFT_ROBOT_Y, LEFT_ROBOT_Z);
			}

			break;
		}

		case CC_STATE_GAME_OVER:
		{
			if (mScoreCounter->getScore() == 0)
			{
				BounceImage::create(Vec2(320, 400), Vec2(256, 256), TextManager::getInstance()->getText("ccgameover"), 2.5f, 9, mThis);
			}
			else
			{
				BounceImage::create(Vec2(320, 400), Vec2(256, 256), TextManager::getInstance()->getText("cccomplete"), 2.5f, 9, mThis);
			}
			break;
		}

	}

	mCCStateTimer.restart();
	mCCState = ccState;
}


void CCGameWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mInputCurve) && (eventType == InputCurve::EVENT_SWIPE_STARTED))
	{
		if (mPrompt.isValid())
		{
			mPrompt.lock()->dismiss();
		}
	}

	if (mCCState == CC_STATE_SELECT_DIFFICULTY)
	{
		if ((object == mYesButton.lock()) && (eventType == Button::EVENT_CLICK))
		{
			EntityManager::getInstance()->remove(mYesButton.lock());
			EntityManager::getInstance()->remove(mNoButton.lock());
			EntityManager::getInstance()->remove(mNoCounter.lock());

			mWinCounter.lock()->moveTo(Vec2(275 - 96/2, 35), false);
			mLoseCounter.lock()->moveTo(Vec2(275 - 96/2 + 96, 35), false);

			mPlayThisTrialMessage.lock()->dismiss();

			setCCState(CC_STATE_SWIPE);
		}

		if ((object == mNoButton.lock()) && (eventType == Button::EVENT_CLICK))
		{
			mNoCounter.lock()->moveTo(mScoreCounter->getPos(), 0.7f);
			mScoreCounter->addPoints(mNoCounter.lock()->getScore());
			CCGame::getInstance()->getGameScoring().setScore(mScoreCounter->getScore());

			mInputCurve->removeBg();

			CCGame::getInstance()->getGameScoring().setTrialResult(CCGameScoring::RESULT_SKIPPED);

			EntityManager::getInstance()->remove(mWinCounter.lock());
			EntityManager::getInstance()->remove(mLoseCounter.lock());
			EntityManager::getInstance()->remove(mYesButton.lock());
			EntityManager::getInstance()->remove(mNoButton.lock());

			mPlayThisTrialMessage.lock()->dismiss();

			setCCState(CC_STATE_PASSED);
		}
	}

	if (mCCState == CC_STATE_SWIPE)
	{
		if ((object == mInputCurve) && (eventType == InputCurve::EVENT_SWIPE_SUCCEEDED))
		{
			CCGame::getInstance()->getGameScoring().setTrialSwipeTime(mCCStateTimer.getElapsed());
			CCGame::getInstance()->getGameScoring().setTrialResult(CCGameScoring::RESULT_SUCCEEDED);

			setCCState(CC_STATE_SUCCEEDED);			
		}

		if ((object == mInputCurve) && (eventType == InputCurve::EVENT_SWIPE_FAILED))
		{
			CCGame::getInstance()->getGameScoring().setTrialSwipeTime(mCCStateTimer.getElapsed());
			CCGame::getInstance()->getGameScoring().setTrialResult(CCGameScoring::RESULT_FAILED);

            if (mPrompt.isValid())
            {
                mPrompt.lock()->dismiss();
            }

            setCCState(CC_STATE_FAILED);
		}

		if ((object == mInputCurve) && (eventType == InputCurve::EVENT_BUTTON_PRESSED))
		{
			CCGame::getInstance()->getGameScoring().addButtonTouchTime(mCCStateTimer.getElapsed());
		}
	}




	if ((mCCState == CC_STATE_SUCCEEDED) || (mCCState == CC_STATE_FAILED))
	{
		if ((object == mBall) && (eventType == Ball::EVENT_ARC_FINISHED))
		{
			float ang = (((rand() % 100) / 100.0f) * PI) - (PI/2);
			float x = sin(ang);
			float y = cos(ang);
			float z = 0;

			mBall->startLine(x * 24.0f, y * 12.0f, z * 6.0f, 1.0f);

			if (mCCState == CC_STATE_SUCCEEDED)
			{				
				std::vector<Texture*> feature;

				feature.push_back(Texture::getRes(RSC("coco-top")));
				feature.push_back(Texture::getRes(RSC("coco-bt")));

				DebrisParticle::createExplosionWithFeature(LEFT_DEBRIS_SCREEN_X, LEFT_DEBRIS_SCREEN_Y - Base::getVirtualOffsetY(), 
					8, Texture::getRes(RSC("piece1")), -1.0f, feature, true);

				mRobot.lock()->setState(Robot::STATE_HAPPY);

				Sample::getRes(RSC("hit"))->play();

				mScoreCounter->addPoints(mTrial.winScore);
				CCGame::getInstance()->getGameScoring().setScore(mScoreCounter->getScore());

				mWinCounter.lock()->moveTo(mScoreCounter->getPos(), 0.7f);

				EntityManager::getInstance()->remove(mLoseCounter.lock());

				BounceImage::create(Vec2(320, 550), Vec2(256, 256), Texture::getRes(RSC("tick")), 1.0f, 7, mThis);
				Sample::getRes(RSC("ticksnd"))->play(1.0f, 1.0f);
			}
			else
			{
				BounceImage::create(Vec2(320, 550), Vec2(256, 256), Texture::getRes(RSC("cross")), 1.0f, 7, mThis);
				Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);				

				Sample::getRes(RSC("miss"))->play();

				mScoreCounter->addPoints(mLoseCounter.lock()->getScore());
				CCGame::getInstance()->getGameScoring().setScore(mScoreCounter->getScore());

				mLoseCounter.lock()->moveTo(mScoreCounter->getPos(), 0.7f);

				EntityManager::getInstance()->remove(mWinCounter.lock());

				mRobot.lock()->setState(Robot::STATE_ANGRY);
			}
		}
	}

	GameWindow::onEvent(object, classType, eventType, eventData);
}

void CCGameWindow::onPause()
{
	mCCStateTimer.pause();
	Timer::pauseCategory(1);
}

void CCGameWindow::onUnpause()
{
	mCCStateTimer.resume();
	Timer::resumeCategory(1);
}

void CCGameWindow::timerExpired(Timer* timer, int category, void* data)
{
	
}


bool CCGameWindow::update()
{
	m3DView.update();

	switch (mCCState)
	{
		case CC_STATE_SUCCEEDED:
		case CC_STATE_FAILED:
		case CC_STATE_PASSED:
		case CC_STATE_TOO_SLOW:
		{
			if (mCCStateTimer.getElapsed() >= 2.5f)
			{
				if (!CCGame::getInstance()->getGameScoring().isGameFinished())
				{
					if (CCGame::getInstance()->getGameScoring().isLevelFinished())
					{
						setCCState(CC_STATE_LEVEL_INTRO);
					}
					else
					{
						setCCState(CC_STATE_SELECT_DIFFICULTY);
					}
				}
				else
				{
					setCCState(CC_STATE_GAME_OVER);
				}
			}

			break;
		}

		case CC_STATE_LEVEL_INTRO:
		{
			if (mCCStateTimer.getElapsed() >= 2.0f)
			{
				setCCState(CC_STATE_SELECT_DIFFICULTY);
			}

			break;
		}

		case CC_STATE_SWIPE:
		{
			if ((mInputCurve->getState() == InputCurve::STATE_WAITING_FOR_TOUCH) && (mCCStateTimer.getElapsed() > HURRY_UP_TIME_OUT) && (!mHurried))
			{
				if (mPrompt.isValid())
				{
					mPrompt.lock()->dismiss();
				}

				mPrompt = BounceImage::create(Vec2(320, 220), Vec2(256, 256), TextManager::getInstance()->getText("cchurry"), 2.0f, 9, mThis);
				mHurried = true;
			}

			if ((mInputCurve->getState() == InputCurve::STATE_WAITING_FOR_TOUCH) && (mCCStateTimer.getElapsed() > TOO_SLOW_TIME_OUT))
			{
				BounceImage::create(Vec2(320, 450), Vec2(256, 256), Texture::getRes(RSC("cross")), 2.5f, 8, mThis);
				Sample::getRes(RSC("crosssnd"))->play(1.0f, 1.0f);				

				BounceImage::create(Vec2(320, 600), Vec2(256, 256), TextManager::getInstance()->getText("ccslow"), 2.5f, 255, 255, 255, 9, mThis);

				mLoseCounter.lock()->moveTo(mScoreCounter->getPos());
				mScoreCounter->addPoints(mLoseCounter.lock()->getScore());
				CCGame::getInstance()->getGameScoring().setScore(mScoreCounter->getScore());

				EntityManager::getInstance()->remove(mWinCounter.lock());

				setCCState(CC_STATE_TOO_SLOW);
			}
			break;
		}

		case CC_STATE_GAME_OVER:
		{
			if (mCCStateTimer.getElapsed() >= 3.0f)
			{
				CCGame::getInstance()->getGameScoring().setScore(mScoreCounter->getScore());
				CCGame::getInstance()->finishGame();
				setCCState(CC_STATE_NONE);
			}
			break;
		}
	}



	return TransitionWindow::update();
}


void CCGameWindow::render()
{
	Vec2 wp = getWorldPos();
	Texture::getRes(RSC("bg"))->draw(wp.x, wp.y - 88);
}


