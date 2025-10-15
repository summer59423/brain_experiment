#ifndef _LINKEDLIST_H_
#define _LINKEDLIST_H_


#include "base.h"


template <class T>
class LinkedListItem;


template <class T>
class LinkedList
{

public:
	LinkedList() : sFirst(NULL) { }
	virtual ~LinkedList() { }

	LinkedListItem<T>* getFirst() { return sFirst; }
	void setFirst(LinkedListItem<T>* first) { sFirst = first; }

	void debugPrint();

protected:
	LinkedListItem<T>* sFirst;
};




template <class T>
class LinkedListItem
{

public:
	LinkedListItem() { mInList = false; mItem = NULL; mPrev = NULL; mNext = NULL; }
	LinkedListItem(T& item) { mInList = false; mItem = &item; mPrev = NULL; mNext = NULL; mList = NULL; }
	virtual ~LinkedListItem() { removeFromList(); }

	LinkedListItem<T>* getNext() { return mNext; }
	LinkedListItem<T>* getPrev() { return mPrev; }

	T* get() { ASSERT(mInList); return mItem; }
	T& operator*() const { ASSERT(mInList); return *mItem; }
	T* operator->() const { ASSERT(mInList);  return mItem; }

	static void debugPrint();

	void addToList(T& item, LinkedList<T>& list);
	void removeFromList();
	bool isInList() { return mInList; }


private:
	LinkedListItem<T>* 	mNext;
	LinkedListItem<T>* 	mPrev;
	LinkedList<T>* 		mList;
	T*					mItem;

	bool 				mInList;
};


template <class T> inline void LinkedListItem<T>::addToList(T& item, LinkedList<T>& list)
{
	if (!mInList)
	{
		mList = &list;
		mItem = &item;

		mNext = list.getFirst();
		mPrev = NULL;

		list.setFirst(this);
		mInList = true;

		if (mNext)
		{
			mNext->mPrev = this;
		}

		ASSERT(mNext != this);
	}
}

template <class T> inline void LinkedListItem<T>::removeFromList()
{
	if (mInList)
	{
		if (mList->getFirst() == this)
		{
			mList->setFirst(mNext);

			if (mNext)
			{
				mNext->mPrev = NULL;
			}

			mNext = NULL;
			mPrev = NULL;
			mInList = false;
		}
		else
		{
			if (mNext)
			{
				mNext->mPrev = mPrev;
			}

			if (mPrev)
			{
				mPrev->mNext = mNext;
			}

			mPrev = NULL;
			mNext = NULL;
			mInList = false;
		}

		ASSERT(mNext != this);
	}
}

template <class T> inline void LinkedList<T>::debugPrint()
{
	LinkedListItem<T>* current = getFirst();

	while (current)
	{
		debugPrintf("%x ->", current);

		current = current->getNext();
	}

	debugPrintf(" -> NULL\n ");
}







template <class T>
class ObjectLinkedListItem;


template <class T>
class ObjectLinkedList
{

public:
	ObjectLinkedList() : sFirst(NULL) { }
	virtual ~ObjectLinkedList() { }

	ObjectLinkedListItem<T>* getFirst() { return sFirst; }
	void setFirst(ObjectLinkedListItem<T>* first) { sFirst = first; }

protected:
	ObjectLinkedListItem<T>* sFirst;
};




template <class T>
class ObjectLinkedListItem
{

public:
	ObjectLinkedListItem() { mInList = false; mItem = NULL; mPrev = NULL; mNext = NULL; }
	ObjectLinkedListItem(T& item) { mInList = false; mItem = item; mPrev = NULL; mNext = NULL; mList = NULL; }
	virtual ~ObjectLinkedListItem() { removeFromList(); }

	ObjectLinkedListItem<T>* getNext() { return mNext; }
	ObjectLinkedListItem<T>* getPrev() { return mPrev; }

	T get() { return mItem; }
	T& operator*() const { return *mItem; }
//	T* operator->() const { ASSERT(mInList);  return mItem; }

	static void debugPrint();

	void addToList(T& item, ObjectLinkedList<T>& list);
	void removeFromList();
	bool isInList() { return mInList; }

private:
	ObjectLinkedListItem<T>* 	mNext;
	ObjectLinkedListItem<T>* 	mPrev;
	ObjectLinkedList<T>*		mList;
	T							mItem;

	bool 						mInList;
};


template <class T> inline void ObjectLinkedListItem<T>::addToList(T& item, ObjectLinkedList<T>& list)
{
	if (!mInList)
	{
		mList = &list;
		mItem = item;

		mNext = list.getFirst();
		mPrev = NULL;

		list.setFirst(this);
		mInList = true;

		if (mNext)
		{
			mNext->mPrev = this;
		}

		ASSERT(mNext != this);
	}
}

template <class T> inline void ObjectLinkedListItem<T>::removeFromList()
{
	if (mInList)
	{

		if (mList->getFirst() == this)
		{
			mList->setFirst(mNext);

			if (mNext)
			{
				mNext->mPrev = NULL;
			}

			mNext = NULL;
			mPrev = NULL;
			mInList = false;
		}
		else
		{
			if (mNext)
			{
				mNext->mPrev = mPrev;
			}

			if (mPrev)
			{
				mPrev->mNext = mNext;
			}

			mPrev = NULL;
			mNext = NULL;
			mInList = false;
		}

		mItem.reset();
		ASSERT(mNext != this);
	}
}










template <class T>
class SelfRegisterLinkedList : public LinkedListItem<T>
{
public:
	SelfRegisterLinkedList() { LinkedListItem<T>::addToList(*((T *) this), sGlobal); }
	virtual ~SelfRegisterLinkedList() { LinkedListItem<T>::removeFromList(); }

	static LinkedList<T> getSelfRegisterList() { return sGlobal; }

private:
	static LinkedList<T> sGlobal;
};


// This is the declaration of the static.  Must be in the header file.
template <class T> LinkedList<T> SelfRegisterLinkedList<T>::sGlobal;


#endif
