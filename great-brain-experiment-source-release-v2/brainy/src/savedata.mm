#include "base.h"
#include "savedata.h"



SaveData::SaveData()
	: Singleton<SaveData>(this)
{
	load();
}

SaveData::~SaveData()
{
	commit();
}

SaveData::Category* SaveData::getCategory(std::string name)
{
	for (std::vector<Category*>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		if (name.compare((*it)->name) == 0)
		{
			return *it;
		}
	}

	return NULL;
}

void SaveData::load()
{
	FILE* file = Base::fileOpenUserData("savedata.txt", false, false);

	if (file)
	{
		unsigned char* data = (unsigned char *) malloc(MAX_DATA_SIZE);

		int size = Base::read(file, MAX_DATA_SIZE, data);

		char* line = (char *) data;

		while (line != (char *) data + size)
		{
			char category[64];
			char key[64];
			char value[1024];
			int charCount;

			int res = sscanf((const char *) line, "{%[^}]}{%[^}]}{%[^}]}\n%n", category, key, value, &charCount);

			if (res == 0) 
			{
				break;
			}

			line += charCount;

			Category* cat = getCategory(category);
			
			if (cat == NULL)
			{
				// Create new category
				cat = new Category();
				cat->name = category;
				mData.push_back(cat);
			}

			cat->data.insert(std::pair<std::string, std::string>(key, value));
		}

		Base::close(file);
	}
}

void SaveData::commit()
{
	std::string output;

	for (std::vector<Category *>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		Category* cat = *it;

		for (std::map<std::string, std::string>::iterator entry = cat->data.begin(); 
			entry != cat->data.end(); ++entry)
		{
			std::pair<std::string, std::string> item = *entry;

			char str[1024 + 64 + 64];
			sprintf(str, "{%s}{%s}{%s}\n", cat->name.c_str(), item.first.c_str(), item.second.c_str());

			output += std::string(str);
		}
	}

	FILE* file = Base::fileOpenUserData("savedata.txt", false, true);

	if (file)
	{
		Base::write(file, output.size(), (void *) output.c_str());
		Base::close(file);
	}
	else
	{
		debugPrintf("Error: couldn't open file to save user data!\n");
	}
}

void SaveData::setCurrentCategory(std::string category)
{
	mCurrentCategory = getCategory(category);
}

std::string	SaveData::getValue(std::string key, std::string defaultValue)
{
	std::map<std::string, std::string>::iterator it = mCurrentCategory->data.find(key);
	
	if (it != mCurrentCategory->data.end())
	{
		return it->second;
	}
	else
	{
		return defaultValue;
	}
}

std::string	SaveData::getValue(std::string category, std::string key, std::string defaultValue)
{
	Category* cat = getCategory(category);

	if (cat)
	{
		std::map<std::string, std::string>::iterator it = cat->data.find(key);
		
		if (it != cat->data.end())
		{
			return it->second;
		}
		else
		{
			return defaultValue;
		}
	}
	else
	{
		return defaultValue;
	}
}

int	SaveData::getValueInt(std::string key, int defaultValue)
{
	char str[1024];
	sprintf(str, "%d", defaultValue);
	std::string def(str);

	return atoi(getValue(key, def).c_str());
}

int	SaveData::getValueInt(std::string category, std::string key, int defaultValue)
{
	char str[1024];
	sprintf(str, "%d", defaultValue);
	std::string def(str);

	return atoi(getValue(category, key, def).c_str());
}

float SaveData::getValueFloat(std::string key, float defaultValue)
{
	char str[1024];
	sprintf(str, "%f", defaultValue);
	std::string def(str);

	return atof(getValue(key, def).c_str());;
}


float SaveData::getValueFloat(std::string category, std::string key, float defaultValue)
{
	char str[1024];
	sprintf(str, "%f", defaultValue);
	std::string def(str);

	return atof(getValue(category, key, def).c_str());
}

void SaveData::setValue(std::string key, std::string value)
{
	mCurrentCategory->data.erase(key);
	mCurrentCategory->data.insert(std::pair<std::string, std::string>(key, value));	
}


void SaveData::setValue(std::string category, std::string key, std::string value)
{
	Category* cat = getCategory(category);

	if (cat == NULL)
	{
		// Create new category
		cat = new Category();
		cat->name = category;
		mData.push_back(cat);
	}

	cat->data.erase(key);
	cat->data.insert(std::pair<std::string, std::string>(key, value));
}


void SaveData::setValue(std::string key, const void* data, int dataSize)
{
    setValue(mCurrentCategory->name, data, dataSize);
}

void SaveData::setValue(std::string category, std::string key, const void * data, int dataSize)
{
    unsigned char * dataByte = (unsigned char *) data;
    
    std::string value("");
    
    for (int r = 0; r < dataSize; r++)
    {
        char str[4];
        sprintf(str, "%02x", dataByte[r]);
        value += str;
    }
    
    setValue(category, key, value);
}

void SaveData::removeValue(std::string category, std::string key)
{
	Category* cat = getCategory(category);

	if (cat)
	{
		cat->data.erase(key);
	}
}


void SaveData::setValueInt(std::string key, int value)
{
	char str[32];
	sprintf(str, "%d", value);
	setValue(key, str);	
}

void SaveData::setValueInt(std::string category, std::string key, int value)
{
	char str[32];
	sprintf(str, "%d", value);
	setValue(category, key, str);	
}

void SaveData::setValueFloat(std::string key, float value)
{
	char str[32];
	sprintf(str, "%f", value);
	setValue(key, str);	
}

void SaveData::setValueFloat(std::string category, std::string key, float value)
{
	char str[32];
	sprintf(str, "%f", value);
	setValue(category, key, str);	
}
