#ifndef _WMENDLEVEL_H_
#define _WMENDLEVEL_H_
#include "wmgame.h"


class Graph : public Window
{
	ENTITY_IMPL(Graph, Window, 309);

public:

	struct GraphPoint
	{
		Vec2		position;
		Texture*	texture;
		int			red;
		int			green;
		int			blue;
		// TODO: scale?  anim?

		GraphPoint(Vec2 pos, Texture* tex, int r = 255, int g = 255, int b = 255) 
				{ position = pos; texture = tex; red = r; green = g; blue = b; }

		void setColour(int r, int g, int b) { red = r; green = g; blue = b; }
	};

	static Reference<Graph>	create(Vec2 pos, Vec2 size, int z, WeakReference<Entity> parent);
	
	void					setup();

	void					setAxis(Texture* graphTex, Rect2 dataArea, Rect2 graphArea);
	void					setData(std::vector<GraphPoint> data);

	virtual bool			update();
	virtual void			render();


protected:
	std::vector<GraphPoint>	mData;
	Rect2					mDataArea;
	Rect2					mGraphArea;
	Texture*				mGraphTex;
};



class WMEndLevelWindow : public TransitionWindow
{
	ENTITY_IMPL(WMEndLevelWindow, TransitionWindow, 308);

public:

	static Reference<WMEndLevelWindow> create();

	virtual void			setup();

	virtual bool			update();
	virtual void			render();

	virtual void			onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData);


protected:
	WeakReference<Button>	mContinueButton;
	WeakReference<Graph>	mGraph;
};

#endif
