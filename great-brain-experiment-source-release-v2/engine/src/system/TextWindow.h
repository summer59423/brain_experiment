#ifndef _TEXTWINDOW_H_
#define _TEXTWINDOW_H_

#include "base.h"
#include "button.h"


class Window : public Frame
{
	ENTITY_IMPL(Window, Frame, 204);

public:
	static Reference<Window> create(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent);

//	Frame(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)
//		: Entity(pos, size, zOrder, parent) { }
	virtual ~Window() { }

	virtual void setup() { Button::setup(NULL); mSelectable = false; }

	virtual float getZOrder() { return Entity::getZOrder(); }

	virtual bool update() { return true; }
	virtual void render();

};




class TextWindow : public Window
{
	ENTITY_IMPL(TextWindow, Window, 200);

public:
	static Reference<TextWindow> create(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent);

//	Frame(Vec2 pos, Vec2 size, float zOrder, WeakReference<Entity> parent)
//		: Entity(pos, size, zOrder, parent) { }
	virtual ~TextWindow();

	virtual void setup();

	virtual float getZOrder() { return Entity::getZOrder(); }

	virtual bool update() { return true; }
	virtual void render();

	bool isDismissed() { return mDismissed; }

	void onEvent(WeakReference<Entity> object, int classType, int eventType,
			void* eventData);

	void setText(const char* title, const char* description) { strcpy(mTitle, title); strcpy(mDesc, description); }
	void setButtonLabel(const char* label) { mButton->setText(label); }
	void show();
	void hide();
	
	void setGroupNum(int group);

protected:
	Reference<Button>		mButton;
	bool					mDismissed;
	char					mTitle[128];
	char					mDesc[512];
};




#endif /* TEXTWINDOW_H_ */
