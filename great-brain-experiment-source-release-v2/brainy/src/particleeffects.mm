#include "base.h"
#include "graphics.h"
#include "particleeffects.h"
#include "particle.h"
#include <math.h>


ScoreParticle*	ScoreParticle::mInstance = NULL;

ScoreParticle::ScoreParticle(int score, float x, float y, eEffectType type, bool killOthers)
    : Particle(x, y, type != TYPE_WAVY_NO_SCROLL), mScore(score), mScale(2.0f), mTargetScale(0.5f), mAlpha(1.0f),
      mType(type)
{
	if (type == TYPE_WAVY_NO_SCROLL)
	{
	    mFont = Font::getRes(RSC("kidprint"));
	}
	else
	{
	    mFont = Font::getRes(RSC("mainfont"));
	}
//    BogeyMode::getInstance()->addScore(score);

	if (killOthers)
	{
		if (mInstance != NULL)
		{
			mInstance->hide();
		}

		mInstance = this;
	}

    sprintf(mString, "%d", mScore);
}

ScoreParticle::ScoreParticle(const char* score, float x, float y, eEffectType type, bool killOthers)
    : Particle(x, y, type != TYPE_WAVY_NO_SCROLL), mScale(2.0f), mTargetScale(0.5f), mAlpha(1.0f), mScore(0),
	  mType(type)
{
	if (type == TYPE_WAVY_NO_SCROLL)
	{
	    mFont = Font::getRes(RSC("kidprint"));
	}
	else
	{
	    mFont = Font::getRes(RSC("mainfont"));
	}

	if (killOthers)
	{
		if (mInstance != NULL)
		{
			mInstance->hide();
		}

		mInstance = this;
	}

	strcpy(mString, score);
}


ScoreParticle::~ScoreParticle()
{
	if (mInstance == this)
	{
		mInstance = NULL;
	}
}

ScoreParticle* ScoreParticle::create(int score, float x, float y, eEffectType type, bool killOthers)
{
	ScoreParticle* part = NULL;

    if (ParticleManager::getInstance()->hasFreeParticle())
    {
        ParticleManager::getInstance()->add(part = new ScoreParticle(score, x, y, type, killOthers));
    }

    return part;
}

ScoreParticle* ScoreParticle::create(const char* message, float x, float y, eEffectType type, bool killOthers)
{
	ScoreParticle* part = NULL;

	if (ParticleManager::getInstance()->hasFreeParticle())
    {
        ParticleManager::getInstance()->add(part = new ScoreParticle(message, x, y, type, killOthers));
    }

	return part;
}

bool ScoreParticle::update()
{
    Particle::update();

    if (mType != TYPE_WAVY_NO_SCROLL)
    {
    	mY -= 0.5f;
    }


    mScale += (mTargetScale - mScale) / 4.0f;

	if (mTimer == 70)
	{
		// TODO: Play Sound here
	}
	

	int effectLength;

	switch (mType)
	{
		case TYPE_NORMAL:
			effectLength = 70;
			break;
			
		case TYPE_WAVY:
			effectLength = 150;
			break;
			
		case TYPE_WAVY_NO_SCROLL:
			effectLength = 150;
			break;
	}

    if ( ((mType == TYPE_NORMAL) && (mTimer > effectLength))
    		|| ((mType == TYPE_WAVY) && (mTimer > effectLength))
    		|| ((mType == TYPE_WAVY_NO_SCROLL) && (mTimer > effectLength)))
    {
        mAlpha = 1.0f - ((mTimer - effectLength) / 20.0f);
        mY -= (mTimer - effectLength) * 0.1f;
        mTargetScale = 0.0f;
    }

    return mTimer < effectLength + 20;
}

void ScoreParticle::hide()
{
	int effectLength;
	
	switch (mType)
	{
		case TYPE_NORMAL:
			effectLength = 70;
			break;
			
		case TYPE_WAVY:
			effectLength = 150;
			break;
			
		case TYPE_WAVY_NO_SCROLL:
			effectLength = 150;
			break;
	}
	
    mTimer = effectLength;
}

void ScoreParticle::render()
{
    Particle::render();

    Vec2 translate;

    if (mType == TYPE_WAVY_NO_SCROLL)
    {
    	translate = Vec2(0, 0);
    }
    else
    {
    	translate = ParticleManager::getInstance()->getTranslate();
    }

    int height = mFont->getStringHeight(mString);

	glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);

	int x = (-mFont->getStringWidth(mString) * mScale * 1.05f) / 2;

	for (int r = 0; r < strlen(mString); r++)
	{
		char str[2];
		str[0] = mString[r];
		str[1] = '\0';


		float offsY = 0;

		if (mType == TYPE_WAVY)
		{
			offsY = sinf((mTimer / 4.0f) + (r * 2.0f)) * 3.0f;
		}

		if (mType == TYPE_WAVY_NO_SCROLL)
		{
			offsY = sinf((mTimer / 4.0f) + (r * 2.0f)) * 1.5f;
		}


	    mFont->draw(mX + x - translate.x - 2, mY - (height / 2.0f) + (int) offsY - translate.y, 200, str, mAlpha * 96.0f, mScale, Font::ALIGN_LEFT, 0, 0, 0);
	    mFont->draw(mX + x - translate.x + 2, mY - (height / 2.0f) + (int) offsY - translate.y, 200, str, mAlpha * 96.0f, mScale, Font::ALIGN_LEFT, 0, 0, 0);
	    mFont->draw(mX + x - translate.x, mY - (height / 2.0f) + (int) offsY - translate.y - 2, 200, str, mAlpha * 96.0f, mScale, Font::ALIGN_LEFT, 0, 0, 0);
	    mFont->draw(mX + x - translate.x, mY - (height / 2.0f) + (int) offsY - translate.y + 2, 200, str, mAlpha * 96.0f, mScale, Font::ALIGN_LEFT, 0, 0, 0);


	    mFont->draw(mX + x - translate.x, mY - (height / 2.0f) + (int) offsY - translate.y, 200, str, mAlpha * 255.0f, mScale, Font::ALIGN_LEFT, 255, 255, 255);

	    x += mFont->getStringWidth(str) * mScale * 1.05f;
	}
}



DebrisParticle::DebrisParticle(Texture* tex, float x, float y, float dx, float dy, int r, int g, int b, float size, bool align)
    : Particle(x, y), mDx(dx), mDy(dy), mTexture(tex), mAlpha(1.0f), mRed(r), mGreen(g), mBlue(b), mSize(size)
{
    for (int r = 0; r < NUM_PREV; r++)
    {
        mPrevX[r] = -1;
        mPrevY[r] = -1;
    }

    mSize = 0.15f + ((rand() % 10) * 0.01f);
    mBrightness = 192 + (rand() % 63);

	if (align)
	{
		mAngle = atan2(dy, dx);
	}
	else
	{
		mAngle = (rand() % 20) * (2.0f * PI / 20.0f);
	}
}

DebrisParticle::~DebrisParticle()
{

}

DebrisParticle* DebrisParticle::create(Texture* tex, float x, float y, float dx, float dy, int r, int g, int b, float size, bool align)
{
	DebrisParticle* result = NULL;

    if (ParticleManager::getInstance()->hasFreeParticle())
    {
        ParticleManager::getInstance()->add(result = new DebrisParticle(tex, x, y, dx, dy, r, g, b, size, align));
    }

    return result;
}


void DebrisParticle::createExplosion(float x, float y, int level)
{
	createExplosion(x, y, level, Texture::getRes(RSC("fruit1s")));
}

void DebrisParticle::createExplosion(float x, float y, int level, Texture* tex, float size, bool align)
{
    int numParticles = 5 + level;
    float velocity = 0;
	int red, green, blue;

	float circleOffset = (rand() % 10) * 0.1f;

	if (numParticles > 11) numParticles = 11;

    for (int r = 0; r < numParticles; r++)
    {
        if (r % 2 == 0)
        {
			if (level >= 2)
			{
				velocity = 12.0f;
			}
			else
			{
				velocity = 8.0f;
			}

			if (level >= 1)
			{
				red = 255;
				green = 255;
				blue = 255;
			}
        }
        else
        {
            velocity = 18.0f;

			if (level >= 1)
			{
				red = 255;
				green = 255;
				blue = 255;
			}
        }

		if (level == 0)
		{
			red = 255;
			green = 255;
			blue = 255;
		}

        float dx = sinf(circleOffset + r * 2 * 3.14159 / numParticles) * velocity;
        float dy = cosf(circleOffset + r * 2 * 3.14159 / numParticles) * velocity;

        DebrisParticle* part = create(tex, x, y, dx, dy, red, green, blue, 0.7f + (level * 0.1f), align);

		if (part)
		{
			if (size != -1.0f)
			{
				part->setSize((0.8f + (rand() % 10) * 0.04f) * size);
			}
		}
    }
}

void DebrisParticle::createExplosionWithFeature(float x, float y, int level, Texture* tex, float size, std::vector<Texture*> feature, bool align)
{
    int numParticles = 5 + level;
    float velocity = 0;
	int red, green, blue;

	float circleOffset = (rand() % 10) * 0.1f;

	if (numParticles > 11) numParticles = 11;

    for (int r = 0; r < numParticles; r++)
    {
        if (r % 2 == 0)
        {
			if (level >= 2)
			{
				velocity = 12.0f;
			}
			else
			{
				velocity = 8.0f;
			}

			if (level >= 1)
			{
				red = 255;
				green = 255;
				blue = 255;
			}
        }
        else
        {
            velocity = 18.0f;

			if (level >= 1)
			{
				red = 255;
				green = 255;
				blue = 255;
			}
        }

		if (level == 0)
		{
			red = 255;
			green = 255;
			blue = 255;
		}

        float dx = sinf(circleOffset + r * 2 * 3.14159 / numParticles) * velocity;
        float dy = cosf(circleOffset + r * 2 * 3.14159 / numParticles) * velocity;

        DebrisParticle* part = create(tex, x, y, dx, dy, red, green, blue, 0.7f + (level * 0.1f), align);

		if (part)
		{
			if (size != -1.0f)
			{
				part->setSize((0.8f + (rand() % 10) * 0.04f) * size);
			}
		}
    }

	for (std::vector<Texture *>::iterator it = feature.begin(); it != feature.end(); it++)
	{
		float ang = (rand() % 100) / 100.0f * 2.0f * PI;
        float dx = sinf(ang) * velocity * 2.0f;
        float dy = cosf(ang) * velocity * 2.0f;

		create(*it, x, y, dx, dy, red, green, blue, 1.0f, align);
	}
}

bool DebrisParticle::update()
{
    Particle::update();

    for (int r = NUM_PREV - 1; r > 0; r--)
    {
        mPrevX[r] = mPrevX[r - 1];
        mPrevY[r] = mPrevY[r - 1];
    }

    mPrevX[0] = mX;
    mPrevY[0] = mY;

    mX += mDx;
    mY += mDy;

    mDx *= 0.92f;
    mDy *= 0.92f;

    mAlpha = 1.0f;

    if (mTimer > 20)
    {
        mAlpha = (40 - mTimer) * 0.05f;
    }

    return mTimer < 40.0f;
}

void DebrisParticle::render()
{
//    mTexture->beginDrawBlock();

//	glBlendFunc(GL_SRC_ALPHA, GL_ONE);

    Vec2 translate = ParticleManager::getInstance()->getTranslate();

	Vec2 pos(mX - translate.x, mY - translate.y);

	glPushMatrix();
	glTranslatef(pos.x, pos.y, 0);
	glRotatef(mAngle / (2.0f * PI) * 360.0f, 0.0f, 0.0f, 1.0f);
	glTranslatef(-pos.x, -pos.y, 0);






    mTexture->draw(pos.x - mTexture->getWidth() / 2, pos.y - mTexture->getHeight() / 2, (int) (mAlpha * 255.0f), mSize * 5.5f, (int) (mBrightness * mAlpha), (int) (mBrightness * mAlpha), (int) (mBrightness * mAlpha));

	glPopMatrix();

}
