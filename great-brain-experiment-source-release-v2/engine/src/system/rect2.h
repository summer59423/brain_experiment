#ifndef _RECT2_H_
#define _RECT2_H_

#include "vector2.h"
#include <string>

class Rect2
{

public:
	Rect2() : mTL(Vec2(0, 0)), mBR(Vec2(0, 0)) { }
	Rect2(Vec2 tl, Vec2 br);

	void clipAgainst(Rect2 other);
	bool includesPoint(Vec2 point);

	const Vec2 getTopLeft() { return mTL; }
	const Vec2 getBottomRight() { return mBR; }

	void setTopLeft(Vec2 tl){ mTL = tl; }
	void setBottomRight(Vec2 br) { mBR = br; }

	std::string toString();

protected:
	Vec2	mTL;
	Vec2	mBR;
};


#endif
