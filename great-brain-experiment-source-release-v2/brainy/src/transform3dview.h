#include "base.h"
#include "graphics.h"

class Transform3DView
{
public:
	Transform3DView();
	
	void transformPoint(float worldX, float worldY, float worldZ, float size, Vec2& screenPos, float& pixelSize);

	void setWorldTransforms();
	void restoreTransforms();

	void drawGrid();
	void doCameraInput();

	void update();

	void setCamera(float yPos, float yRot);

	Vec2 draw3DSprite(Texture* tex, float x, float y, float z, float width, float height, int alpha = 255, int red = 255, int green = 255, int blue = 255);

protected:

	static int glhProjectf(float objx, float objy, float objz, float *modelview, 
		float *projection, int *viewport, float *wx, float *wy, float *wz);
	void calcWorldTransforms();

	float mViewYPos;
	float mViewYRot;

	float mModelViewMatrix[16];
	float mProjectionMatrix[16];

	bool mShowGrid;
};


