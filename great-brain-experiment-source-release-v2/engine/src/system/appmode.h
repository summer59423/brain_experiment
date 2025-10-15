/*
 *  appmode.h
 *  Marble
 *
 *  Created by Neil Millstone on 16/05/2009.
 *  Copyright 2009 __MyCompanyName__. All rights reserved.
 *
 */

#ifndef _APPMODE_H_
#define _APPMODE_H_

#include <stdio.h>

class AppMode
{


public:
	AppMode();
	virtual ~AppMode();

	static void changeMode(AppMode * appMode) { mNextMode = appMode; }
	static AppMode* getNextMode() { return mNextMode; }

	static AppMode* resumeFromFile(FILE* file);

	virtual void	init() = 0;
	virtual void	load() { }
	virtual void	update() = 0;
	virtual void	render() = 0;

	virtual void	interruptionBegin() { }
	virtual void	interruptionEnd() { }
    
    virtual void    appSuspend() { }
    virtual void    appResume() { }

    virtual bool    isSavable() { return false; }
	virtual void	saveState(FILE* state) { }
	virtual void	restoreState(FILE* state) { }

protected:
	static AppMode*		mNextMode;
};


#endif
