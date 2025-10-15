#ifndef _BUTTON_H_
#define _BUTTON_H_

#include "base.h"
#include "entitymanager.h"
#include "graphics.h"
#include "sample.h"
#include "rect2.h"


class Button : public Entity
{
	ENTITY_IMPL(Button, Entity, 2);

	static const int MIN_DRAG_OFFSET = 8;



public:
	static const int EVENT_SELECT = 0;
	static const int EVENT_DESELECT = 6;
	static const int EVENT_HIGHLIGHT = 1;
	static const int EVENT_HIGHLIGHT_END = 7;
	static const int EVENT_DRAG_START = 2;
	static const int EVENT_DRAG_CANCEL = 3;
	static const int EVENT_DRAG_END = 4;
	static const int EVENT_DRAG_CONTINUE = 8;
	static const int EVENT_CLICK = 5;



	static Reference<Button> create(Vec2 pos, Vec2 size, float zOrder, Texture* tex, WeakReference<Entity> parent);
	static Reference<Button> create(Vec2 pos, Vec2 size, float zOrder, TexturePage* tex, int pageIdx, WeakReference<Entity> parent);
	virtual ~Button();

	void setup(Texture* tex);
	void setup(TexturePage* page, int idx);

	bool update();
	void render();

	bool isSelectable() { return mSelectable; }

	void setKeyTrigger(int keycode) { mKeyCodeTrigger = keycode; }

	void setSelected();
	void deselect();

	void setDraggable(bool en) { mDraggable = en; }
	void setHighlightable(bool en) { mHighlightable = en; }
	void setSmallDragReset(bool en) { mSmallDragReset = en; }
	void setSelectable(bool en) { mSelectable = en; }

	void setText(const char* text);
	void setText(const std::string& text);
	void setTextColour(int red, int green, int blue) { mTextRed = red; mTextGreen = green; mTextBlue = blue; }
	static void setDefaultTextColour(int red, int green, int blue) { mDefaultTextRed = red; mDefaultTextGreen = green; mDefaultTextBlue = blue; }

	void setTint(int red, int green, int blue) { mRed = red; mGreen = green; mBlue = blue; }
	void setTexture(Texture* tex);
	void setTexturePage(TexturePage* texPage, int pageIdx);
	void setGlow(bool en) { mGlowEnable = en; }
	void setGlowColour(int red, int green, int blue) { mGlowRed = red; mGlowGreen = green; mGlowBlue = blue; }
	void setAlpha(int alpha) { mAlpha = alpha; }

	void setSecondaryImage(TexturePage* page, int index) { mSecondaryTexturePage = page; mSecondaryTexturePageIdx = index; }
	void setSecondaryImage(Texture* tex, int x, int y, float scale) { mSecondaryTexture = tex; mSecondaryX = x; mSecondaryY = y; mSecondaryScale = scale; }
	void setSecondaryColour(int r, int g, int b, int a) { mSecondaryRed = r; mSecondaryGreen = g; mSecondaryBlue = b; mSecondaryAlpha = a; }

	void cancelDrag();
	void startDrag();

	virtual float getZOrder() { if (mSelectedButton == mThis) return 9.0f; else return Entity::getZOrder(); }

	void setHighlighted() { /*if (mHighlightable) mHighlightedButton = static_cast< WeakReference< Button >  > (mThis);*/ }

	bool wasClicked() { return mWasClicked; }
	void clearClicked() { mWasClicked = false; }

	Vec2 getOriginalPos() { return mOriginalPos; }

	void setImageScale(Vec2 scale) { mImageScale = scale; }

	void setTextSize(float size) { mTextSize = size; }
	void setTextOffset(Vec2 offs) { mTextOffs = offs; }

	void setInteractive(bool en) { mInteractive = en; }
	bool isInteractive() { return mInteractive; }

	void setClickThrough(bool en) { mClickThrough = en; }
	bool isClickThrough() { return mClickThrough; }

	virtual bool getClipExtent(Rect2& extent) { return mParent.isValid()? (static_cast<WeakReference<Button> >(mParent)).lock()->getClipExtent(extent): false; }

	static void setGlobalDownSound(Sample* sound) { mDownSound = sound; }
	static void setGlobalUpSound(Sample* sound) { mUpSound = sound; }

	// These should probably be in a gui manager class
	static void 					staticUpdate();
	static WeakReference<Button> 	getGuiObjectAtTouch();

	static void						clearHighlightedObject() { mHighlightedButton = WeakReference<Button> (); }

	static WeakReference<Button> 	getSelectedObject() { return mSelectedButton; }
	static WeakReference<Button> 	getHighlightedObject() { return mHighlightedButton; }
	static WeakReference<Button> 	getDraggingObject() { return mDraggingButton; }

	static void						setGlobalInputEnable(bool en);
	static bool						getGlobalInputEnable() { return mGlobalInputEnable; }

protected:
	void 			drawTex(float x, float y, float sc = 1.0f);
	void			drawGlow();

	int				mKeyCodeTrigger;

	static Sample*	mDownSound;
	static Sample*	mUpSound;

	Texture*		mTexture;

	bool			mGlowEnable;
	int 			mAlpha;

	TexturePage*	mTexturePage;
	int				mTexturePageIdx;

	TexturePage*	mSecondaryTexturePage;
	int				mSecondaryTexturePageIdx;

	Vec2			mDragOffs;
	Vec2			mTextOffs;
	bool			mDraggable;
	bool			mHighlightable;
	bool			mSmallDragReset;
	bool			mDragging;
	bool			mSelectable;
	bool			mClickThrough;

	Vec2			mOriginalPos;

	float			mShadowDistance;

	char			mText[256];

	int				mRed, mGreen, mBlue;

	int				mTextRed, mTextGreen, mTextBlue;

	bool			mWasClicked;

	int				mGlowRed, mGlowGreen, mGlowBlue;

	Vec2			mImageScale;

	float			mTextSize;

	bool			mInteractive;

	Texture*		mSecondaryTexture;
	int				mSecondaryX;
	int				mSecondaryY;
	float			mSecondaryScale;

	int				mSecondaryRed;
	int				mSecondaryGreen;
	int				mSecondaryBlue;
	int				mSecondaryAlpha;

	static WeakReference<Button>	mSelectedButton;
	static WeakReference<Button>	mHighlightedButton;
	static WeakReference<Button>	mDraggingButton;
	static int						mDefaultTextRed, mDefaultTextGreen, mDefaultTextBlue;
	static Rect2					sNoClipRect;
	static bool						mGlobalInputEnable;
};


class Frame : public Button
{
	ENTITY_IMPL(Frame, Button, 1);

public:
	static inline Reference<Frame> create(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent);

//	Frame(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)
//		: Entity(pos, size, zOrder, parent) { }
	virtual ~Frame() { }

	virtual void setup() { Button::setup(NULL); mSelectable = false; }

	virtual float getZOrder() { return Entity::getZOrder(); }

	virtual bool update() { return true; }
	virtual void render() {}

};

inline Reference<Frame> Frame::create(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)
{
	Reference<Frame> frame = new Frame(pos, size, zOrder, parent);
	frame->init(frame);
	frame->setup();

	return frame;
}


#endif
