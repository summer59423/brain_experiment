#ifndef _GUICONTROLS_H_
#define _GUICONTROLS_H_
#include "textwindow.h"
#include <vector>
#include "timer.h"



class SliderHandle : public Window
{
	ENTITY_IMPL(SliderHandle, Window, 304);

public:
	static const int EVENT_SLIDE = 21;
	static const int EVENT_CHANGE_SELECTION = 99;

	static Reference<SliderHandle> create(Vec2 pos, Vec2 size, float min, float max, float step, int z, WeakReference<Entity> parent);

	virtual ~SliderHandle() { }

	virtual void setup(float min, float max, float step);

	virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual bool update();
	virtual void render();

	void setMinimum(float min);
	void setMaximum(float max);
	void setStep(float step);
	void setHandleTexture(Texture* tex);


	float getValue() const { return mValue; }
	void  setValue(float value);

protected:
	float			mMin;
	float			mMax;
	float			mStep;

	Vec2			mLastPos;
	Vec2			mExactPos;

	Vec2			mLeft;
	Vec2			mRight;

	float			mValue;
};


class Slider : public Window
{
	ENTITY_IMPL(Slider, Window, 303);
	
public:	
	static const int EVENT_CHANGE_SELECTION = 20;

	static Reference<Slider> create(Vec2 pos, Vec2 size, float min, float max, float step, int z, WeakReference<Entity> parent);

	virtual ~Slider();

	virtual void setup(float min, float max, float step);

	void setSliderTexture(Texture* tex) { mSlider = tex; }
	void setHandleTexture(Texture* tex) { mHandle->setHandleTexture(tex); }

	virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual bool update();
	virtual void render();

	const WeakReference<SliderHandle> getHandle() const { return mHandle; }

	void setMinimum(float min)	{ mHandle->setMinimum(min); }
	void setMaximum(float max)	{ mHandle->setMaximum(max); }
	void setStep(float step)	{ mHandle->setStep(step);	}

	void setValue(float value)	{ mHandle->setValue(value); }
	float getValue()			{ return mHandle->getValue(); }

	void setLabels(std::string min, std::string middle, std::string max) { mMinText = min; mMiddleText = middle; mMaxText = max; }

protected:
	Texture*				mSlider;
	Reference<SliderHandle> mHandle;

	std::string				mMinText;
	std::string				mMiddleText;
	std::string				mMaxText;
};



class SelectBox : public Window
{
	ENTITY_IMPL(SelectBox, Window, 302);
	
public:	
	static const int EVENT_CHANGE_SELECTION = 20;
	static const int EVENT_OPEN = 21;

	enum eState
	{
		STATE_CLOSED = 0,
		STATE_OPEN
	};

	struct SelectBoxOption
	{
		std::string		title;
		void*			tag;

		SelectBoxOption(std::string title, void* tag)
		{
			this->title = title;
			this->tag = tag;
		}
        
        int getTagAsInt()
        {
            return (int)(size_t) tag;
        }
	};


	static Reference<SelectBox> create(Vec2 pos, Vec2 size, std::vector<SelectBoxOption>, int z, WeakReference<Entity> parent);

	virtual ~SelectBox() { }

	virtual void setup(std::vector<SelectBoxOption> option);

	virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual bool update();
	virtual void render();

	void			setSelectedOption(SelectBoxOption& opt, bool triggerEvent = true);
	void			setSelectedOptionByTag(void* tag, bool triggerEvent = true);

	std::vector<SelectBoxOption>* getOptions() { return &mOption; }
	void			setOptions(std::vector<SelectBoxOption>* options);

	void			open();

	SelectBoxOption* getSelectedOption() const { return mSelectedOption; }

	void setOptionTextSize(float size) { mOptionTextSize = 0.5f; mSelectButton.lock()->setTextSize(mOptionTextSize); }
	void setOptionsPerColumn(int num) { mOptionsPerColumn = num; }

protected:
	void showButtons();
	void hideButtons();

	std::vector<SelectBoxOption>		mOption;
	std::vector<WeakReference<Button> >	mButton;

	WeakReference<Button>				mSelectButton;

	int									mOptionsPerColumn;

	eState								mState;

	SelectBoxOption*					mSelectedOption;

	float								mOptionTextSize;
};



class ScrollView : public Window
{
	ENTITY_IMPL(ScrollView, Window, 301);

	static const int DRAG_SCROLL_DISTANCE = 32;
	
public:	

	enum eAxis
	{
		AXIS_X = 0,
		AXIS_Y,
		AXIS_BOTH
	};

	static Reference<ScrollView> create(Vec2 pos, Vec2 scrollSize, Vec2 windowSize, eAxis axis, int z, WeakReference<Entity> parent);

	virtual ~ScrollView() { }

	virtual void setup(Vec2 windowSize, eAxis axis);

	virtual void onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);

	virtual bool containsPoint(Vec2 pos);

	virtual bool update();
	virtual void render();

	virtual void preChildRender(WeakReference<Entity> ent);
	virtual void postChildRender(WeakReference<Entity> ent);

	bool getClipExtent(Rect2& extent);

	void setScroll(Vec2 scroll) { mScrollOffset = -scroll; updateScroll(); }

	bool atTopExtent() { return -mScrollOffset.y == 0; }
	bool atBottomExtent() { return mScrollOffset.y <= mWindowSize.y - mSize.y; }
	bool atLeftExtent() { return -mScrollOffset.y == 0; }
	bool atRightExtent() { return -mScrollOffset.x >= mWindowSize.x - mSize.x; }


	void setDebugEnable(bool en) { mDebugEnable = en; }

protected:
	void updateScroll();

	Vec2		mInitialPos;

	Vec2		mScrollOffset;
	Vec2		mLastPos;
	
	Vec2		mTouchDownPos;
	bool		mTouchDown;


	Vec2		mWindowSize;
	Vec2		mVelocity;

	eAxis		mScrollAxis;

	bool		mDebugEnable;

};


class TextScrollView : public ScrollView
{
	ENTITY_IMPL(TextScrollView, ScrollView, 309);
	static const int MAX_LINES = 1024;
	
public:	

	virtual ~TextScrollView();

	static Reference<TextScrollView> create(Vec2 pos, Vec2 windowSize, std::string text, int z, float textSize, WeakReference<Entity> parent);

	virtual bool update();
	virtual void render();

	virtual void setup(Vec2 windowSize, std::string text, float textSize = 0.6f);


protected:
	std::string		mString;
	u16*			mWrappedText;
	u16*			mLine[MAX_LINES];
	int				mNumLines;
	float           mTextSize;
};


class BounceImage : public Window
{
	ENTITY_IMPL(BounceImage, Window, 399);

public:
	static Reference<BounceImage> create(Vec2 pos, Vec2 size, Texture* texture, float time, int z, WeakReference<Entity> parent);
	static Reference<BounceImage> create(Vec2 pos, Vec2 size, std::string str, float time, int z, WeakReference<Entity> parent);
	static Reference<BounceImage> create(Vec2 pos, Vec2 size, std::string str, float time, int red, int green, int blue, int z, WeakReference<Entity> parent);

	virtual					~BounceImage();

	virtual void			setup(float time, Texture* texture, std::string str, int red = -1, int green = -1, int blue = -1);

	void					setScale(float scale) { mUserScale = scale; }

	virtual bool			update();
	virtual void			render();

	void					dismiss();

protected:
	Timer					mTimer;
	bool					mRunning;
	float					mVelocity;
	float					mScale;
	std::string				mString;
	bool					mDismissed;
	bool					mIsTimed;
	float					mUserScale;
};


#endif
