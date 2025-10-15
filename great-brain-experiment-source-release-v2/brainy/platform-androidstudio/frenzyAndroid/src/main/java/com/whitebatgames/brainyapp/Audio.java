

package com.whitebatgames.brainyapp;

import java.io.FileDescriptor;
import java.io.IOException;
import java.util.HashMap;
import java.util.Vector;

import android.content.res.AssetFileDescriptor;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.media.SoundPool;
import android.os.Build;

///////////////////////////////////////////////
public class Audio {
	
	static MediaPlayer mCurrentTrack;
	static SoundPool mSoundPool;
	static int[] mSoundIDMap;
	static int mCurrentTrackNum = -1;
	static boolean mCurrentTrackLoops = false;
	
	static Vector<Integer> mPlayingStreamIdNonLoop;
	static Vector<Integer> mPlayingStreamIdLoop;
	
	////////////////////////////////
	////////////////////////////////
	public static void playMusicTrack(int num, boolean loop)
	{
		stopMusicTrack();
		
		mCurrentTrack = new MediaPlayer();
		mCurrentTrackNum = num;
		mCurrentTrackLoops = loop;
		
		try {
			if (FileSystem.isUsingAssets())
			{
				AssetFileDescriptor file = FileSystem.openAssetFile("track" + num + ".mp3");
				mCurrentTrack.setDataSource(file.getFileDescriptor(), file.getStartOffset(), file.getLength());
			}
			else
			{
				FileDescriptor file = FileSystem.openDiskFile("track" + num + ".mp3");
				mCurrentTrack.setDataSource(file);
			}
			
			mCurrentTrack.prepare();
		}
		catch (IOException e)
		{
			System.out.println("Error playing track " + num);
		}
		
		mCurrentTrack.setLooping(loop);
		mCurrentTrack.start();
			
	}
	
	public static void pauseAudio()
	{
		if (mCurrentTrackNum != -1)
		{
			mCurrentTrack.stop();
		}
		
		mSoundPool.autoPause();
	}
	
	public static void resumeAudio()
	{
		if (mCurrentTrackNum != -1)
		{
			playMusicTrack(mCurrentTrackNum, mCurrentTrackLoops);
		}
		
		mSoundPool.autoResume();
	}
	
	//
	public static void stopMusicTrack()
	{
		if (mCurrentTrack != null)
		{
			mCurrentTrack.stop();
			mCurrentTrack = null;
			mCurrentTrackNum = -1;
		}
	}
	
	static int MAX_CHANNELS = 5;
	static final int MAX_SOUNDS = 256;
	
 
	
	public static void init()
	{
		mSoundPool = new SoundPool(MAX_CHANNELS, AudioManager.STREAM_MUSIC, 0);
		mSoundIDMap = new int[MAX_SOUNDS];
		
		mPlayingStreamIdNonLoop = new Vector<Integer>();
		mPlayingStreamIdLoop = new Vector<Integer>();
	}
	
	public static void load(int soundId, String filename)
	{
		int poolId;
		
		if (FileSystem.isUsingAssets())
		{
			AssetFileDescriptor file = FileSystem.openAssetFile(filename);
			poolId = mSoundPool.load(file.getFileDescriptor(), file.getStartOffset(), file.getLength(), 1);
		}
		else
		{
			FileDescriptor file = FileSystem.openDiskFile(filename);
			poolId = mSoundPool.load(file, 0, 300000, 1);
		}
		
		mSoundIDMap[soundId] = poolId;
	}
	
	public static void unload(int soundId)
	{
		int poolId = mSoundIDMap[soundId];
		mSoundPool.unload(poolId);
	}
	
	public static int play(int soundId, int volume, int pitch, boolean loop)
	{
		int poolId = mSoundIDMap[soundId];
		int streamId = mSoundPool.play(poolId, (float) ((float) (volume) / 256.0), (float) ((float) (volume) / 256.0f), 0, loop? -1: 0, (float) ((float) (pitch) / 256.0));
		
		if (loop)
		{
			mPlayingStreamIdLoop.add(Integer.valueOf(streamId));
			
			if (mPlayingStreamIdLoop.size() > MAX_CHANNELS)
			{
				mPlayingStreamIdLoop.remove(0);
			}
		}
		else
		{
			mPlayingStreamIdNonLoop.add(Integer.valueOf(streamId));
			
			if (mPlayingStreamIdNonLoop.size() > MAX_CHANNELS)
			{
				mPlayingStreamIdNonLoop.remove(0);
			}
		}
		
		return streamId;		
	}
	
	public static void stop(int streamId)
	{
		mSoundPool.stop(streamId);
	}
	//////////////
	public static void stopAll()
	{
		for (Integer i : mPlayingStreamIdLoop)
		{
			mSoundPool.stop(i);
		}
		
		for (Integer i : mPlayingStreamIdNonLoop)
		{
			mSoundPool.stop(i);
		}
		//////////
		mPlayingStreamIdNonLoop.clear();
		mPlayingStreamIdLoop.clear();
	}
	
	public static void setSoundVolume(int streamId, int volume)
	{
		mSoundPool.setVolume(streamId, (float) volume / 256.0f, (float) volume / 256.0f);
	}
	
	public static void setSoundPitch(int streamId, int pitch)
	{
		mSoundPool.setRate(streamId, (float) pitch / 256.0f);
	}

}