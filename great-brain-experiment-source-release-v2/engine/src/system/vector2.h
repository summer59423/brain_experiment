#ifndef _VECTOR2_H_
#define _VECTOR2_H_

#include <math.h>
#ifdef USE_BOX2D
#include "Box2D/Common/b2Math.h"
#endif

class Vec2
{

public:
	Vec2() { x = 0; y = 0; w = 1; }
	Vec2(float x, float y, float w = 1.0f) { this->x = x; this->y = y; this->w = w; }
#ifdef USE_BOX2D
	Vec2(b2Vec2& vec) { this->x = vec.x; this->y = vec.y; this->w = 1.0f; }
	Vec2(const b2Vec2& vec) { this->x = vec.x; this->y = vec.y; this->w = 1.0f; }
#endif
	~Vec2() { }

	Vec2 operator + (const Vec2& b) const { return Vec2(x + b.x, y + b.y); }
	Vec2 operator - (const Vec2& b) const { return Vec2(x - b.x, y - b.y); }
	Vec2 operator * (const Vec2& b) const { return Vec2(x * b.x, y * b.y); }
	Vec2 operator / (const Vec2& b) const { return Vec2(x / b.x, y / b.y); }

	Vec2 operator - (void) { return Vec2(-x, -y); }

	Vec2 operator += (const Vec2& b) { x += b.x; y += b.y; return *this; }
	Vec2 operator -= (const Vec2& b) { x -= b.x; y -= b.y; return *this; }
	Vec2 operator *= (const Vec2& b) { x *= b.x; y *= b.y; return *this; }
	Vec2 operator /= (const Vec2& b) { x /= b.x; y /= b.y; return *this; }

	void operator *= (float b) { x *= b; y *= b; }
	void operator /= (float b) { x /= b; y /= b; }

	Vec2 operator * (float b) const { return Vec2(x * b, y * b); }
	Vec2 operator / (float b) const { return Vec2(x / b, y / b); }

	float& operator [] (int idx) { if (idx == 0) return x; else if (idx == 1) return y; else return w; }

	float length() { return sqrtf(x * x + y * y); }
	float lengthSquared() { return x * x + y * y; }
	void normalise() { float len = length(); x /= len; y /= len; }

	float dot(const Vec2& b) { return (x * b.x) + (y * b.y); }

	bool operator== (Vec2& b) { return (x==b.x) && (y==b.y); }
	//bool operator!= (Vec2& b) { return (x!=b.x) || (y!=b.y); }
	bool operator!= (Vec2 b) { return (x!=b.x) || (y!=b.y); }
	
	// RAG: Some static helper methods
	static float length(const Vec2& vec) { return sqrtf(vec.x*vec.x + vec.y*vec.y); }
	
#ifdef USE_BOX2D
	b2Vec2 asB2Vec2() { return b2Vec2(x, y); }
#endif

	float x;
	float y;
	float w;
};


#endif
