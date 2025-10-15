#ifndef _RESOURCE_H_
#define _RESOURCE_H_

#include "linkedlist.h"


#define RESOURCE_IMPL(res_type, type_id) \
	static res_type* getRes(int hash)\
	{\
		Resource* res = ResourceManager::getInstance()->get(hash);\
		if (res) { ASSERT_M(res->getType() == type_id, "Incorrect resource type %d (should have been %d)", res->getType(), type_id); }\
		return (res_type *) res;\
	}\
	static const int RESOURCE_TYPE = type_id;

//		if (res != NULL) { return static_cast<T *> (res); }\
//		printf("Res=\n");\
//		printf("Warning: Invalid resource id %d\n", hash);\
//	  return (T *) ResourceManager::getInstance()->get(hash)->get(); }\


class Resource : public LinkedListItem<Resource>
{
	friend class ResourceManager;
	friend class ResourceLoader;
	friend class HashTable;


public:
	Resource() : LinkedListItem<Resource>(*this), mCustomData(NULL), mIsResource(false), mParams(NULL),
		mFilename(NULL), mLoaded(false) { }

	virtual ~Resource() 
	{
		if (mCustomData)
		{
			delete [] mCustomData;
		}

		if (mParams)
		{
			free(mParams);
		}

		if (mFilename)
		{
			free(mFilename);
		}
	}
	
	int getHash() { return mHash; }
	char* getName() { return mName; }
	int getGroup() { return mGroup; }
	const char* getCustomData() { return mCustomData; }
	int getType() { return mType; }

	const char* getResourceFilename() { return mFilename; }
	const char* getResourceParams() { return mParams; }
	bool getResourceLoaded() { return mLoaded; }

	virtual bool supportsResourceReload() { return false; }
	virtual void unloadResource() { }
	virtual void reloadResource() { }
	virtual bool isResource() { return mIsResource; }

protected:
	void setResourceLoaded(bool en) { mLoaded = en; }
	
	void setHash(int hash) { mHash = hash; }
	void setName(char* name) { strncpy(mName, name, 16); }
	void setGroup(int group) { mGroup = group; }
	void setType(int type) { mType = type; }
	void setParams(const char* params) { ASSERT(mParams == NULL); mParams = (char *) malloc(strlen(params) + 1); strcpy(mParams, params); }
	void setFilename(const char* fname) { ASSERT(mFilename == NULL); mFilename = (char *) malloc(strlen(fname) + 1); strcpy(mFilename, fname); }
	void setIsResource(bool resource) { mIsResource = resource; }

	void setCustomData(const char* custom) { mCustomData = custom; }

										  
private:
	unsigned int	mHash;
	char			mName[16];
	int				mGroup;
	int				mType;
	bool			mIsResource;
	char*			mParams;
	char*			mFilename;
	bool			mLoaded;
	
	const char*		mCustomData; // If this is non-null then the resource owns the data and must delete[] it when done
};



#endif
