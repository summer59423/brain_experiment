/*
 *  inifile.h
 *  Marble
 *
 *  Created by Neil Millstone on 24/05/2009.
 *  Copyright 2009 __MyCompanyName__. All rights reserved.
 *
 */
#ifndef _INIFILE_H_
#define _INIFILE_H_

#include <stdio.h>

class IniFileHandler {
public:
	virtual bool processSection(const char* sectionName) = 0;
	virtual bool processNameValue(const char* sectionName, const char* name, const char* value) = 0;
	virtual bool processNameValue(const char* sectionName, const char* name, int value) = 0;
};

class IniFile {

public:
	IniFile(FILE* file, IniFileHandler* handler);

	void read();
	void read(IniFileHandler* handler);

	void createSection(const char* sectionName);
	void writeNameValue(const char* name, const char* value);
	void writeNameValue(const char* name, int value);

protected:
	bool readLine(char* str, int length);


	FILE*				mFile;
	IniFileHandler*		mHandler;
	char                mCurrentSection[256];
};

#endif
