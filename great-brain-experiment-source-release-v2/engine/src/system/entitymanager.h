#ifndef _ENTITYMANAGER_H_
#define _ENTITYMANAGER_H_

#include "vector2.h"
#include "rect2.h"
#include "reference.h"
#include "linkedlist.h"
#include "singleton.h"
#include "resourcemanager.h"

// Entity search by x/y pos with area, space partitioned storage
// Holdable references/smart pointers


#define ENTITY_IMPL(name, base, id)\
							public:\
							static int getClassType() { return id; }\
							static const char* getClassTypeName() { return #name; }\
							virtual int getType() { return id; }\
							virtual const char* getTypeName() { return "##name"; }\
							virtual bool isCompatibleWith(int classType)\
								{ return (getClassType() == classType) || (base::isCompatibleWith(classType)); }\
							protected:\
							name(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)\
								: base(pos, size, zOrder, parent) { }

class Entity
{
	friend class EntityManager;

public:

	static const int ENTITY_GROUP_1 = 0x0001;
	static const int ENTITY_GROUP_2 = 0x0002;
	static const int ENTITY_GROUP_3 = 0x0004;
	static const int ENTITY_GROUP_4 = 0x0008;
	static const int ENTITY_GROUP_5 = 0x0010;
	static const int ENTITY_GROUP_6 = 0x0020;
	static const int ENTITY_GROUP_7 = 0x0040;
	static const int ENTITY_GROUP_8 = 0x0080;
	static const int ENTITY_GROUP_9 = 0x0100;
	static const int ENTITY_GROUP_10 = 0x0200;
	static const int ENTITY_GROUP_11 = 0x0400;
	static const int ENTITY_GROUP_12 = 0x0800;
	static const int ENTITY_GROUP_13 = 0x1000;
	static const int ENTITY_GROUP_14 = 0x2000;
	static const int ENTITY_GROUP_15 = 0x4000;
	static const int ENTITY_GROUP_16 = 0x8000;

	Entity(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)
		: mPos(pos), mSize(size), mZOrder(zOrder), mParent(parent), mGroupNum(ENTITY_GROUP_1),
		  mVisible(true), mActive(true), mNeedsDelete(false), mAlwaysUpdate(false), mAlwaysRender(false) { }
	virtual ~Entity() { }

	virtual bool update() = 0;
	virtual void render() = 0;

	virtual void fixUp() { }

	ObjectLinkedListItem< Reference<Entity> >* getGlobalListItem() { return &mGlobalListItem; }
	ObjectLinkedListItem< Reference<Entity> >* getSpacialListItem() { return &mSpacialListItem; }

	Vec2		getPos() { return mPos; }
	void		setPos(Vec2 pos) { mPos = pos; }
	Vec2		getSize() { return mSize; }
	virtual float getZOrder() { return mZOrder; }
	void		setZOrder(float z) { mZOrder = z; }
	void		setSize(Vec2 size) { mSize = size; }
	void		setAlwaysUpdate(bool alwaysUpdate) { mAlwaysUpdate = alwaysUpdate; }
	void		setAlwaysRender(bool alwaysRender) { mAlwaysRender = alwaysRender; }

	bool		isAlwaysUpdated() { return mAlwaysUpdate; }
	bool		isAlwaysRendered() { return mAlwaysRender; }

	WeakReference<Entity> getParent() { return mParent; }

	virtual bool	intersects(Entity* ent) { return (mPos.x < ent->mPos.x + ent->mSize.x) && (mPos.y < ent->mPos.y + ent->mSize.y) && (mPos.x + mSize.x > ent->mPos.x) && (mPos.y + mSize.y > ent->mPos.y); }
	virtual bool	containsPoint(Vec2 pos) { Vec2 wp = getWorldPos(); return (pos.x > wp.x) && (pos.y > wp.y) && (pos.x < wp.x + mSize.x) && (pos.y < wp.y + mSize.y); }

	Vec2		getWorldPos();

	static int 	getClassType() { return 0; }
	virtual int getType() { return 0; }
	virtual const char* getTypeName() { return "Entity"; }
	virtual bool isCompatibleWith(int classType) { return getType() == classType; }

	bool isScheduledForDelete() { return mNeedsDelete; }

	bool isVisible() { return mParent.isValid()? mParent.lock()->isVisible() && mVisible: mVisible; }
	void setVisible(bool en) { mVisible = en; }

	bool isActive() { return mParent.isValid()? mParent.lock()->isActive() && mActive: mActive; }
	void setActive(bool en) { mActive = en; }

	inline virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	inline void triggerEvent(int eventType, void* eventData);

	WeakReference<Entity>	getThis() { return mThis; }

	virtual void setGroupNum(int group) { mGroupNum = group; }
	int getGroupNum() { return mGroupNum; }

	virtual void preChildRender(WeakReference<Entity> child) { if (mParent.isValid()) { mParent.lock()->preChildRender(child); } }
	virtual void postChildRender(WeakReference<Entity> child) { if (mParent.isValid()) { mParent.lock()->postChildRender(child); } }

protected:
	inline void	init(Reference<Entity> ent);

	ObjectLinkedListItem< Reference<Entity> >		mGlobalListItem;
	ObjectLinkedListItem< Reference<Entity> >		mSpacialListItem;

	Vec2	 				mPos;
	Vec2					mSize;
	float					mZOrder;
	WeakReference<Entity>	mParent;
	WeakReference<Entity>	mThis;

	bool					mVisible;
	bool					mActive;

	int						mGroupNum;

	bool					mNeedsDelete;

	bool					mAlwaysUpdate;
	bool					mAlwaysRender;
};


void Entity::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (mParent.isValid())
	{
		mParent.lock()->onEvent(object, classType, eventType, eventData);
	}
}

void Entity::triggerEvent(int eventType, void* eventData)
{
	onEvent(mThis, getType(), eventType, eventData);
}



class EntitySearch
{
public:
	static const int MAX_RESULTS = 512;

	EntitySearch();
	EntitySearch(Vec2 pos);
	EntitySearch(Vec2 pos, Vec2 size);
	EntitySearch(Vec2 pos, Vec2 size, int EntityType);
	EntitySearch(Vec2 pos, int entityType);
	EntitySearch(int entityType);
	virtual ~EntitySearch();

	void					resetPosition() { mReadPosition = 0; }
	WeakReference<Entity> 	getNext() { return mResult[mReadPosition++]; }
	bool					isMore() { return mReadPosition < mNumResults; }

	int						getNumResults() { return mNumResults; }
protected:

	WeakReference<Entity>	mResult[MAX_RESULTS];
	int						mNumResults;
	int						mReadPosition;
};




class EntityManager : public Singleton<EntityManager>
{

public:
	EntityManager();
	virtual ~EntityManager();
    
    void setUpdateExtent(Vec2 tl, Vec2 br) { mUpdateTL = tl; mUpdateBR = br; }
    void setRenderExtent(Vec2 tl, Vec2 br) { mRenderTL = tl; mRenderBR = br; }

    void setUpdateExtent(Rect2& update) { mUpdateTL = update.getTopLeft(); mUpdateBR = update.getBottomRight(); }
    void setRenderExtent(Rect2& render) { mRenderTL = render.getTopLeft(); mRenderBR = render.getBottomRight(); }

	Rect2 getUpdateExtent() { return Rect2(mUpdateTL, mUpdateBR); }
	Rect2 getRenderExtent() { return Rect2(mRenderTL, mRenderBR); }

	void update();
	void render(int minZ = 0, int maxZ = 10);

	void add(Reference<Entity> ent);
	void remove(Reference<Entity> ent, bool immediate = false);
	void removeAllWithParent(Reference<Entity> parent, bool immediate = false);
	void removeAll();
	void removeAllInGroup(int groupNum);


	void addActiveGroup(int group) { mActiveGroupMask |= group; }
	void removeActiveGroup(int group) { mActiveGroupMask &= ~group; }

	void addVisibleGroup(int group) { mVisibleGroupMask |= group; }
	void removeVisibleGroup(int group) { mVisibleGroupMask &= ~group; }

	void fixUp();

	ObjectLinkedList< Reference<Entity> >* getGlobalList() { return &mEntityList; }

protected:
	ObjectLinkedList< Reference<Entity> > 	mEntityList;
	bool									mDeleteLock;

	int										mActiveGroupMask;
	int										mVisibleGroupMask;
    
    Vec2                                    mUpdateTL;
    Vec2                                    mUpdateBR;
    
    Vec2                                    mRenderTL;
    Vec2                                    mRenderBR;
};


void Entity::init(Reference<Entity> ent)
{
	mThis = ent;
	mAlwaysUpdate = false;
	mAlwaysRender = false;
	EntityManager::getInstance()->add(ent);
	//return ent;
}


#endif
