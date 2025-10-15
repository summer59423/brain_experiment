#ifndef _RESOURCEMANAGER_H_
#define _RESOURCEMANAGER_H_

#include "base.h"
#include "singleton.h"
#include "resource.h"
#include "linkedlist.h"
#include "inifile.h"



const int rsc_const[16] = {1, 3, 7, 15, 31, 63, 127, 255,
							511, 1023, 1, 5, 9, 13, 23, 87};


//const int rsc_const[16] = {1, 1, 1, 4095, 8191, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1};

#define RSC_CAST(s) ((char *) (s))


#define RSC_15(s) (*(RSC_CAST(s) + 15) == '\0'? 0: (*(RSC_CAST(s) + 15) * rsc_const[15]))
#define RSC_14(s) (*(RSC_CAST(s) + 14) == '\0'? 0: (*(RSC_CAST(s) + 14) * rsc_const[14]) + RSC_15(s))
#define RSC_13(s) (*(RSC_CAST(s) + 13) == '\0'? 0: (*(RSC_CAST(s) + 13) * rsc_const[13]) + RSC_14(s))
#define RSC_12(s) (*(RSC_CAST(s) + 12) == '\0'? 0: (*(RSC_CAST(s) + 12) * rsc_const[12]) + RSC_13(s))
#define RSC_11(s) (*(RSC_CAST(s) + 11) == '\0'? 0: (*(RSC_CAST(s) + 11) * rsc_const[11]) + RSC_12(s))
#define RSC_10(s) (*(RSC_CAST(s) + 10) == '\0'? 0: (*(RSC_CAST(s) + 10) * rsc_const[10]) + RSC_11(s))
#define RSC_9(s) (*(RSC_CAST(s) + 9) == '\0'? 0: (*(RSC_CAST(s) + 9) * rsc_const[9]) + RSC_10(s))
#define RSC_8(s) (*(RSC_CAST(s) + 8) == '\0'? 0: (*(RSC_CAST(s) + 8) * rsc_const[8]) + RSC_9(s))
#define RSC_7(s) (*(RSC_CAST(s) + 7) == '\0'? 0: (*(RSC_CAST(s) + 7) * rsc_const[7]) + RSC_8(s))
#define RSC_6(s) (*(RSC_CAST(s) + 6) == '\0'? 0: (*(RSC_CAST(s) + 6) * rsc_const[6]) + RSC_7(s))
#define RSC_5(s) (*(RSC_CAST(s) + 5) == '\0'? 0: (*(RSC_CAST(s) + 5) * rsc_const[5]) + RSC_6(s))
#define RSC_4(s) (*(RSC_CAST(s) + 4) == '\0'? 0: (*(RSC_CAST(s) + 4) * rsc_const[4]) + RSC_5(s))
#define RSC_3(s) (*(RSC_CAST(s) + 3) == '\0'? 0: (*(RSC_CAST(s) + 3) * rsc_const[3]) + RSC_4(s))
#define RSC_2(s) (*(RSC_CAST(s) + 2) == '\0'? 0: (*(RSC_CAST(s) + 2) * rsc_const[2]) + RSC_3(s))
#define RSC_1(s) (*(RSC_CAST(s) + 1) == '\0'? 0: (*(RSC_CAST(s) + 1) * rsc_const[1]) + RSC_2(s))
#define RSC(s)   (*(RSC_CAST(s) + 0) == '\0'? 0: (*(RSC_CAST(s) + 0) * rsc_const[0]) + RSC_1(s))

/*
#define RSC(s) ( ((*s + 7) + (*(s + 6) * 3) + (*(s + 5) * 7) + (*(s + 4) * 15)\
	+ (*(s + 3) * 31) + (*(s + 2) * 63) + (*(s + 1) * 127) + (*(s + 0) * 255))\
	& 0xFFFFFFFF)
*/

class HashTable;

// RAG: Could easily make this a template for a HashTable of other types too - each type T needs to just support a getHash() function
class HashTable
{
	static const int TABLE_BITS = 10;
	static const int TABLE_ENTRIES = 1024;

	static const int TABLE_MASK = (1 << TABLE_BITS) - 1;


public:
	class Iterator
	{
	
	public:
		void next();
		bool hasMore() { return mHasMore; }
		Resource* get() { return mItem->get(); }
	
	protected:
		Iterator(HashTable* ht);

		int							mTableEntry;
		LinkedListItem<Resource>*	mItem;
		HashTable*					mHashTable;
		bool						mHasMore;

		friend class HashTable;
	};

	HashTable();
	virtual ~HashTable();

	Iterator		getIterator() { return Iterator(this); }

	void 			set(Resource* res);
	Resource* 		get(int hash);
	LinkedList<Resource>* getGroup(int group);
	int getCount();
	void			deleteItemsWithGroup(int group);

protected:
	LinkedList<Resource>	mTable[TABLE_ENTRIES];

	friend class Iterator;

};


class ResourceLoader : public IniFileHandler
{

public:
	ResourceLoader(int group, const char* fname, bool delayLoad);
	virtual ~ResourceLoader();

	void load();

	// INI methods
	virtual bool processSection(const char* sectionName);
	virtual bool processNameValue(const char* sectionName, const char* name, const char* value);
	virtual bool processNameValue(const char* sectionName, const char* name, int value);

protected:
	void	loadResource();

	bool			mFirstResource;
	int				mGroup;

	int				mCurrentType;
	char			mCurrentName[32];
	char			mCurrentFilename[128];
	char			mCurrentParams[128];
	char*			mCustomData; // This is a passing pointer, the actual resource will own the data
	IniFile*		mIni;
	FILE*			mResourceFile;
	bool			mDelayLoad;
};

class ResourceManager : public Singleton<ResourceManager>
{
	friend class ResourceLoader;

protected:
	typedef Resource* (*LoadResourceCall)(const char* name, const char* params, bool delayLoad);

	typedef struct 
	{
		const char*			resourceTypeName;
		LoadResourceCall	loadResource;
	} ResourceType;


public:
	static const int NUM_GROUPS = 16;
	static const int NUM_RESOURCE_TYPES = 6;

	ResourceManager();
	virtual ~ResourceManager();


	void load(int group, const char* filename, bool delayLoad = false);
	void unload(int group);

	void unloadDataFromResourceGroup(int group);
	void reloadDataFromResourceGroup(int group);

	void report();

	void add(int group, Resource* resource);

	Resource* get(int hash) { return mTable.get(hash); }
	LinkedList<Resource>* getGroup(int group) { return mTable.getGroup(group); }

protected:

	static const ResourceType 	mResourceType[NUM_RESOURCE_TYPES];
	HashTable 					mTable;
};



#endif
