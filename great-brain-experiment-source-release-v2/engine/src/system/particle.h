#ifndef _PARTICLE_H_
#define _PARTICLE_H_

#include "vector2.h"
#include "graphics.h"

class ParticleManager;


class Particle
{
    friend class ParticleManager;

protected:
    Particle(float x, float y, bool scroll = true);
    virtual ~Particle();

    virtual bool update();
    virtual void render();

    virtual float getX() { return mX; }
    virtual float getY() { return mY; }

    float 	mX;
    float 	mY;
    int 	mTimer;
    Font* 	mFont;
};


class ParticleManager
{
    static const int MAX_PARTICLES = 64;

public:
    ParticleManager();
    virtual ~ParticleManager();

	void						clearAll();

    static ParticleManager*    	getInstance() { return mInstance; }
    void                       	update();
    void						render();

    bool          				hasFreeParticle();
    void						add(Particle* p);

    void						setTranslate(Vec2 trans) { mTranslate = trans; }
    Vec2						getTranslate() { return mTranslate; }

protected:
    Particle*           mParticle[MAX_PARTICLES];
    int                 mParticleCount;
    static ParticleManager*    mInstance;

    Vec2				mTranslate;
};

#endif
