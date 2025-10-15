#ifndef _VERTEXBUFFER_H_
#define _VERTEXBUFFER_H_

#include "base.h"
#include "graphics.h"
#include <vector>

template <class T>
class Buffer
{

public:
	Buffer(int maxSize = 0);
	virtual ~Buffer();

	void alloc(int size);

	void add(T el);
	void clear();

	T* getData() { return mData; }
	int getCount() { return mCount; }
	
protected:
	T*		mData;
	int		mCount;
	int		mMaxSize;
};

template <class T>
Buffer<T>::Buffer(int maxSize)
	: mCount(0), mData(NULL)
{
	alloc(maxSize);
}

template <class T>
Buffer<T>::~Buffer()
{
	if (mData)
	{
		delete mData;
	}
}

template <class T>
void Buffer<T>::alloc(int size)
{
	if (mData != NULL)
	{
		delete mData;
	}

	if (size == 0)
	{
		mData = NULL;
	}
	else
	{
		mData = new T[size];
        mMaxSize = size;
	}
}

template <class T>
void Buffer<T>::clear()
{
	if (mData != NULL)
	{
		delete mData;
		mData = NULL;
	}

	mCount = 0;
	mMaxSize = 0;
}

template <class T>
void Buffer<T>::add(T el)
{
	ASSERT(mCount != mMaxSize);
	mData[mCount++] = el;
}


class VertexBuffer
{

public:
	enum eVertexTypeFlags
	{
		VERTEX_POSITION =		0x0001,
		VERTEX_TEX_COORDS =		0x0002,
		VERTEX_COLOUR =			0x0004
	};

	enum ePolyType
	{
		POLY_TYPE_TRIANGLES = 0,
		POLY_TYPE_LINES
	};

	VertexBuffer(ePolyType polyType, int flags, int numVerteces);
	virtual ~VertexBuffer();

	void setTexture(Texture* tex) { mTexture = tex; }

	void setBufferColour(float red, float green, float blue, float alpha);
	void clearBufferColour();

	void addPosition(Vec2 pos);
	void addTexCoords(Vec2 tex);
	void addColour(float red, float green, float blue, float alpha);

	void nextPrimitive();

	void clearVerteces();
	int getPolyCount() { return mPolyCount; }

	void render();

protected:
	Texture*				mTexture;
	ePolyType				mPolyType;
	int						mVertexFlags;
	int						mPolyCount;

	Buffer<float>			mPosition;
	Buffer<float>			mTexCoord;
	Buffer<float>			mColour;

	bool					mUseBufferColour;
	float					mBufferRed, mBufferGreen, mBufferBlue, mBufferAlpha;
};

#endif
