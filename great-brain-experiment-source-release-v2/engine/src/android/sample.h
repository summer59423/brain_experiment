#ifndef _SAMPLE_H_
#define _SAMPLE_H_

#include "sound.h"
#include "resource.h"
#include "resourcemanager.h"

typedef unsigned int SoundHandle;


class SampleManager
{
public:
	static const int MAX_CHANNELS = 16;

	static void init();

	static int getSoundChannel(SoundHandle* handle = NULL);
	static void stopAllSounds();
	
	static SoundHandle makeSoundHandle(int channel);
	static void dispose(SoundHandle handle);
	static void setPlaybackRate(SoundHandle handle, float rate);
	static void setVolume(SoundHandle handle, float volume);
	static int getChannelFromHandle(SoundHandle handle);
	static void stop(SoundHandle handle);
    static void setPitch(SoundHandle handle, float pitch);
    
    static void update();
    
	static SoundHandle playFromSelection(const char* name, int numSelections, float volume = 1.0f, float pitch = 1.0f, bool returnHandle = false, bool looping = false);

protected:
	
	static JNIFunction*			getLoadFunc() { return mLoad; }
	static JNIFunction*			getPlayFunc() { return mPlay; }
	static JNIFunction*			getUnloadFunc() { return mUnload; }

	static JNIFunction*		mLoad;
	static JNIFunction*		mPlay;
	static JNIFunction*		mStopAll;
	static JNIFunction*		mStop;
	static JNIFunction*		mSetSoundVolume;
	static JNIFunction*		mSetSoundPitch;
	static JNIFunction*		mUnload;


	friend class Sample;
};



class Sample : public Resource
{

public:
	Sample(const char* filename);
    Sample(Sample& sample, float pitch);
	virtual ~Sample();

	SoundHandle play(float volume = 1.0f, float pitch = 1.0f, bool returnHandle = false, bool looping = false);

	RESOURCE_IMPL(Sample, 3);
	static Resource* loadResource(const char* fname, const char* params, bool delayLoad);

protected:
	void loadFromFile(const char* fname);

	int				mTag;
	static int		mNextTag;
};


#endif
