#ifndef _REFERENCE_H_
#define _REFERENCE_H_

//#define REF_DEBUG


template <class T>
class WeakReference;


template <class T>
class Reference
{
	friend class WeakReference<T>;

public:
	Reference();
	Reference(const Reference<T>& src);
	Reference(const WeakReference<T>& src);
	Reference(T* ptr);
	Reference(T* ptr, int* refCount, int* weakRefCount);

	template <class C>
	Reference(C* ptr);

	template <class C>
	Reference(const Reference<C>& src);

	~Reference();

	T& operator*() const { return *mObject; }
	T* operator->() const { return mObject; }
	T* get() const { return mObject; }

	Reference<T>& operator=(const Reference<T>& ref);
	Reference<T>& operator=(Reference<T>& ref);

	template<class C> bool operator==(WeakReference<C>& ref) { return mObject == ref.mObject; }
	bool operator==(Reference<T>& ref) { return mObject == ref.mObject; }
	bool operator!=(Reference<T>& ref) { return mObject != ref.mObject; }

	bool operator==(T* other) { return mObject == other; }
	bool operator!=(T* other) { return mObject != other; }

	int getRefCount() { return *mRefCount; }
	int getWeakRefCount() { return *mWeakRefCount; }

	int getWrc() { return (int) mWeakRefCount; }

	bool isValid() { return mObject != NULL; }

	void reset();

protected:

	template<class C> friend class Reference;
	template<class C> friend class WeakReference;

	T*		mObject;
	int*	mRefCount;
	int*	mWeakRefCount;
};


template <class T>
Reference<T>::Reference()
{
	mObject = NULL;
	mRefCount = NULL;
	mWeakRefCount = NULL;
}

template <class T>
Reference<T>::Reference(const Reference<T>& src)
{
	mObject = src.mObject;
	mRefCount = src.mRefCount;
	mWeakRefCount = src.mWeakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
}

template <class T>
Reference<T>::Reference(const WeakReference<T>& src)
{
	mObject = src.mObject;
	mRefCount = src.mRefCount;
	mWeakRefCount = src.mWeakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
}

template <class T>
Reference<T>::Reference(T* ptr)
	: mObject(ptr)
{
	mRefCount = new int;
	mWeakRefCount = new int;
	*mRefCount = 1;
	*mWeakRefCount = 0;
}

template <class T> template <class C>
Reference<T>::Reference(C* ptr)
{
	mObject = static_cast<T*> (ptr);
	mRefCount = new int;
	mWeakRefCount = new int;
	*mRefCount = 1;
	*mWeakRefCount = 0;
}


template <class T> template <class C>
Reference<T>::Reference(const Reference<C>& src)
{
	mObject = static_cast<T*> (src.mObject);
	mRefCount = src.mRefCount;
	mWeakRefCount = src.mWeakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
}


template <class T>
Reference<T>::Reference(T* ptr, int* refCount, int* weakRefCount)
{
	mObject = ptr;
	mRefCount = refCount;
	mWeakRefCount = weakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
}

template <class T>
Reference<T>::~Reference()
{
	if (mObject)
	{
		reset();
	}
}

template <class T>
void Reference<T>::reset()
{
	if (mObject)
	{
#ifdef REF_DEBUG
		printf("Reset! (%d,%d)\n", *mRefCount, *mWeakRefCount);
#endif
		ASSERT_MSG(*mRefCount > 0, "Invalid refcount!");
		(*mRefCount)--;

		if ((*mRefCount == 0) && (*mWeakRefCount == 0))
		{
			delete mRefCount;
			delete mWeakRefCount;
			mRefCount = NULL;
			mWeakRefCount = NULL;
#ifdef REF_DEBUG
			printf("Deleted ref objects\n");
#endif
		}
		else if (*mRefCount == 0)
		{
			delete mObject;
#ifdef REF_DEBUG
			printf("Deleted object\n");
#endif
		}

		mObject = NULL;
	}
}

template<class T>
Reference<T>& Reference<T>::operator=(const Reference<T>& ref)
{
	reset();

	mObject = ref.mObject;
	mRefCount = ref.mRefCount;
	mWeakRefCount = ref.mWeakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
#ifdef REF_DEBUG
	printf("Copying!");
#endif
	return *this;
}

template<class T>
Reference<T>& Reference<T>::operator=(Reference<T>& ref)
{
	reset();

	mObject = ref.mObject;
	mRefCount = ref.mRefCount;
	mWeakRefCount = ref.mWeakRefCount;

	if (mObject)
	{
		(*mRefCount)++;
	}
#ifdef REF_DEBUG
	printf("Copying!");
#endif
	return *this;
}


template<class A, class B>
bool operator==(WeakReference<A>& a, WeakReference<B>& b);


template <class T>
class WeakReference
{
public:
	WeakReference();
	WeakReference(const Reference<T>& src);
	WeakReference(const WeakReference<T>& src);

	template <class C>
	WeakReference(const Reference<C>& src);

	template <class C>
	WeakReference(const WeakReference<C>& src);

	~WeakReference();

	WeakReference<T>& 	operator=(const WeakReference<T>& ref);

	bool 			operator==(const WeakReference<T>& ref) { return mObject == ref.mObject; }
	bool 			operator!=(const WeakReference<T>& ref) { return mObject != ref.mObject; }

	bool			isValid() { return (mObject) && (*mRefCount > 0); }

	Reference<T>	lock() { ASSERT(isValid()); return Reference<T>(mObject, mRefCount, mWeakRefCount); }

	int 			getRefCount() { return *mRefCount; }
	int 			getWeakRefCount() { return *mWeakRefCount; }

	template<class A, class B> friend bool operator==(WeakReference<A>& a, WeakReference<B>& b);

	bool operator==(T* other) { return mObject == other; }
	bool operator!=(T* other) { return mObject != other; }

	void			reset();

protected:

	template<class C> friend class Reference;
	template<class C> friend class WeakReference;

	T*				mObject;
	int*			mRefCount;
	int*			mWeakRefCount;
};

template<class A, class B>
bool operator==(WeakReference<A>& a, WeakReference<B>& b)
{
	return a.mObject == b.mObject;
}


template <class T>
WeakReference<T>::WeakReference()
{
	mObject = NULL;
	mWeakRefCount = NULL;
	mRefCount = NULL;
}


template <class T>
WeakReference<T>::WeakReference(const Reference<T>& src)
{
	mObject = src.get();
	mWeakRefCount = src.mWeakRefCount;
	mRefCount = src.mRefCount;

	if (mObject)
	{
		(*mWeakRefCount)++;
#ifdef REF_DEBUG
		printf("weakref from ref! wrc=%x count=%d\n", mWeakRefCount, *mWeakRefCount);
#endif
	}
}

template <class T> template <class C>
WeakReference<T>::WeakReference(const Reference<C>& src)
{
	mObject = static_cast< T* > (src.get());
	mWeakRefCount = src.mWeakRefCount;
	mRefCount = src.mRefCount;

	if (mObject)
	{
		(*mWeakRefCount)++;
#ifdef REF_DEBUG
		printf("weakref from ref cast! wrc=%x count=%d\n", mWeakRefCount, *mWeakRefCount);
#endif
	}
}


template <class T> template <class C>
WeakReference<T>::WeakReference(const WeakReference<C>& src)
{
	mObject = static_cast< T* > (src.mObject);
	mWeakRefCount = src.mWeakRefCount;
	mRefCount = src.mRefCount;

	if (mObject)
	{
		(*mWeakRefCount)++;
#ifdef REF_DEBUG
		printf("weakref from weakref cast! wrc=%x count=%d\n", mWeakRefCount, *mWeakRefCount);
#endif
	}
}



template <class T>
WeakReference<T>::WeakReference(const WeakReference<T>& src)
{
	mObject = src.mObject;
	mWeakRefCount = src.mWeakRefCount;
	mRefCount = src.mRefCount;

	if (mObject != NULL)
	{
		(*mWeakRefCount)++;
#ifdef REF_DEBUG
		printf("WeakRef from weakRef...%d\n", *mWeakRefCount);
#endif
	}
}

template <class T>
WeakReference<T>::~WeakReference()
{
	reset();
}


template <class T>
void WeakReference<T>::reset()
{
	if (mObject)
	{
#ifdef REF_DEBUG
		printf("Delete weakRef...%d  (ref:%d)\n", *mWeakRefCount, *mRefCount);
#endif
		(*mWeakRefCount)--;
		mObject = NULL;

		// Last ref deleted, delete counters
		if ( (*mWeakRefCount == 0) && (*mRefCount == 0) )
		{
			delete mWeakRefCount;
			delete mRefCount;
#ifdef REF_DEBUG
			printf("deleted ref objects\n");
#endif
		}
	}
}

template <class T>
WeakReference<T>& WeakReference<T>::operator=(const WeakReference<T>& ref)
{
	reset();
	mObject = ref.mObject;
	mRefCount = ref.mRefCount;
	mWeakRefCount = ref.mWeakRefCount;

	if (mObject)
	{
		(*mWeakRefCount)++;
#ifdef REF_DEBUG
		printf("Assign weakRef...%d\n", *mWeakRefCount);
#endif
	}
	return *this;
}


#endif
