#ifndef _MAT33_H_
#define _MAT33_H_

#include "vector2.h"

class Mat33
{

public:
	Mat33();
	virtual ~Mat33();

	float value(int x, int y) { return v[x][y]; }

	void clear(float val = 0.0f);
	void setIdentity();
	void setTranslate(Vec2 translate);
	void setRotate(float rotate);
	void setScale(float scale);
	void setScale(Vec2 scale);

	void applySVGTransform(char* transform);

	Vec2 operator * (Vec2 b);
	Mat33 operator * (Mat33 b);

	Mat33 inverse();

	void print();

protected:
	void applySVGTranslate(char* params);
	void applySVGRotate(char* params);
	void applySVGMatrix(char* params);
	void applySVGScale(char* params);

	float v[3][3];
};



#endif
