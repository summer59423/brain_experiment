#ifndef _GRAPHICS_H_
#define _GRAPHICS_H_

#include "base.h"
#include "inifile.h"
#include "resource.h"
#include "resourceretrieve.h"
#include "vector2.h"

#ifdef __ANDROID__
#define __LIBPNG__
#define __SUPPORT_RELOAD__
#endif

//#if PLATFORM == MAC
// Required for window resizing and swapping to/from full screen
#define __SUPPORT_RELOAD__
//#endif

#ifdef __SDL__
#ifndef __LIBPNG__
#define __LIBPNG__
#endif
#endif

#ifdef __LIBPNG__
#include "png.h"
#endif

#ifdef __SUPPORT_RELOAD__
//#include "linkedlist.h"
#include <list>
#endif

#define PI 3.1415927

#define DEBUG

#ifdef DEBUG
//#define GL_ERROR(statement) statement; if (glGetError() != GL_NO_ERROR) debugPrintf("\n******** GL Error %d! *******\n", glGetError());
#define GL_ERROR(statement) statement;
#else
#define GL_ERROR(statement) statement;
#endif

#define CLAMP(a, min, max) ((a) < (min)? (min): ((a) > (max)? (max): (a)))

class Texture : public Resource
{

	static const int MAX_FILENAME_LENGTH = 192;

    static const int VERTEX_BUFFER_SIZE = 40960;
    static const int COLOUR_BUFFER_SIZE = 40960 + 512;


	struct TgaHeader
	{
	    u8  identsize;          // size of ID field that follows 18 byte header (0 usually)
	    u8  colourmaptype;      // type of colour map 0=none, 1=has palette
	    u8  imagetype;          // type of image 0=none,1=indexed,2=rgb,3=grey,+8=rle packed

	    u8  colourmapstartlo;     // first colour map entry in palette
	    u8  colourmapstarthi;     // first colour map entry in palette

	    u8 colourmaplengthlo;    // number of colours in palette
	    u8 colourmaplengthhi;    // number of colours in palette

	    u8  colourmapbits;      // number of bits per palette entry 15,16,24,32

	    u8  xstartlo;           // image x origin
	    u8  xstarthi;

	    u8  ystartlo;             // image y origin
	    u8  ystarthi;             // image y origin

	    u8  widthlo;
            u8  widthhi;

	    u8  heightlo;
            u8  heighthi;

	    u8  bits;               // image bits per pixel 8,16,24,32
	    u8  descriptor;         // image descriptor bits (vh flip bits)

	    // pixel data follows header

	} 
#ifndef VISUALSTUDIO
	__attribute__ ((aligned (1)));
#else
	;
#endif

public:
    static const int MAX_HEIGHT 		= 4096;
	
	// Resource Manager
	RESOURCE_IMPL(Texture, 0);

	static Resource* loadResource(const char* fname, const char* params, bool delayLoad);
	bool supportsResourceReload() { return true; }
	void unloadResource();
	void reloadResource();


	/// Internal texture format types
	enum eFormat
	{
		FORMAT_RGBA32 = 0,			///< Standard 32 bit RGBA texture with alpha
		FORMAT_RGBA16 = 1,			///< 4444 RGBA texture with alpha
		FORMAT_ALPHA8 = 2,			///< Alpha-only 8-bit per pixel format (useful for fonts)
		FORMAT_ALPHA4 = 3			///< Alpha-only 4-bit per pixel format
	};

	/// File formats for loading from disk
	enum eFileFormat
	{
		FILE_FORMAT_PNG = 0,		///< Currently is supported from memory buffers
		FILE_FORMAT_TGA,			///< Currently unsupported from memory buffers
		FILE_FORMAT_RAW				///< Currently unsupported from memory buffers

	};
	
	
	Texture(int width, int height, bool upload = true, float drawScale = 1.0f, eFormat format = FORMAT_RGBA32);
	Texture(const char* fname, float drawScale = 1.0f, eFormat format = FORMAT_RGBA32, bool systemMemoryCopy = false, Base::ePathType pathType = Base::PATH_TYPE_TEXTURE, bool delayLoad = false);
	Texture(void* data, int length, eFileFormat fileFormat, float drawScale = 1.0f, eFormat format = FORMAT_RGBA32, bool systemMemoryCopy = false, Base::ePathType = Base::PATH_TYPE_TEXTURE);
	virtual ~Texture();

	void loadFromFile(const char* fname, eFormat format = FORMAT_RGBA32, Base::ePathType pathType = Base::PATH_TYPE_TEXTURE);
	void loadFromTGA(const char* fname, Base::ePathType pathType = Base::PATH_TYPE_TEXTURE);
	void loadFromPNG(const char* fname, eFormat format = FORMAT_RGBA32, Base::ePathType pathType = Base::PATH_TYPE_TEXTURE);

	int getWidth() { return mWidth; }
	int getHeight() { return mHeight; }

	int getScaledWidth() { return (int) (mWidth * mDrawScale); }
	int getScaledHeight() { return (int) (mHeight * mDrawScale); }

	float getDrawScale() { return mDrawScale; }

	void captureFrameBuffer(int x, int y);

	void invalidate();

#ifdef __LIBPNG__
	void saveToPNG(const char* fname);

	static void errorFunc(png_structp png, const char* error);
	static void warningFunc(png_structp png, const char* warning);
	static void pngReadData(png_structp png_ptr, png_bytep data, png_size_t length);
	static void pngWriteData(png_structp png_ptr, png_bytep data, png_size_t length);
	void premultiplyAlpha();
#endif
	
	static unsigned long upperPowerOfTwo(unsigned long v);
	
#ifdef __SUPPORT_RELOAD__
	void reload();
#endif
	static void reloadAll();

	void setVerticalFlip(bool enable) { mVerticalFlip = enable; }

	void beginDrawBlock();
	void endDrawBlock();

	void rescaleTexture();

	bool hasSystemMemoryCopy() { return mData != NULL; }
	u32* getData() { ASSERT(mData); return mData; }

	u32 getScaledPixel(int x, int y) {
		ASSERT_MSG(mData != NULL, "No system memory image for getScaledPixel()");
		
		int px = ((float) x / (float) getDrawScale());
		int py = ((float) y / (float) getDrawScale());
		
	//	printf("px: %d, py: %d\n", px, py);

		px = CLAMP(px, 0, mWidth - 1);
		py = CLAMP(py, 0, mHeight - 1);

		return mData[py * mWidth + px];
	}

	void drawUnit(int alpha, float scale, int red, int green, int blue);
	void drawUnit(float s1, float t1, float s2, float t2, int alpha, float scale, int red = 255, int green = 255, int blue = 255);

	void drawSized(float s1, float t1, float s2, float t2, int alpha,
			float sizeX, float sizeY, int red, int green, int blue);

	void draw(float x1, float y1, float s1, float t1, float s2, float t2, int alpha = 255, float scale = 1.0f,
        int red = 255, int green = 255, int blue = 255);

	void draw(float x, float y, float width, float height, float s1 = 0.0f, float t1 = 0.0f, float s2 = 1.0f,
			float t2 = 1.0f, int alpha = 255, float scale = 1.0f, int red = 255, int green = 255, int blue = 255);

	void draw(float x, float y, int alpha = 255, float scale = 1.0f, int red = 255, int green = 255, int blue = 255);

	void draw(Vec2 p1, Vec2 p2, Vec2 p3, Vec2 p4, int alpha, float scale, int red, int green, int blue);

	
#ifdef __IPHONE__
	bool isCameraRollWriteFinished();
	void writeToCameraRoll(int x, int y, int width, int height);
#endif
	
#ifdef __LIBPNG__
	bool isCameraRollWriteFinished() { return true; }
	void writeToCameraRoll(int x, int y, int width, int height) { saveToPNG("cameraroll.png"); }
#endif
	

	static void setDrawTexTranslate(float xOffs, float yOffs, float xScale, float yScale, int screenWidth, int screenHeight)
		{ mDrawTexXOffs = xOffs; mDrawTexYOffs = yOffs; mDrawTexXScale = xScale; mDrawTexYScale = yScale; mScreenWidth = screenWidth; mScreenHeight = screenHeight; }

	static void setDrawTextureExtensionEnable(bool enable) { if (mDrawTexExtensionSupported) mDrawTexExtensionEnable = enable; }
	static void detectDrawTextureExtensionSupport();
	static bool isExtensionSupported(const char *extension);
	static void setScaleOnLoad(int scaleFactor) { mScaleOnLoad = scaleFactor; }
	static int getScaleOnLoad() { return mScaleOnLoad; }
	static void setTextureResourceDrawScale(float scale) { mTextureResourceDrawScale = scale; }
	static float getTextureResourceDrawScale() { return mTextureResourceDrawScale; }

	void upload();

	GLuint getOpenGLTextureID() { return mTextureId; }

	void loadFromPNGMemoryImage(const void* data, int length, eFormat format, Base::ePathType pathType);

protected:
	void createOpenGLTexture(bool upload = true, eFormat format = FORMAT_RGBA32);



	bool            mVerticalFlip;

	eFormat			mFormat;
	int             mWidth;
	int             mHeight;

	float			mUScale;
	float			mVScale;

	u32*            mData;

	GLuint          mTextureId;

    int             mMaxVertexes;
    int             mNumVertexes;
	GLfloat*        mVertexBuffer;
	GLfloat*        mTexCoordBuffer;

    int             mMaxColour;
    int             mNumColour;
	float*          mColourBuffer;

	float			mDrawScale;

#ifdef __SUPPORT_RELOAD__
	char			mFilename[MAX_FILENAME_LENGTH];
	bool			mInReloadList;						// True if this texture is in the reload lists
	static std::list<Texture*> msReloadList;			// List of textures with filenames that can be reloaded
#endif
	
	bool			mSystemMemoryCopy;

	static GLuint   mCurrentlyBoundTextureId;

	static bool		mDrawTexExtensionEnable;
	static bool		mDrawTexExtensionSupported;


	static float	mDrawTexXOffs;
	static float	mDrawTexYOffs;
	static float	mDrawTexXScale;
	static float	mDrawTexYScale;
	static int		mScreenWidth;
	static int		mScreenHeight;

	static int		mScaleOnLoad;
	static float	mTextureResourceDrawScale;

};

class RenderTarget : public Texture
{

public:
    RenderTarget(int width, int height, int viewportWidth, int viewportHeight);
    virtual ~RenderTarget();

    void clear();
    void startRender();
    void endRender();

	static void setDefaultRenderTarget(GLuint target) { mDefaultRenderTarget = target; }
protected:
    GLuint			mFrameBufferObject;

	static GLuint	mDefaultRenderTarget;
	
	int				mViewportWidth;
	int				mViewportHeight;
};

class TexturePage : public Resource
{


public:
	TexturePage(Texture* tex, int cellWidth, int cellHeight, int numX, int numY, float drawScale = 1.0f);
	virtual ~TexturePage();

	void drawCell(float x, float y, int cellNum, int alpha = 255, float scale = 1.0f);
	void drawCell(float x, float y, int cellNum, int alpha, float scale, int red, int green, int blue);
	void drawCell(float x, float y, int cellX, int cellY, int alpha = 255, float scale = 1.0f);
	void drawCell(float x, float y, int cellX, int cellY, int alpha, float scale, int red, int green, int blue);

	void drawCellScaleXY(float x, float y, int cellX, int cellY, int alpha, float scaleX, float scaleY, int red = 255, int green = 255, int blue = 255);
	void drawCellScaleXY(float x, float y, int cellNum, int alpha, float scaleX, float scaleY, int red = 255, int green = 255, int blue = 255);

	void drawCellUnit(int cellX, int cellY, int alpha, float scale);
	void drawCellUnit(int cellNum, int alpha, float scale);

	int getCellWidth() { return mCellWidth; }
	int getCellHeight() { return mCellHeight; }

	int getCellScreenWidth() { return (int) (mCellWidth * mDrawScale); }
	int getCellScreenHeight() { return (int) (mCellHeight * mDrawScale); }

	Texture* getTexture() { return mTexture; }
	int getDrawScale() { return mDrawScale; }

	// Resource Manager
	RESOURCE_IMPL(TexturePage, 1);
	static Resource* loadResource(const char* fname, const char* params, bool delayLoad);

protected:

	int	mCellWidth;
	int	mCellHeight;
	int	mCountX;
	int	mCountY;

	int	mCountTotal;

	float mDrawScale;

	Texture *mTexture;
};

class Font : public IniFileHandler, public Resource
{
public:
    enum Align
    {
        ALIGN_LEFT = 1,
        ALIGN_CENTRE = 2,
        ALIGN_RIGHT = 4,

        ALIGN_TOP = 8,
        ALIGN_MIDDLE = 16,
        ALIGN_BOTTOM = 32
    };

    RESOURCE_IMPL(Font, 2);
    static Resource* loadResource(const char* fname, const char* params, bool delayLoad);
	
	static const u16 TAG_IMAGE = 0x8000;

    Font(const char* textureFname, const char* iniFname, int kerning = 0, int bitmapScale = 1);
    virtual ~Font();

    int getStringWidth(const char* string, int maxWidth = 999, float scale = 1.0f);
    int getStringHeight(const char* string, int maxWidth = 999, float scale = 1.0f);

    u16* wordWrap(const char* str, int width, int& textWidth, int& textHeight, TexturePage* texturePage = NULL, float scale = 1.0f, int* allLineWidths = NULL, u16* wrappedText = NULL);
    void draw(int x, int y, int width, const char* string, int alpha = 255, float scale = 1.0f, u32 align = ALIGN_LEFT, int red = 255, int green = 255, int blue = 255, TexturePage* texturePage = NULL, int* texPageLookup = NULL, u16* wrappedText = NULL);

	void setSpaceWidth(int width);

	void setGlobalScale(float scale) { mGlobalScale = scale; }

    virtual bool processNameValue(const char* sectionName, const char* name, int value);
	virtual bool processNameValue(const char* sectionName, const char* name, const char* value);
	virtual bool processSection(const char* sectionName);

protected:
    struct CharacterSpec
    {
        int x;
        int y;
        int width;
        int height;
    };

    void loadFont(const char* textureFname, const char* iniFname);

    int                 mCharHeight;
    Texture*            mTexture;
    CharacterSpec       mCharacter[256];
    char                mLine[256];
    int					mKerning;
    float				mGlobalScale;
    int					mBitmapScale;

};




#endif
