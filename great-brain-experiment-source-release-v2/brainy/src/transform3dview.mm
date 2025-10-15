#include "transform3dview.h"

static const float VIEW_Y_POS = 3.82f;
static const float VIEW_Y_ROTATION = 82.64f;

Transform3DView::Transform3DView()
{
	mViewYPos = VIEW_Y_POS;
	mViewYRot = VIEW_Y_ROTATION;	
	mShowGrid = false;

	calcWorldTransforms();
}

void Transform3DView::setCamera(float yPos, float yRot)
{
	mViewYPos = yPos;
	mViewYRot = yRot;
}

void Transform3DView::doCameraInput()
{
#if PLATFORM==WINDOWS
	if (Base::getKeyHeld(SDLK_w))
	{
		mViewYPos -= 0.03f;
	}

	if (Base::getKeyHeld(SDLK_s))
	{
		mViewYPos += 0.03f;
	}

	if (Base::getKeyHeld(SDLK_e))
	{
		mViewYRot -= 0.03f;
	}

	if (Base::getKeyHeld(SDLK_d))
	{
		mViewYRot += 0.03f;
	}

	if (Base::getKeyPressed(SDLK_g))
	{
		mShowGrid = !mShowGrid;
	}
#endif

	calcWorldTransforms();
}

void Transform3DView::drawGrid()
{
#if PLATFORM==WINDOWS
	setWorldTransforms();

	glDisable(GL_TEXTURE_2D);

	glBegin(GL_LINES);
	
	glColor4f(1.0f, 1.0f, 1.0f, 1.0f);

	for (float x = -10; x <= 10; x++)
	{
		glVertex3f(x, -1, 0);
		glVertex3f(x, -1, -20);
	}

	for (float z = 0; z >= -20; z--)
	{
		glVertex3f(-10, -1, z);
		glVertex3f(10, -1, z);
	}

	glEnd();

	glEnable(GL_TEXTURE_2D);

	restoreTransforms();
#endif
}

void Transform3DView::update()
{
	doCameraInput();
}

void Transform3DView::transformPoint(float worldX, float worldY, float worldZ, float size, Vec2& screenPos, float& pixelSize)
{
	GLint viewport[4];
	glGetIntegerv(GL_VIEWPORT, viewport);

	//viewport[0] = -Base::getVirtualOffsetX();
	viewport[0] = 0;
	//viewport[2] = Base::getVirtualScreenWidth() + Base::getVirtualOffsetX();
	viewport[2] = 640;//Base::getVirtualScreenWidth();

	//viewport[1] = -Base::getVirtualOffsetY();
	viewport[1] = 0;
	//viewport[3] = Base::getVirtualScreenHeight() + Base::getVirtualOffsetY();
	viewport[3] = 960;// Base::getVirtualScreenHeight();

	float x, y, z;
	float x2, y2, z2;

	float coords[3];
	coords[0] = worldX;
	coords[1] = worldY;
	coords[2] = worldZ;

	float radius = size;

	// get window coords based on 3D coordinates
	glhProjectf( coords[0], coords[1], coords[2],
				mModelViewMatrix, mProjectionMatrix, viewport,
				&x, &y, &z);

	glhProjectf( coords[0], coords[1], coords[2],
				mModelViewMatrix, mProjectionMatrix, viewport,
				&x, &y, &z);

	// get window coords based on 3D coordinates
	glhProjectf( coords[0] + radius, coords[1], coords[2],
				mModelViewMatrix, mProjectionMatrix, viewport,
				&x2, &y2, &z2);

	pixelSize = x2 - x;

	screenPos = Vec2(x, y);
}

int Transform3DView::glhProjectf(float objx, float objy, float objz, float *modelview, float *projection, int *viewport, float *wx, float *wy, float *wz)
{
  //Transformation vectors
  float fTempo[8];
  //Modelview transform
  fTempo[0]=modelview[0]*objx+modelview[4]*objy+modelview[8]*objz+modelview[12];  //w is always 1
  fTempo[1]=modelview[1]*objx+modelview[5]*objy+modelview[9]*objz+modelview[13];
  fTempo[2]=modelview[2]*objx+modelview[6]*objy+modelview[10]*objz+modelview[14];
  fTempo[3]=modelview[3]*objx+modelview[7]*objy+modelview[11]*objz+modelview[15];
  //Projection transform, the final row of projection matrix is always [0 0 -1 0]
  //so we optimize for that.
  fTempo[4]=projection[0]*fTempo[0]+projection[4]*fTempo[1]+projection[8]*fTempo[2]+projection[12]*fTempo[3];
  fTempo[5]=projection[1]*fTempo[0]+projection[5]*fTempo[1]+projection[9]*fTempo[2]+projection[13]*fTempo[3];
  fTempo[6]=projection[2]*fTempo[0]+projection[6]*fTempo[1]+projection[10]*fTempo[2]+projection[14]*fTempo[3];
  fTempo[7]=-fTempo[2];
  //The result normalizes between -1 and 1
  if(fTempo[7]==0.0)        //The w value
     return 0;
  fTempo[7]=1.0/fTempo[7];
  //Perspective division
  fTempo[4]*=fTempo[7];
  fTempo[5]*=fTempo[7];
  fTempo[6]*=fTempo[7];
  //Window coordinates
  //Map x, y to range 0-1
  *wx=(float) (fTempo[4]*0.5+0.5)*viewport[2]+viewport[0];
  *wy=(float) (fTempo[5]*0.5+0.5)*viewport[3]+viewport[1];

	// Flip y upside down!
  *wy = viewport[3] - *wy;

  //This is only correct when glDepthRange(0.0, 1.0)
  *wz=(float) (1.0+fTempo[6])*0.5;  //Between 0 and 1
  return 1;
}

void Transform3DView::setWorldTransforms()
{
	// Calculate the matrices for the 3D view
	glMatrixMode(GL_MODELVIEW);
	glPushMatrix();
	glLoadIdentity();
	glRotatef(mViewYRot, 1, 0, 0);
	glTranslatef(0, -mViewYPos, -4);

	glMatrixMode(GL_PROJECTION);
	glLoadIdentity();



	// FIXME: Better way to do this
#if PLATFORM==IPHONE
	glFrustumf(-6, 6, 0, 18, 3, 30);
#elif PLATFORM==ANDROID_OS
	glFrustumf(-6, 6, 0, 18, 3, 30);
#else
	glFrustum(-6, 6, 0, 18, 3, 30);
#endif	
}

void Transform3DView::restoreTransforms()
{
	// Put everything back the way it should be
	glMatrixMode(GL_MODELVIEW);
	glPopMatrix();

	Base::setupProjection();
}

Vec2 Transform3DView::draw3DSprite(Texture* tex, float x, float y, float z, float width, float height, int alpha, int red, int green, int blue)
{
	Vec2 tl, tr, bl, br, middle;
	float size;

	// TODO: This produces awful results due to lack of perpective correction.
	// Replace with a new draw3D call in Texture.
	transformPoint(x - width / 2, y, z - height / 2, 0, tl, size);
	transformPoint(x + width / 2, y, z - height / 2, 0, tr, size);
	transformPoint(x - width / 2, y, z + height / 2, 0, bl, size);
	transformPoint(x + width / 2, y, z + height / 2, 0, br, size);

	tex->draw(tl, tr, bl, br, alpha, 1.0f, red, green, blue);

	transformPoint(x, y, z, 0, middle, size);

	return middle;
}

void Transform3DView::calcWorldTransforms()
{
	setWorldTransforms();

	glGetFloatv(GL_MODELVIEW_MATRIX, mModelViewMatrix);
	glGetFloatv(GL_PROJECTION_MATRIX, mProjectionMatrix);

	restoreTransforms();
}


