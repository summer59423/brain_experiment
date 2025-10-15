
package com.whitebatgames.brainyapp;

import java.io.File;
import java.io.FileDescriptor;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

import android.content.Context;
import android.content.Intent;
import android.content.res.AssetFileDescriptor;
import android.content.res.AssetManager;
import android.net.Uri;
import android.os.Environment;
//////
public class FileSystem {
	
	static boolean mReadFromSDCard = false;
	static String SD_CARD_DATA_PATH = "/mnt/sdcard/";
	static final int MAX_OPEN_FILES = 50;
	static final int OUTPUT_FILE_ID = MAX_OPEN_FILES + 1;
	static InputStream[] mFile;
	static OutputStream mOutputFile;
	static AssetManager mAssetManager;
	///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	public static void init()
	{
		mFile = new InputStream[MAX_OPEN_FILES];
		
  		Context con = GL2JNIActivity.getContext(); 
   		mAssetManager = con.getAssets();
   		mOutputFile = null;
   		
   		SD_CARD_DATA_PATH = Environment.getExternalStorageDirectory().getAbsolutePath() + "/";
	}
	
	public static boolean isUsingAssets()
	{
		return !mReadFromSDCard;
	}
	
	public static AssetFileDescriptor openAssetFile(java.lang.String filename)
	{
		try
		{
			return mAssetManager.openFd(filename);
		}
		catch (IOException e)
		{
			System.out.println("Failed to open asset: " + filename);
			return null;
		}
	}

	public static FileDescriptor openDiskFile(java.lang.String filename)
	{
		try
		{
			return new FileInputStream(new File(SD_CARD_DATA_PATH + filename)).getFD();
		}
		catch (IOException e)
		{
			System.out.println("Failed to open file: " + filename);
			return null;
		}
	}
	
	private static int allocFileHandle()
	{
		int entry = -1;
		
		for (int r = 1; r < MAX_OPEN_FILES; r++)
		{
			if (mFile[r] == null)
			{
				entry = r;
			}
		}
		
		if (entry == -1)
		{
			System.out.println("Failed to open file, out of file handles.");
			return -1;		// Fail
		}

		return entry;
	}
	
	/////////////////////////////////////////////////////////////////////////////////////////
	public static int openFile(java.lang.String filename)
	{
		int entry = allocFileHandle();
		
		try
		{
			if (mReadFromSDCard)
			{
				mFile[entry] = new FileInputStream(new File(SD_CARD_DATA_PATH + filename));
			}
			else
			{
				mFile[entry] = mAssetManager.open(filename, AssetManager.ACCESS_RANDOM);
			}
		}
		catch (Exception e)
		{
			System.out.println("Asset manager exception: " + e);
		}
   		
   		if (mFile[entry] != null)
   		{
   			System.out.println("Opened file " + filename + " as file number " + entry + "!");
   			return entry + 1;		// Success
   		}
   		else
   		{
   			System.out.println("Failed to open file: " + filename);
   			return 0; 			// File not found?
   		}
	}
	
	public static int openUserData(java.lang.String filename, boolean text, boolean forWriting)
	{
		try 
		{
			if (forWriting)
			{
				if (mOutputFile != null)
				{
					System.out.println("Extreme warning: Output file already open!");
					return -1;
				}
				else
				{
					OutputStream out = GL2JNIActivity.getContext().openFileOutput(filename, 
							Context.MODE_PRIVATE);
					
					mOutputFile = out;
					
					return OUTPUT_FILE_ID;
				}
			}
			else
			{
				InputStream in = GL2JNIActivity.getContext().openFileInput(filename);
				
				int entry = allocFileHandle();
				
				if (entry != -1)
				{
					mFile[entry] = in;
				}
				
				return entry + 1;
			}
		}
		catch (FileNotFoundException e)
		{
			// Not sure why creating a file could throw this exception!
			System.out.println("openUserData: Exception " + e);
		}
		return 0;
	}

	public static byte[] read(int handle, int size)
	{
		int bytesRead = 0;
		byte[] res = new byte[size];
		
		if ((handle <= MAX_OPEN_FILES) && (handle > 0))
		{
			
			try
			{
				bytesRead = mFile[handle - 1].read(res, 0, size);
			}
			catch (IOException e)
			{
				System.out.println("Error while reading file!");
			}
				
			if (bytesRead != size)
			{
				if (bytesRead > 0)
				{
					byte[] temp = new byte[bytesRead];
					System.arraycopy(res, 0, temp, 0, bytesRead);
					res = temp;
				}
				else
				{
					res = new byte[0];
				}
			}
		}
		else if (handle == OUTPUT_FILE_ID)
		{
			System.out.println("Error: cannot read from output file");
		}
		else
		{
			System.out.println("Error: invalid file handle passed to read()");
		}
				
		return res;
	}
	
	public static void write(int handle, byte[] data)
	{
		if (handle == OUTPUT_FILE_ID)
		{
			try
			{				
				mOutputFile.write(data);
			}
			catch (IOException e)
			{
				System.out.println("Error during write(): " + e);
			}
		}
		else
		{
			System.out.println("Invalid file handle passed to write()");
		}
	}
	
	public static void close(int handle)
	{
		if (handle == OUTPUT_FILE_ID)
		{
			mOutputFile = null;
		}
		else
		{
			mFile[handle - 1] = null;
		}
	}
	
	
	// TODO: Needs to be moved somewhere else
	
	public static void openURL(String url)
	{
    	Intent i = new Intent(Intent.ACTION_VIEW);
    	i.setData(Uri.parse(url));
    	GL2JNIActivity.getActivity().startActivity(i);
	}
	
	// TODO: Needs to be moved somewhere else
	
	public static String getDeviceName()
	{
			return android.os.Build.MANUFACTURER + "/" + android.os.Build.DEVICE + "/" + android.os.Build.PRODUCT;
	}

}