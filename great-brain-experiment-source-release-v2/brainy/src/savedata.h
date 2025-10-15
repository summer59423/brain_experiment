#ifndef _SAVEDATA_H_
#define _SAVEDATA_H_

#include "base.h"
#include "singleton.h"
#include <map>
#include <vector>
#include <string>

class SaveData : public Singleton<SaveData>
{

public:
	struct Category
	{
		std::string								name;
		std::map<std::string, std::string>		data;
	};

	SaveData();
	virtual ~SaveData();

	static const int	MAX_DATA_SIZE = 16384;

	void			setCurrentCategory(std::string category);

	std::string		getValue(std::string key, std::string defaultValue);
	std::string		getValue(std::string category, std::string key, std::string defaultValue);

	int				getValueInt(std::string key, int defaultValue);
	int				getValueInt(std::string category, std::string key, int defaultValue);

	float			getValueFloat(std::string key, float defaultValue);
	float			getValueFloat(std::string category, std::string key, float defaultValue);

	void			setValue(std::string key, std::string value);
	void			setValue(std::string category, std::string key, std::string value);

	void			setValueInt(std::string key, int value);
	void			setValueInt(std::string category, std::string key, int value);

	void			setValueFloat(std::string key, float value);
	void			setValueFloat(std::string category, std::string key, float value);

    void            setValue(std::string key, const void* data, int dataSize);
    void            setValue(std::string category, std::string key, const void * data, int dataSize);

	void			removeValue(std::string category, std::string key);

	Category*		getCategory(std::string name);

	void			commit();
	
protected:
	void load();


	std::vector<Category*>		mData;
	Category*					mCurrentCategory;
};


#endif
