#ifndef _SINGLETON_H_
#define _SINGLETON_H_

#include "base.h" // RAG: Needs this for the ASSERT macro

template<class T>
class Singleton
{
public:
	Singleton(T* t) { ASSERT(mInstance == NULL); mInstance = t; }
	virtual ~Singleton() { ASSERT(mInstance); mInstance = NULL; }

	static T* getInstance() { return mInstance; }
	static T& getRef() { return *mInstance; }

private:
	// copy constructor - made private so object cannot be copied
	Singleton(const Singleton&) { }

	// assignment operator - made private so object cannot be assigned
	Singleton& operator=(const Singleton&) { return *this; }

protected:
	static T* mInstance;
};

// Instantiate the static member
template <class T>
T* Singleton<T>::mInstance = NULL;


#endif
