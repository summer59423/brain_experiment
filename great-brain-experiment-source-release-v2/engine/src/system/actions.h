#ifndef _ACTIONS_H_
#define _ACTIONS_H_

#include <list>

#include "singleton.h"

#include "vector2.h"

// There wasn't a colour class I could find...
// ColourI = colour made of integers
class ColourI
{
public:
	ColourI() { r=g=b=a=255; }
	
	int r,g,b,a;
};

#pragma mark - Actionable classes
// Base class of all things that can be controlled by an action

// To support other control variables just add support here and then do real work in a subclass
// Should this just be abstract? No - because then even just position based Actionables would need to implement all the colour etc. stuff too
// Works a lot better in Objective-C where you can use protocols and run-time selector checking to add Actionable variables to any class.
class Actionable
{
public:
	
	// Position
	virtual void setPos(const Vec2& pos) 	{ }
	virtual Vec2& getPos()  				{ return mDefaultVec; }
	virtual const Vec2& getPos() const		{ return mDefaultVec; }
	
	// Colour
	virtual void setCol(const ColourI& col) { }
	virtual ColourI& getCol()  				{ return mDefaultCol; }
	virtual const ColourI& getCol() const	{ return mDefaultCol; }
	
	// A single bool
	virtual void setBool(bool val)			{ }
	virtual bool& getBool()					{ return mDefaultBool; }
	virtual const bool& getBool() const		{ return mDefaultBool; }
	
	// A scale factor
	virtual void setScale(float val)		{ }
	virtual float& getScale()				{ return mDefaultScale; }
	virtual const float& getScale() const	{ return mDefaultScale; }
	
	// Generic set/get?
	virtual void setDataInt(int item, int value) { }
	virtual int getDataInt(int item) 		{ return -1; }
	
	virtual void setDataFloat(int item, float value) { }
	virtual int getDataFloat(int item) 		{ return -1.0f; }
	
protected:
	static Vec2 		mDefaultVec;
	static ColourI		mDefaultCol;
	static bool 		mDefaultBool;
	static float		mDefaultScale;
};

// An actionable position vector
class ActionablePos : public Actionable
{
public:
	ActionablePos() : mPos(Actionable::mDefaultVec) {}
	ActionablePos(const Vec2& pos) : mPos(pos)		{}
	
	virtual void setPos(const Vec2& pos) 	{ mPos = pos; }
	virtual Vec2& getPos()  				{ return mPos; }
	virtual const Vec2& getPos() const		{ return mPos; }
	
protected:
	Vec2 	mPos;
};

// An actionable colour value
class ActionableCol : public Actionable
{
public:
	ActionableCol() : mCol(Actionable::mDefaultCol) {}
	ActionableCol(const ColourI& col) : mCol(col)	{}
	
	virtual void setCol(const ColourI& col) { mCol = col; }
	virtual ColourI& getCol() 	 			{ return mCol; }
	virtual const ColourI& getCol() const	{ return mCol; }
	
protected:
	ColourI mCol;
};

// An action controllable bool
class ActionableBool : public Actionable
{
public:
	ActionableBool() : mValue(Actionable::mDefaultBool) {}
	ActionableBool(bool val) : mValue(val) 	{}
	
	virtual void setBool(const bool val) { mValue = val; }
	virtual bool& getBool() { return mValue; }
	virtual const bool& getBool() const { return mValue; }
	
	virtual bool operator=(bool val) { mValue = val; return val; }
	
protected:
	bool mValue;
};

// Has both a postion and a scale
class ActionableScalePos : public ActionablePos
{
public:
	ActionableScalePos() : ActionablePos(Actionable::mDefaultVec), mScale(Actionable::mDefaultScale) {}
	ActionableScalePos(const Vec2& pos, float scale) : ActionablePos(pos), mScale(scale)			 {}
	
	virtual void setScale(float scale)		{ mScale = scale; }
	virtual float& getScale()				{ return mScale; }
	virtual const float& getScale() const	{ return mScale; }
	
protected:
	float	mScale;
};

// Has both a position and a colour
class ActionablePosCol : public ActionablePos
{
public:
	ActionablePosCol() : ActionablePos(Actionable::mDefaultVec), mCol(Actionable::mDefaultCol) {}
	ActionablePosCol(const Vec2& pos, const ColourI& col) : ActionablePos(pos), mCol(col)	   {}
	
	virtual void setCol(const ColourI& col) { mCol = col; }
	virtual ColourI& getCol() 		 		{ return mCol; }
	virtual const ColourI& getCol() const	{ return mCol; }
	
protected:
	ColourI mCol;
};


#pragma mark - Action classes

// Abstract base of all actions - just includes the target to run the action on
class Action
{
public:
	Action(Actionable* target = NULL) : mTarget(target) { /* debugPrintf("Creating action %p\n", this); */ }
	//virtual ~Action() { debugPrintf("Deleting action %p\n", this); }
	
	virtual bool isDone() { return true; }
	
	virtual void step(float dt) = 0;		// This is called once per frame while the action is running
	virtual void update(float curTime) = 0; // This function should be deterministic. Actions use random access time so can call this with any value in any order
	
protected:
	Actionable* mTarget;
};


// This forms a base class for a lot of other actions in controlling time for them - this action type implements a duration

// Calls update with values of 0-1 across the duration of the action - doesn't care about the target: subclasses need to init that if needed
class ActionDuration : public Action
{
public:
	ActionDuration(float duration = 0.0f, Actionable* target = NULL) : Action(target), mDuration(duration), mCurTime(0.0f) { }
	//virtual ~ActionDuration() { debugPrintf("ActionDuration %p destructor.\n", this); }
	
	bool isDone() { return mCurTime >= mDuration; }
	
	void step(float dt);

	// This so this class can be used on its own as just a wait
	void update(float curTime) { }
	
	float getDuration() const { return mDuration; }
	
	 // To allow the resetting of anything that assumes time is forward flowing. Surprisingly few actions need this - they can just update completely direct to any given time.
	virtual void start() { }
	
protected:
	float mCurTime;
	float mDuration;
};

// Does what it says on the tin...
class ActionSetBoolAfterDelay : public ActionDuration
{
public:
	ActionSetBoolAfterDelay(Actionable* target, float duration, bool finalValue) : ActionDuration(duration, target), mSetValue(finalValue) { }
	
	void update(float curTime) { if (curTime>=1.0f) mTarget->setBool(mSetValue); }
	
protected:
	bool mSetValue;
};

class ActionToggleBoolAfterDelay : public ActionDuration
{
public:
	ActionToggleBoolAfterDelay(Actionable* target, float duration) : ActionDuration(duration, target) { }
	
	void update(float curTime) { if (curTime>=1.0f) mTarget->setBool(!mTarget->getBool()); }
};


// Move an item from current position to specified position over the duration given
class ActionMoveTo : public ActionDuration
{
public:
	ActionMoveTo(Actionable* target, float duration, const Vec2& to);
	ActionMoveTo(Actionable* target, float duration, const Vec2& from, const Vec2& to);
	
	void update(float curTime);
	
protected:
	
	Vec2  mStartPos, mEndPos;
};

class ActionMoveAndScaleTo : public ActionDuration
{
public:
	ActionMoveAndScaleTo(Actionable* target, float duration, const Vec2& to, float finalScale);
	ActionMoveAndScaleTo(Actionable* target, float duration, const Vec2& from, const Vec2& to, float startScale, float finalScale);
	
	void update(float curTime);
	
protected:
	
	Vec2  mStartPos, mEndPos;
	float mStartScale, mEndScale;
};

// Fade the target from 0 to 255 alpha over the duration
class ActionFadeIn : public ActionDuration
{
public:
	ActionFadeIn(Actionable* target, float duration);
	
	void update(float curTime);
};

// Fade the target from 255 to 0 alpha over the duration
class ActionFadeOut : public ActionDuration
{
public:
	ActionFadeOut(Actionable* target, float duration);
	
	void update(float curTime);
};

// Fade to a specific alpha value from current
class ActionFadeTo: public ActionDuration
{
public:
	ActionFadeTo(Actionable* target, float duration, int finalAlpha);
	
	void update(float curTime);
protected:
	int	mStartAlpha, mEndAlpha;
};

// Change target colour to value specified
class ActionColourTo : ActionDuration
{
public:
	ActionColourTo(Actionable* target, float duration, ColourI& finalColour);
	
	void update(float curTime);
	
protected:
	ColourI mStartColour, mFinalColour;
};

// Change the target colour by the amount specified
class ActionColourBy : ActionDuration
{
public:
	ActionColourBy(Actionable* target, float duration, ColourI& deltaColour);
	
	void update(float curTime);
	
protected:
	ColourI mStartColour, mDeltaColour;
};


#pragma mark - Actions that take other actions as targets

// Base class for actions that work on other actions (often by changing how time passes to make it 'curvy')
class ActionWithAction : public ActionDuration
{
public:
	ActionWithAction(ActionDuration* action) : mAction(action) { if (mAction) mDuration = mAction->getDuration(); }
	virtual ~ActionWithAction() 
	{
		if (mAction) 
		{
			//debugPrintf("ActionWithAction destructor - mAction %p will be deleted\n", mAction);

			delete mAction; 
			mAction = NULL; 
		} 
		else
		{
			//debugPrintf("ActionWithAction destructor - nothing to delete.\n");
		}
	}
	
	void update(float curTime) { mAction->update(curTime); }
	
protected:
	ActionDuration* mAction;
};


// See http://www.cocos2d-iphone.org/wiki/doku.php/prog_guide:actions_ease for details of the curves
// Slower at first then tending to linear
class ActionEaseExpIn : public ActionWithAction
{
public:
	ActionEaseExpIn(ActionDuration* action) : ActionWithAction(action) {}

	void update(float curTime) { mAction->update( (curTime==0) ? 0 : powf(2.0f, 10.0f * (curTime/1.0f - 1.0f)) - 1.0f * 0.001f ); }
};

// Quicker at first
class ActionEaseExpOut : public ActionWithAction
{
public:
	ActionEaseExpOut(ActionDuration* action) : ActionWithAction(action) {}

	void update(float curTime) { mAction->update( (curTime==1.0f) ? 1.0f : (-powf(2.0f, -10.0f * curTime/1.0f) + 1.0f) ); }
};

// Eased at start and end
class ActionEaseExpInOut : public ActionWithAction
{
public:
	ActionEaseExpInOut(ActionDuration* action) : ActionWithAction(action) {}
		
	void update(float curTime) 
	{ 
		curTime /= 0.5f;
		if (curTime < 1.0f)
			curTime = 0.5f * powf(2.0f, 10.0f * (curTime - 1.0f));
		else
			curTime = 0.5f * (-powf(2.0f, -10.0f * (curTime - 1.0f) ) + 2.0f);
		
		mAction->update( curTime );
	}
};

// The classic cubic S curve that eases the start and end - cheaper than the exponential ones which might matter if being called a lot
class ActionEaseCubic : public ActionWithAction
{
public:
	ActionEaseCubic(ActionDuration* action) : ActionWithAction(action) {}
	
	void update(float curTime) { mAction->update(3.0f*curTime*curTime - 2.0f*curTime*curTime*curTime); }
};

// Run a sequence of duration actions one after the other (has to be all duration actions so we can know the total duration of the sequence to split time amongst the parts)
class ActionSequence : public ActionDuration
{
public:
	ActionSequence(ActionDuration** sequence); // NULL terminated list of actions to run in sequence
	ActionSequence(std::list<ActionDuration*> list); 
	ActionSequence(ActionDuration* one, ActionDuration* two = NULL, ActionDuration* three = NULL, ActionDuration* four = NULL, ActionDuration* five = NULL); // Convenience method for startup - TODO: work out a VA_ARGS one
	
	virtual ~ActionSequence();
	
	void update(float curTime);

	virtual void start();

protected:

	ActionDuration*		mAction1;
	ActionDuration*		mAction2;
	
	float 				mSplitTime; // When to move to the next action
	int 				mLast;		// For splitting a time slice between action 1 and 2
};

class ActionRepeat: public ActionWithAction
{
public:
	ActionRepeat(ActionDuration* repeat, int numTimes) : ActionWithAction(repeat), mRunSoFar(0), mTotalCount(numTimes) { mDuration *= mTotalCount; }
	
	void update(float curTime);
	
	virtual void start();
	
protected:
	int 				mRunSoFar; 		// How many times it has been run so far
	int					mTotalCount; 	// How many times to run the action
};

#pragma mark - ActionManager class
class ActionManager : public Singleton<ActionManager>
{
public:
	ActionManager();
	virtual ~ActionManager();
	
	// Add a new action to the run list - the ActionManager will delete the action when it is complete
	Action* runAction(Action* action, bool deleteWhenDone = true); // deleteWhenDone means the action will be wiped when complete, not put on the completed list
	
	// Checks if the action is running
	bool actionIsRunning(Action* action);

	// Checks the complete actions list - and will remove the action from that list if deleteOnFound is true
	bool actionIsDone(Action* action, bool deleteOnFound = true);
	
	// Removes all actions from the running action list
	void stopAllActions();
	
	// Removes an action from the running action list
	void stopAction(Action* action);

	// NB: Comment is from Cocos system and indicates how this could be expanded - for now just returns the number of actions
	/** Returns the numbers of actions that are running plus the ones that are schedule to run (actions in actionsToAdd and actions arrays). 
	 * Composable actions are counted as 1 action. Example:
	 *    If you are running 1 Sequence of 7 actions, it will return 1.
	 *    If you are running 7 Sequences of 2 actions, it will return 7.
	 */
	int numberOfRunningActions();

	// Step all the running actions
	void update(float dt);
	
protected:
	std::list<Action*> mActions;
	std::list<Action*> mCompletedActions; // Actions we keep around when they complete
};

#endif
