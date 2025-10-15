#ifndef _TILEMAP_H_
#define _TILEMAP_H_

#include "base.h"
#include "TinyXML/TinyXml.h"
#include "graphics.h"
#include "resource.h"

class TileMap;
class ObjectGroup;

class PropertyList
{
	static const int MAX_PROPERTIES = 16;
	static const int MAX_DATA = 512;

public:
	PropertyList();
	PropertyList(TiXmlNode* propertyNodeList);
	virtual ~PropertyList();

	void loadFromXML(TiXmlNode* node);

	void add(const char* name, const char* value);
	const char* get(const char* name, const char* def = NULL);
	float getFloat(const char* name, float def = 0.0f);
	int getInt(const char* name, int def = 0);

	void debugPrint();

protected:

	char	mBuffer[MAX_DATA];
	int		mBufferPos;

	char* 	mName[MAX_PROPERTIES];
	char* 	mValue[MAX_PROPERTIES];
	int		mNumProperties;
};

class Tile
{
public:
	Tile() { mIndex = 0; }
	Tile(int index) : mIndex(index) {  }

	u16 getIndex() { return mIndex; }
	void setIndex(u16 idx) { mIndex = idx; }

protected:
	u16 mIndex;
};

class TileLayer
{

public:
	static const char LINE_END_CHAR = ' ';
	static const char SEPERATOR_CHAR = ',';

	TileLayer(TileMap* tileMap, int width, int height);
	TileLayer(TileMap* tileMap, TiXmlNode* tmxTileLayerNode);
	virtual ~TileLayer();

	Tile* getTile(int x, int y) { return &mData[y * mWidth + x]; }
	char* getName() { return mName; }
	int getWidth() { return mWidth; }
	int getHeight() { return mHeight; }

	void draw(int gx, int gy, int width, int height);

	void setScroll(int x, int y) { mScrollX = x; mScrollY = y; }
	void setVisible(bool en) { mVisible = en; }
	bool isVisible() { return mVisible; }

	PropertyList* getProperties() { return &mProperties; }


protected:
	Tile*			mData;
	int				mWidth;
	int 			mHeight;
	TileMap*		mTileMap;
	char			mName[32];
	int				mScrollX;
	int				mScrollY;
	bool			mVisible;
	PropertyList	mProperties;
};


class TileSet : public Resource
{
	static const int MAX_TSX_SIZE = 16384;
	static const int MAX_TILES = 1024;

public:
	TileSet(TiXmlNode* tileSetNode);
	TileSet(const char* tsxFileName);
	virtual ~TileSet();

	Texture*		getTexture() { return mTexture; }
	TexturePage*	getTexturePage() { return mTexturePage; }

	RESOURCE_IMPL(TileSet, 5);
	static Resource* loadResource(const char* fname, const char* params, bool delayLoad);

	PropertyList*	getPropertiesForTile(int id) { return mTileProperties[id]; }

	static char*	getTileTexturePath() { return mTexturePath; }
	static void		setTileTexturePath(const char* path) { strcpy(mTexturePath, path); }

	float			getTileWidth() { return mImageTileWidth; }
	float			getTileHeight() { return mImageTileHeight; }

protected:
	void 			loadFromXML(TiXmlNode* xml);
	void 			loadFromFile(const char* tsxFileName);

	Texture*		mTexture;
	TexturePage*	mTexturePage;

	int 			mImageTileWidth;
	int 			mImageTileHeight;

	int				mImageWidth;
	int				mImageHeight;

	char			mTileImageFileName[128];
	unsigned int	mTransparentColour;

	PropertyList*	mTileProperties[MAX_TILES];

	PropertyList*	mProperties;

	static char		mTexturePath[256];
};


class MapObject
{
public:
	MapObject(ObjectGroup* owner, TiXmlNode* objectNode);
	virtual ~MapObject();

	char*	getName() { return mName; }
	char*	getType() { return mType; }

	int		getX() { return mX; }
	int		getY() { return mY; }

	int		getWidth() { return mWidth; }
	int		getHeight() { return mHeight; }

	PropertyList* 	getProperties() { return mProperties; }

	void			debugPrint();

	static void		setObjectScale(float scale) { mObjectScale = scale; }

protected:
	ObjectGroup*	mObjectGroup;
	PropertyList*	mProperties;

	char 			mName[64];
	char			mType[64];

	int				mX;
	int				mY;

	int				mWidth;
	int				mHeight;

	static float	mObjectScale;
};

class ObjectGroup
{

public:
	static const int MAX_MAP_OBJECTS = 1024;


	ObjectGroup(TileMap* owner, TiXmlNode* groupNode);
	virtual ~ObjectGroup();

	int 			getNumObjects() { return mNumObjects; }
	MapObject*		getObject(int idx) { return mObject[idx]; }
	MapObject*		getObject(const char* name);
	char*			getName() { return mName; }

	void			debugPrint();

	PropertyList*	getProperties() { return &mProperties; }


protected:
	TileMap*		mTileMap;
	MapObject*		mObject[MAX_MAP_OBJECTS];
	char			mName[64];
	int				mNumObjects;
	PropertyList	mProperties;

};


class TileMap : public Resource
{
	static const int MAX_TILE_LAYERS = 16;
	static const int MAX_OBJECT_GROUPS = 16;
	static const int MAX_TMX_SIZE = 512 * 1024;	///< Max size of TMX file!

public:
	TileMap();
	TileMap(const char* fname, TileSet** tileSet);	///< Loads tileset, store in double pointer
	TileMap(const char* fname, bool loadTileSet);		///< Loads and owns tileset if bool is true, otherwise no tileset at all
	TileMap(const char* fname, TileSet* tileSet);		///< Attaches external tileset
	virtual ~TileMap();


	void loadFromFile(const char* fname, TileSet** tileSet = NULL);


	void draw(int x, int y, int width, int height);

	static int		getRequiredAttributeInt(TiXmlElement* el, const char* name);
	static char*	getRequiredAttributeString(TiXmlElement* el, const char* name);

	TileSet*		getTileSet() { return mTileSet; }

	int				getCellWidth() { return mTileWidth; }
	int				getCellHeight() { return mTileHeight; }

	void			setScroll(int x, int y) { mScrollX = x; mScrollY = y; }

	TileLayer*		getTileLayer(int layer) { return mTileLayer[layer]; }
	TileLayer*		getTileLayer(char* name);

	ObjectGroup*	getObjectGroup(int number) { return mObjectGroup[number]; }
	ObjectGroup*	getObjectGroup(const char* name);

	void			setTileSet(TileSet* set) { ASSERT(mOwnsTileSet == false); mTileSet = set; }

	int				getFirstGid() { return mFirstGid; }


	RESOURCE_IMPL(TileMap, 4);
	static Resource*	loadResource(const char* fname, const char* params, bool delayLoad);

protected:

	TileLayer*		mTileLayer[MAX_TILE_LAYERS];
	ObjectGroup*	mObjectGroup[MAX_OBJECT_GROUPS];

	TileSet*		mTileSet;

	int 			mWidth;
	int 			mHeight;
	int 			mTileWidth;
	int 			mTileHeight;

	int				mScrollX;
	int				mScrollY;

	int				mFirstGid;

	bool			mOwnsTileSet;

};

#endif
