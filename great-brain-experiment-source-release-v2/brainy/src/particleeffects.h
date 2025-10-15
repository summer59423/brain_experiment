#ifndef _PARTICLEEFFECTS_H_
#define _PARTICLEEFFECTS_H_

#include "particle.h"
#include <vector>

class ScoreParticle : public Particle
{

public:
    enum eEffectType
    {
    	TYPE_NORMAL,
    	TYPE_WAVY,
    	TYPE_WAVY_NO_SCROLL,
    };

    static ScoreParticle* create(int score, float x, float y, eEffectType = TYPE_NORMAL, bool killOthers = false);
    static ScoreParticle* create(const char* message, float x, float y, eEffectType = TYPE_NORMAL, bool killOthers = false);

    void hide();

protected:
    ScoreParticle(int score, float x, float y, eEffectType type = TYPE_NORMAL, bool killOthers = false);
    ScoreParticle(const char* score, float x, float y, eEffectType type = TYPE_NORMAL, bool killOthers = false);
    virtual ~ScoreParticle();


    virtual bool update();
    virtual void render();

    int         mScore;
    char        mString[32];
    float       mScale;
    float       mTargetScale;
    float       mAlpha;
    eEffectType mType;

    static ScoreParticle*	mInstance;
};

class DebrisParticle : public Particle
{
    static const int NUM_PREV = 10;

public:
    static DebrisParticle* create(Texture* tex, float x, float y, float dx, float dy, int r, int g, int b, float size, bool align = false);
    static void		createExplosion(float x, float y, int level, Texture* tex, float size = -1.0f, bool align = false);
    static void		createExplosion(float x, float y, int level);
	static void		createExplosionWithFeature(float x, float y, int level, Texture* tex, float size, std::vector<Texture*> feature, bool align = false);
    void 			setSize(float size) { mSize = size; }

protected:
    DebrisParticle(Texture* tex, float x, float y, float dx, float dy, int r, int g, int b, float size, bool align = false);
    virtual ~DebrisParticle();


    virtual bool update();
    virtual void render();

    Texture*    mTexture;
    float       mScale;
    float       mAlpha;
    float       mDx;
    float       mDy;

	int			mRed;
	int			mGreen;
	int			mBlue;

	float		mAngle;

	float		mSize;
	int			mBrightness;

    float       mPrevX[NUM_PREV];
    float       mPrevY[NUM_PREV];
};



#endif
