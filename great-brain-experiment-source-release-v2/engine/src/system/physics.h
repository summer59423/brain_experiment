#ifndef _PHYSICS_H_
#define _PHYSICS_H_


#include "Box2D/Box2D.h"
#include "graphics.h"
#include "vector2.h"
#include "entitymanager.h"
#include "animgroup.h"
#include "tilemap.h"
#include "timer.h"

class DebugDraw;

class PhysicsWorld : public b2ContactListener
{

public:
	struct CollisionParam
	{
		b2Contact*				contact;
		const b2Manifold*		oldManifold;
	};

	PhysicsWorld();
	virtual ~PhysicsWorld();

	void simulate();
	void render();

	void setGravity(Vec2 gravity);

	float getScrollX() { return mTranslate.x; }
	float getScrollY() { return mTranslate.y; }
	void setScroll(float x, float y) { mTranslate.x = x; mTranslate.y = y; }

	float getScreenScrollX() { return mTranslate.x * mScale.x; }
	float getScreenScrollY() { return mTranslate.y * mScale.y; }

	Vec2 transformToPhysics(Vec2 screen);
	Vec2 transformToScreen(Vec2 physics);

	Vec2 dimensionsToPhysics(Vec2 pixels);

	b2World*	getB2World() { return mWorld; }

	void pushPhysicsTransform();
	void popPhysicsTransform();

	// b2ContactListener implementation
	virtual void BeginContact(b2Contact* contact);
	virtual void EndContact(b2Contact* contact);
	virtual void PreSolve(b2Contact* contact, const b2Manifold* oldManifold);
	virtual void PostSolve(b2Contact* contact, const b2ContactImpulse* impulse);

	void setTrackingObject(WeakReference<Entity> object) { mTrackingObject = object; }
	void trackInstantly();

	bool isVisible(WeakReference<Entity> ent);

	void debugDraw(Vec2 origin);

protected:
	b2World*	mWorld;
	b2Vec2		mGravity;

	Vec2		mScale;
	Vec2		mTranslate;
	Vec2		mTranslateVel;

	DebugDraw*	mDebugDraw;

	WeakReference<Entity>	mTrackingObject;

	Timer		mPhysicsTimer;
	float		mLastPhysicsTime;
};


class PhysicsBody
{

public:

	enum eType
	{
		eStatic,
		eKinematic,
		eDynamic
	};

	PhysicsBody(PhysicsWorld* world, eType type, Vec2 pos);
	virtual ~PhysicsBody();

	void setTexture(Texture* tex) { mTexturePage = NULL; mTexture = tex; }
	void setTexturePage(TexturePage* texPage) { mTexture = NULL; mTexturePage = texPage; mCellNo = 0; }
	void setTexturePageCell(int num) { ASSERT(mTexturePage); mCellNo = num; }

	void addBoxFixture(Vec2 size, float dentisty, float friction, float restitution = 0.0f);
	void addBoxFixture(Vec2 size, Vec2 pos, float dentisty, float friction, float restitution = 0.0f);
	void addCircleFixture(float radius, float density, float friction, float restitution, bool isSensor = false);
	void addEdgeFixture(Vec2 point1, Vec2 point2, float density, float friction, float restitution);
	b2Body* getBody() { return mBody; }

	void setType(eType type) { mBody->SetType(getB2DType(type)); }

	void setOwner(Entity* ent) { mOwner = ent; }
	Entity* getOwner() { return mOwner; }

	void setCollideNormal(Vec2 normal) { mCollideNormal = normal; mCollideNormalEnable = true; }

	void render();

	void setDisplaySize(Vec2 size) { mDisplayWidth = size.x; mDisplayHeight = size.y; }

	void pushObjectTransform();
	void popObjectTransform();

	bool isCollideNormalEnabled() { return mCollideNormalEnable; }
	Vec2 getCollideNormal() { return mCollideNormal; }
	
	void setActive(bool en) { mBody->SetActive(en); }
	bool isActive() { return mBody->IsActive(); }

	Vec2 getLinearVelocity() { return Vec2(mBody->GetLinearVelocity()); }
	void setLinearVelocity(Vec2 vel) { mBody->SetLinearVelocity(vel.asB2Vec2()); }
	void multLinearVelocity(Vec2 mult) { mBody->SetLinearVelocity((getLinearVelocity() * mult).asB2Vec2()); }
	
protected:

	b2BodyType getB2DType(eType type);

	b2Body*			mBody;
	Entity*			mOwner;

	float			mWidth;
	float			mHeight;

	Vec2			mCollideNormal;
	bool			mCollideNormalEnable;

	float			mDisplayWidth;
	float			mDisplayHeight;

	PhysicsWorld*	mWorld;

	Texture*		mTexture;
	TexturePage*	mTexturePage;
	int				mCellNo;

};


class PhysicsPulley
{

public:
	PhysicsPulley(PhysicsWorld* world, PhysicsBody* bodyA, PhysicsBody* bodyB,
					Vec2 attachPointA, Vec2 attachPointB,
					Vec2 groundAnchorA, Vec2 groundAnchorB);
	virtual ~PhysicsPulley();

	void render();

protected:
	b2PulleyJoint*	mPulley;
};




class PhysicsEntity : public Entity
{

	ENTITY_IMPL(PhysicsEntity, Entity, 100);

public:

	static const int EVENT_COLLIDE = 100;

	static Reference<PhysicsEntity> create(Vec2 pos, Vec2 size, float zOrder,
			PhysicsWorld* world, PhysicsBody::eType type, WeakReference<Entity> parent);

	virtual ~PhysicsEntity();

	virtual void setup(PhysicsWorld* world, PhysicsBody::eType type);

	virtual float getZOrder() { return Entity::getZOrder(); }

	void setLayer(int layer, ObjectGroup* group) { mLayerNo = layer; mGroup = group; }

	virtual bool update();
	virtual void render();

	void setVelocity(Vec2 vel);
	Vec2 getVelocity();

	void setPos(Vec2 pos);

	virtual void pause() { }

	void addBoxFixture(Vec2 size);
	void addCircleFixture(float radius, float density, float friction, float restitution, bool isSensor = false);

	PhysicsBody* getBody() { return mBody; }

protected:
	PhysicsWorld*		mWorld;
	PhysicsBody*		mBody;
	int					mLayerNo;
	ObjectGroup*		mGroup;

	AnimationGroup		mAnimGroup;
};



#endif
