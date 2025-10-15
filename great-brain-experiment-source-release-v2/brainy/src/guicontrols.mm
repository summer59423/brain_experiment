#include "base.h"
#include "guicontrols.h"
#include <vector>

Reference<SliderHandle> SliderHandle::create(Vec2 pos, Vec2 size, float min, float max, float step, int z, WeakReference<Entity> parent)
{
    Reference<SliderHandle> b(new SliderHandle(pos, size, z, parent));
    b->init(b);
    b->setup(min, max, step);
    return b;
}

void SliderHandle::setup(float min, float max, float step)
{
    Window::setup();

	mMin = min;
	mMax = max;
	mStep = step;
	setAlwaysUpdate(true);
	setAlwaysRender(true);
    setSelectable(true);
    setInteractive(true);
	
	mLeft = Vec2(0, 0);
	mRight = /*mParent.lock()->getWorldPos() +*/ mParent.lock()->getSize();
}

void SliderHandle::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mThis)
	{
		if (eventType == Button::EVENT_SELECT)
		{
			mLastPos = Vec2(Base::getTouchX(), Base::getTouchY());
			mExactPos = mPos;
		}
	}

	Entity::onEvent(object, classType, eventType, eventData);
}

void SliderHandle::setHandleTexture(Texture* tex)
{
	mTexture = tex;
	setSize(Vec2(tex->getScaledWidth(), tex->getScaledHeight()));
}

void SliderHandle::setValue(float value)
{
	float roundedValue = ((int) ((value + (mStep / 2.0f)) / mStep)) * mStep;

	roundedValue = CLAMP(roundedValue, mMin, mMax);

	mPos.x = roundedValue / (mMax - mMin) * (mRight.x - mTexture->getScaledWidth() - mLeft.x);

	mValue = mMin + roundedValue;
}

bool SliderHandle::update()
{
	if (mSelectedButton == mThis)
	{
		Vec2 offset = Vec2(Base::getTouchX(), Base::getTouchY()) - mLastPos;
		debugPrintf("Offset: %f, %f\n", offset.x, offset.y);
		mExactPos += offset;
		mLastPos = Vec2(Base::getTouchX(), Base::getTouchY());
		
		mPos = Vec2(mExactPos.x, mPos.y);
		
		float value = (mExactPos.x - mLeft.x) / (mRight.x - mTexture->getScaledWidth() - mLeft.x);
		value *= (mMax - mMin);

		float prev = mValue;

		setValue(value);		

		if (mValue != prev)
		{
			triggerEvent(EVENT_CHANGE_SELECTION, NULL);
		}

		if (!Base::isTouchDown())
		{
			deselect();
		}
	}

	return true;
}

void SliderHandle::render()
{
	mTexture->draw(getWorldPos().x, getWorldPos().y);
}


Reference<Slider> Slider::create(Vec2 pos, Vec2 size, float min, float max, float step, int z, WeakReference<Entity> parent)
{
    Reference<Slider> b(new Slider(pos, size, z, parent));
    b->init(b);
    b->setup(min, max, step);
    return b;
}

Slider::~Slider()
{
	EntityManager::getInstance()->remove(mHandle);
}

void Slider::setup(float min, float max, float step)
{
	mHandle = SliderHandle::create(Vec2(0, 0), mSize, min, max, step, getZOrder() + 1, mThis);
	mSlider = NULL;
	setSelectable(false);
	Window::setup();
}

void Slider::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if ((object == mHandle) && (eventType == SliderHandle::EVENT_CHANGE_SELECTION))
	{
		triggerEvent(EVENT_CHANGE_SELECTION, NULL);
	}

	Entity::onEvent(object, classType, eventType, eventData);
}

bool Slider::update()
{
	return true;
}

void Slider::render()
{
	Vec2 wp = getWorldPos();

	if (mSlider)
	{
		mSlider->draw(getWorldPos().x, getWorldPos().y);
	}

	if (mMinText != "")
	{
		float height = Font::getRes(RSC("kidprint"))->getStringHeight(mMinText.c_str()) * 0.6f - 10;
		Font::getRes(RSC("kidprint"))->draw(wp.x + 10, wp.y + getSize().y - height, mSize.x / 3.0f, mMinText.c_str(), 255, 0.55f, Font::ALIGN_LEFT, 32, 64, 32);
	}

	if (mMiddleText != "")
	{
		float height = Font::getRes(RSC("kidprint"))->getStringHeight(mMiddleText.c_str()) * 0.6f - 10;
		Font::getRes(RSC("kidprint"))->draw(wp.x + getSize().x / 2.0f, wp.y + getSize().y - height, mSize.x / 3.0f, mMiddleText.c_str(), 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);
	}

	if (mMaxText != "")
	{
		float height = Font::getRes(RSC("kidprint"))->getStringHeight(mMaxText.c_str()) * 0.6f - 10;
		Font::getRes(RSC("kidprint"))->draw(wp.x + getSize().x - 10, wp.y + getSize().y - height, mSize.x / 3.0f, mMaxText.c_str(), 255, 0.55f, Font::ALIGN_RIGHT, 32, 64, 32);
	}
}



Reference<SelectBox> SelectBox::create(Vec2 pos, Vec2 size, std::vector<SelectBoxOption> options, int z, WeakReference<Entity> parent)
{
    Reference<SelectBox> b(new SelectBox(pos, size, z, parent));
    b->init(b);
    b->setup(options);
    return b;
}

void SelectBox::setup(std::vector<SelectBoxOption> option)
{
	Window::setup();
    mState = STATE_CLOSED;
    mSelectedOption = NULL;
	mOption = option;
	mOptionTextSize = 0.7f;
	mOptionsPerColumn = -1;
	mSelectButton = Button::create(Vec2(0, 0), mSize, getZOrder() + 1, Texture::getRes(RSC("list192")),
            mThis);
	mSelectButton.lock()->setAlwaysUpdate(true);
	mSelectButton.lock()->setAlwaysRender(true);
    mSelectButton.lock()->setText("Choose");
	mSelectButton.lock()->setTextSize(mOptionTextSize);
    mSelectButton.lock()->setHighlightable(true);
	mSelectButton.lock()->setTextColour(32, 64, 32);
	setAlwaysRender(true);
	setAlwaysUpdate(true);
	setInteractive(true);
}

void SelectBox::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object.isValid() && (object == mSelectButton))
	{
		if (eventType == Button::EVENT_CLICK)
		{
			if (mState == STATE_CLOSED)
			{
				open();
			}
			else if (mState == STATE_OPEN)
			{
				setHighlighted();
				hideButtons();
				mState = STATE_CLOSED;
				mSelectButton.lock()->setTexture(Texture::getRes(RSC("list192")));
			}
		}	
	}
	
	if (object.isValid() && (object == mSelectButton))
	{
		if (eventType == Button::EVENT_HIGHLIGHT_END)
		{
			if (mState == STATE_OPEN)
			{
				hideButtons();
				mState = STATE_CLOSED;
				mSelectButton.lock()->setTexture(Texture::getRes(RSC("list192")));
			}
		}
	}
	
	
	if (eventType == Button::EVENT_CLICK)
	{
		int r;
		std::vector<WeakReference<Button> >::iterator p;
		for (r = 0, p = mButton.begin(); p != mButton.end(); p++, r++)
		{
			if (object.isValid() && (object == *p))
			{
				hideButtons();
				mState = STATE_CLOSED;
				mSelectButton.lock()->setTexture(Texture::getRes(RSC("list192")));
				setSelectedOption(mOption[r]);
				break;
			}
		}
	}
	
	Window::onEvent(object, classType, eventType, eventData);
}

void SelectBox::setSelectedOption(SelectBoxOption& opt, bool sendEvent)
{
	mSelectedOption = &opt;
	mSelectButton.lock()->setText(opt.title.c_str());

	if (sendEvent)
	{
		triggerEvent(EVENT_CHANGE_SELECTION, NULL);
	}
}

void SelectBox::setSelectedOptionByTag(void* tag, bool sendEvent)
{
	for (std::vector<SelectBoxOption>::iterator it = mOption.begin(); it != mOption.end(); it++)
	{
		if (it->tag == tag)
		{
			setSelectedOption(*it, sendEvent);
		}
	}
}

void SelectBox::showButtons()
{
	int y = mSize.y;
	int col = mOptionsPerColumn;
	
	//if (mOptionsPerColumn == -1)
	{
		mOptionsPerColumn = mOption.size();
	}

	int opt = 0;
	int xOffs = -mSize.x * ((mOption.size() / mOptionsPerColumn) - 1);

	int sizeY = mOption.size() >= mOptionsPerColumn? mOptionsPerColumn * mSize.y: mOption.size() * mSize.y;
	int offsY = 0;

	if (getWorldPos().y + sizeY > 960)
	{
		offsY = 960 - sizeY - getWorldPos().y;
	}


	for (std::vector<SelectBoxOption>::iterator p = mOption.begin(); p != mOption.end(); p++)
	{
		Vec2 pos = Vec2(xOffs + (mSize.x * (opt / mOptionsPerColumn)), 
			mSize.y * (opt % mOptionsPerColumn) + offsY);

		Reference<Button> button = Button::create(pos, mSize, 9, Texture::getRes(RSC("listitem")), mThis);

	    button->setText(p->title.c_str());
		button->setTextSize(mOptionTextSize);
		button->setTextColour(255, 255, 255);
		button->setAlwaysRender(true);
		button->setAlwaysUpdate(true);
	    mButton.push_back(button);
	    
	    y += mSize.y;
		opt++;
	}
}

void SelectBox::setOptions(std::vector<SelectBoxOption>* options)
{
	if (mState == STATE_OPEN)
	{
		hideButtons();
	}

	mOption = *options;

	if (mState == STATE_OPEN)
	{
		showButtons();
	}
}

void SelectBox::open()
{
	triggerEvent(EVENT_OPEN, NULL);
	setHighlighted();
	showButtons();
	mState = STATE_OPEN;
	mSelectButton.lock()->setTexture(Texture::getRes(RSC("listopen")));
}

void SelectBox::hideButtons()
{
	for (std::vector<WeakReference<Button> >::iterator p = mButton.begin(); p != mButton.end(); p++)
	{
		Reference<Button> button = (*p).lock();
		
		EntityManager::getInstance()->remove(button);
	}
	
	mButton.clear();
}

bool SelectBox::update()
{
	return true;
}

void SelectBox::render()
{

}




Reference<ScrollView> ScrollView::create(Vec2 pos, Vec2 scrollSize, Vec2 windowSize, eAxis axis, int z, WeakReference<Entity> parent)
{
    Reference<ScrollView> b(new ScrollView(pos, scrollSize, z, parent));
    b->init(b);
    b->setup(windowSize, axis);
    return b;
}

void ScrollView::setup(Vec2 windowSize, eAxis axis)
{
	Window::setup();	
	setAlwaysUpdate(true);
	setAlwaysRender(true);
	mInitialPos = mPos;
	mWindowSize = windowSize;
	setInteractive(true);
	setSelectable(true);
	mVelocity = Vec2(0, 0);
	mScrollAxis = axis;
	mDebugEnable = false;
	mTouchDown = false;
}

void ScrollView::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mThis)
	{
		if (eventType == Button::EVENT_SELECT)
		{
			mLastPos = Vec2(Base::getTouchX(), Base::getTouchY());
		}
		
		if (eventType == Button::EVENT_DESELECT)
		{
			Vec2 offset = Vec2(Base::getTouchX(), Base::getTouchY()) - mLastPos;
		}
	}

	Window::onEvent(object, classType, eventType, eventData);
}

void ScrollView::preChildRender(WeakReference<Entity> ent)
{
	Window::preChildRender(ent);

	Vec2 pos = Vec2(0, 0);
	if (mParent.isValid())
	{
		pos = mParent.lock()->getWorldPos();
	}
	
	pos += mInitialPos;
	
	Vec2 size = mWindowSize;
		
	// FIXME: GL needs to be moved somewhere central, also, this code assumes a 1:1 pixel mapping
	// so need to check on 3GS.

    // FIXME: This should be safe to do on all platforms, but iOS doesn't switch width and height round
    // when running in portrait, so it breaks.
#ifdef __SDL__
	float screenScale = (float) Base::getScreenHeight() / (float) Base::getVirtualScreenHeight();
#elif defined __ANDROID__
	float screenScale = Base::getPixelScale();
#elif defined __IPHONE__
    float screenScale = (float) (Base::getScreenHeight() - (Base::getScreenOffsetY() * 2.0f)) / (float) Base::getVirtualScreenWidth();
#endif

	
	float sc = (1.0f / Texture::getTextureResourceDrawScale()) * screenScale;

	Vec2 sco = Vec2(Base::getScreenOffsetX(), Base::getScreenOffsetY());
#ifdef __ANDROID__
	sco *= screenScale;
	sc *= Texture::getTextureResourceDrawScale();
#endif


//	debugPrintf("Screen params: %f %f %f %f %f\n", sco.x, sco.y, screenScale,(float) (Base::getScreenHeight() - (Base::getScreenOffsetY() * 2.0f)), (float) Base::getVirtualScreenHeight() );

#ifdef __ANDROID__

    glScissor(pos.x * sc + sco.x, (Base::getScreenHeight()) - ((pos.y + size.y) * sc) - sco.y, size.x * sc, size.y * sc);

#elif defined __IPHONE__
    if (Base::getOrientation() == Base::ORIENT_PORTRAIT_UPSIDE_DOWN)
    {    
        glScissor(Base::getScreenWidth() - ((pos.x + size.x) * sc + sco.x),
                  ((pos.y) * sc) + sco.y,
                  size.x * sc, size.y * sc);
    }
    else
    {
        glScissor(pos.x * sc + sco.x, (Base::getScreenHeight()) - ((pos.y + size.y) * sc) - sco.y, size.x * sc, size.y * sc);
    }
#else
    glScissor(pos.x * sc + sco.x, (Base::getScreenHeight()) - ((pos.y + size.y) * sc) - sco.y, size.x * sc, size.y * sc);
#endif
	glEnable(GL_SCISSOR_TEST);

	if (mDebugEnable)
	{
		glClearColor(0.0f, 1.0f, 0.0f, 1.0f);
		glClear(GL_COLOR_BUFFER_BIT);
	}
}

void ScrollView::postChildRender(WeakReference<Entity> ent)
{
	Window::postChildRender(ent);

	// FIXME: GL needs to be moved somewhere central
	glDisable(GL_SCISSOR_TEST);
}

void ScrollView::updateScroll()
{
	if (mScrollAxis == AXIS_Y)
	{	
		mScrollOffset.x = 0;
	}
	
	if (mScrollAxis == AXIS_X)
	{
		mScrollOffset.y = 0;
	}

	mScrollOffset.x = CLAMP(mScrollOffset.x, -(mSize.x - mWindowSize.x), 0);
	mScrollOffset.y = CLAMP(mScrollOffset.y, -(mSize.y - mWindowSize.y), 0);
	
	setPos(mInitialPos + mScrollOffset);
}

bool ScrollView::update()
{
	if (mSelectedButton == mThis)
	{
		Vec2 offset = Vec2(Base::getTouchX(), Base::getTouchY()) - mLastPos;
		mVelocity = offset;		
		mScrollOffset += offset;
		mLastPos += offset;

		if (!Base::isTouchDown())
		{
			deselect();
		}
	}
	else
	{
		mScrollOffset += mVelocity;
		mVelocity *= 0.75f;

		if (!mTouchDown && Base::isTouchDown())
		{
			mTouchDownPos = Vec2(Base::getTouchX(), Base::getTouchY());
			mTouchDown = true;
		}

		float distance = (mTouchDownPos - Vec2(Base::getTouchX(), Base::getTouchY()) ).length();

		if (mTouchDown && (distance > DRAG_SCROLL_DISTANCE))
		{
			setSelected();
		}
	}

	if (!Base::isTouchDown())
	{
		mTouchDown = false;
	}

	updateScroll();

	return true;
}

bool ScrollView::containsPoint(Vec2 pos) 
{
	Vec2 parent = mParent.isValid()? mParent.lock()->getWorldPos(): Vec2(0, 0);

	return (pos.x > parent.x + mInitialPos.x) && (pos.y > parent.y + mInitialPos.y) 
		&& (pos.x < parent.x + mInitialPos.x + mWindowSize.x) && (pos.y < parent.y + mInitialPos.y + mWindowSize.y);
}

bool ScrollView::getClipExtent(Rect2& clipExtent)
{
	Vec2 parent = mParent.isValid()? mParent.lock()->getWorldPos(): Vec2(0, 0);

	clipExtent.clipAgainst(Rect2(parent + mInitialPos, parent + mInitialPos + mWindowSize));

	if (mParent.isValid())
	{
		static_cast<WeakReference<Button> >(mParent).lock()->getClipExtent(clipExtent);
	}
	
	return true;
}


void ScrollView::render()
{

}



Reference<TextScrollView> TextScrollView::create(Vec2 pos, Vec2 windowSize, std::string text, int z, float textSize, WeakReference<Entity> parent)
{
    Reference<TextScrollView> b(new TextScrollView(pos, Vec2(0, 0), 5, parent));
    b->init(b);
    b->setup(windowSize, text, textSize);
    return b;
}

TextScrollView::~TextScrollView()
{
	delete mWrappedText;
}

void TextScrollView::setup(Vec2 windowSize, std::string text, float textSize)
{
	mString = text;	
   // int getStringHeight(const char* string, int maxWidth = 999, float scale = 1.0f);
    mTextSize = textSize;

	float height = Font::getRes(RSC("kidprint"))->getStringHeight(text.c_str(), windowSize.x - 20, mTextSize);

	// FIXME: Should be more flexible here with regard to font, size and border widths
	setSize(Vec2(windowSize.x, (height + 20) < windowSize.y? windowSize.y: height + 20));
	ScrollView::setup(windowSize, ScrollView::AXIS_Y);

	int textWidth;
	int textHeight;

	int allLineWidths[MAX_LINES];

	mWrappedText = (u16 *) malloc(16384);

	Font::getRes(RSC("kidprint"))->wordWrap(text.c_str(), mSize.x, textWidth, textHeight, NULL, mTextSize + 0.05f, allLineWidths, mWrappedText);

	u16* str = mWrappedText;

	int line = 0;

	mLine[line++] = str;

	while (*str)
	{
		if (*str == '\n')
		{
			*str = 0;

			mLine[line++] = str + 1;
		}

		str++;
	}

	mNumLines = line;
}

bool TextScrollView::update()
{
	ScrollView::update();
	return true;
}

void TextScrollView::render()
{
	ScrollView::render();

	int lineHeight = Font::getRes(RSC("kidprint"))->getStringHeight("", 999, mTextSize);

	int minY = mInitialPos.y - lineHeight;
	int maxY = mInitialPos.y + mWindowSize.y;

	for (int r = 0; r < mNumLines; r++)
	{
		int y = getWorldPos().y + 10 + (r * lineHeight) + 1;

		if ((y > minY) && (y < maxY))
		{
			Font::getRes(RSC("kidprint"))->draw(getWorldPos().x + 10, y, mSize.x - 20, NULL, 255, mTextSize, 0, 32, 64, 32, NULL, NULL, mLine[r]);
		}
	}
	

//	Font::getRes(RSC("kidprint"))->draw(getWorldPos().x + 10, getWorldPos().y + 10, mSize.x - 20, mString.c_str(), 255, 0.60f, 0, 32, 64, 32);
}


Reference<BounceImage> BounceImage::create(Vec2 pos, Vec2 size, Texture* tex, float time, int z, WeakReference<Entity> parent)
{
    Reference<BounceImage> b(new BounceImage(pos, size, z, parent));
    b->init(b);
    b->setup(time, tex, "");
    return b;
}

Reference<BounceImage> BounceImage::create(Vec2 pos, Vec2 size, std::string str, float time, int z, WeakReference<Entity> parent)
{
    Reference<BounceImage> b(new BounceImage(pos, size, z, parent));
    b->init(b);
    b->setup(time, NULL, str);
    return b;
}

Reference<BounceImage> BounceImage::create(Vec2 pos, Vec2 size, std::string str, float time, int red, int green, int blue, int z, WeakReference<Entity> parent)
{
    Reference<BounceImage> b(new BounceImage(pos, size, z, parent));
    b->init(b);
    b->setup(time, NULL, str, red, green, blue);
    return b;
}

BounceImage::~BounceImage()
{
}

void BounceImage::setup(float time, Texture* tex, std::string str, int red, int green, int blue)
{
	Window::setup();	
	mScale = 0.3f;
    mString = str;
	mVelocity = 0.4f;
	mAlpha = 0;
	mRunning = true;
	mDismissed = false;
	mIsTimed = time != -1;
	mUserScale = 1.0f;

	if (time != -1)
	{
		mTimer.setPeriod(time);
		mTimer.restart();
	}
	

	mTexture = tex;
    mSize = Vec2(0, 0);

	if ((red != -1) && (green != -1) && (blue != -1))
	{
		mTextRed = red;
		mTextGreen = green;
		mTextBlue = blue;
	}

    setSelectable(false);
	setAlwaysUpdate(true);
	setAlwaysRender(true);
}

void BounceImage::dismiss()
{
	mDismissed = true;
}

bool BounceImage::update()
{
	if (mRunning)
	{
		mScale += mVelocity;
		mVelocity -= 0.07f;

		if (mAlpha < 255)
		{
			mAlpha += 32;
		}

		if ((mVelocity < 0.0f) && (mScale <= 1.0f))
		{
			mRunning = false;
		}
	}

	if (mIsTimed && mTimer.isExpired())
	{
		mDismissed = true;
	}
		
	if (mDismissed)
	{
		mScale *= 0.95f;
		mAlpha -= 32;

		if (mAlpha <= 16)
		{
			return false;
		}
	}

	return true;
}

void BounceImage::render()
{
	//	void draw(float x, float y, int alpha = 255, float scale = 1.0f, int red = 255, int green = 255, int blue = 255);
	if (mTexture)
	{
		mTexture->draw(mPos.x - mTexture->getScaledWidth() * mScale / 2.0f * mUserScale, mPos.y - mTexture->getScaledHeight() * mScale / 2.0f * mUserScale, 
			mAlpha, mScale, mAlpha, mAlpha, mAlpha);
	}
	else
	{
		Font::getRes(RSC("kidprint"))->draw(mPos.x, mPos.y, 2000, mString.c_str(), mAlpha, mScale * 1.3f * mUserScale, Font::ALIGN_CENTRE | Font::ALIGN_MIDDLE, mTextRed, mTextGreen, mTextBlue);
	}
}



