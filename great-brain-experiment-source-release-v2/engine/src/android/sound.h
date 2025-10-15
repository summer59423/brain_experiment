/*
 *  sound.h
 *  Marble
 *
 *  Created by Neil Millstone on 08/05/2009.
 *  Copyright 2009 __MyCompanyName__. All rights reserved.
 *
 */
#ifndef _SOUND_H_
#define _SOUND_H_

#include "jnifunction.h"

class SoundBank {
	static const int MAX_SOUNDS = 256;
	static const int MAX_CHANNELS = 16;

	static SoundBank* mInstance;

public:
	SoundBank();
	virtual ~SoundBank();

	void load(int soundId, char* fname);
	void play(int soundId, float volume = 1.0f, float pitch = 1.0f);

protected:
	JNIFunction*		mLoad;
	JNIFunction*		mPlay;
};


#endif
