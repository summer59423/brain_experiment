#ifndef _TOUCHBUTTON_H_
#define _TOUCHBUTTON_H_

#include <string.h>
#include "Vector2.h"

class TouchButton;
class Font;
class Texture;
class SoundBank;

class ButtonHandler
{
public:
	virtual void onClick(TouchButton* button) = 0;
};

class TouchButton
{

public:
	static const int TIP_FRAME_COUNT = 200;

	TouchButton(int x, int y, int width, int height, const char* caption, ButtonHandler* handler);
	~TouchButton();

	virtual void update();
	virtual void render();

	void setText(const char* text);
	void setPosition(int x, int y) { mX = (int) x; mY = (int) y; }

	void setToggleMode(bool en) { mToggleMode = en; }
	void setToggled(bool en) { mToggled = en; }

	bool isDown() { return mDown; }

	void setCustomImage(bool en, Texture* image) { mCustomImageEnable = en; mCustomImage = image; }
	void setGlobalImageEnable(bool en) { mGlobalImageEnable = en; }
	void setGlobalSoundsEnable(bool en) { mGlobalSoundsEnable = en; }
	void setDownOffset(int offset) { mDownOffset = offset; }
	void setImageScale(float sc) { mImageScale = sc; }
	void setAlpha(int alpha) { mAlpha = alpha; }

	void setTipText(const char* text, Vec2 offset) { strcpy(mTipText, text); mTipOffset = offset; }
	void cancelTipText() { mTipTimer = -1; }
	void triggerTipText() { if (mTipTimer == -1) mTipTimer = 0; }

	int getX() { return mX; }
	int getY() { return mY; }
	int getWidth() { return mWidth; }
	int getHeight() { return mHeight; }

	static void callHandlers();

	static void setFont(Font* font) { sFont = font; }
	static void setTexture(Texture* tex) { sTexture = tex; }
	static TouchButton* getCurrentButton() { return sCurrentButton; }
	static void setMultiTouchMode(bool en) { sMultiTouch = en; }
	static void setInputEnable(bool en) { sInputEnable = en; }
	static void setDownSound(SoundBank* bank, int num) { mDownSoundBank = bank; mDownSoundNum = num; }
	static void setUpSound(SoundBank* bank, int num) { mUpSoundBank = bank; mUpSoundNum = num; }
	static void setDefaultImageScale(float sc) { mDefaultImageScale = sc; }

	static void clearCurrentButton();
	
protected:
	int		mX;
	int		mY;
	int		mWidth;
	int		mHeight;
	char	mCaption[256];
	bool	mDown;
	bool	mToggleMode;
	bool	mToggled;
	ButtonHandler* mHandler;
	float	mImageScale;

	int		mDownOffset;
	int		mAlpha;

	bool 	mCustomImageEnable;
	bool	mGlobalImageEnable;
	Texture* mCustomImage;

	bool	mGlobalSoundsEnable;

	char	mTipText[256];
	int		mTipTimer;
	Vec2	mTipOffset;

	static ButtonHandler* sHandler;
	static TouchButton* sButtonToHandle;
	static Font* sFont;
	static Texture* sTexture;
	static TouchButton* sCurrentButton;
	static bool sMultiTouch;
	static bool sInputEnable;
	
	static SoundBank* mDownSoundBank;
	static SoundBank* mUpSoundBank;
	static int mDownSoundNum;
	static int mUpSoundNum;
	static float mDefaultImageScale;
};

#endif
