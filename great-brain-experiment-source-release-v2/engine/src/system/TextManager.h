//
//  TextManager.h
//  PrideMac
//
//  Created by Richard Groves on 16/11/2011.
//  Copyright (c) 2011 . All rights reserved.
//
// System for indirecting text lookup to aid localisation

#ifndef _TEXTMANAGER_H_
#define _TEXTMANAGER_H_

#include <map>
#include <string>

#include "singleton.h"

class TextManager : public Singleton<TextManager>
{
public:
    enum Language
    {
        langEnGb,
        langDe
    };

	TextManager();

	const char* getText(const char* engTxt);
	const std::string& getText(const std::string& engTxt);
	Language getCurrentLanguage() { return mLanguage; }


protected:
	void loadStringList();
	std::string processString(const char* str);

	std::map<std::string, std::string> mLanguageMap;   // Maps the input key (the English text) to the localised
	Language mLanguage;
};



#endif
