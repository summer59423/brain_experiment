/*
 * Copyright (C) 2007 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */


package com.whitebatgames.brainyapp;

import android.app.Activity;
import android.app.AlertDialog;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.view.KeyEvent;
import android.view.WindowManager;

import java.io.File;

//import com.facebook.Session;

import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.app.AlertDialog;

public class GL2JNIActivity extends Activity {

    GL2JNIView mView;
    static GL2JNIActivity mActivity;
    boolean mPrimaryActivity = true;
	static String mResult = null;
    
    String mPushDataToSend = null;
    
	static int mCurrentMessage;

	public String mMovisensXSQuestion;
	public String mMovisensXSConfig;
	public boolean mMovisensXSRequired;
    
    public void sendPushData(String data)
    {
    	mPushDataToSend = data;
    }
    
    public String getPushData()
    {
    	return mPushDataToSend;
    }
    
    public void clearPushData()
    {
    	mPushDataToSend = null;
    }

    @Override protected void onCreate(Bundle icicle) {

    	{
    		// This case is when the app is starting up
	        mActivity = this;
	        mPrimaryActivity = true;
	        super.onCreate(icicle);
	        mView = new GL2JNIView(getApplication());
	        setContentView(mView);
	        
	    	Bundle b = getIntent().getExtras();

			if (b != null)
			{
				// MovisensXS support //

				final String question = b.getString("XS_question");
				final String config = b.getString("XS_config");
				final boolean required = b.getBoolean("XS_required");

				if (question != null || config != null)
				{
					System.out.println("question: " + question + "  config: " + config + "   required: " + required);
				}

				mMovisensXSQuestion = question;
				mMovisensXSConfig = config;
				mMovisensXSRequired = required;
//
				if (b.getString("google.message_id") != null)
				{
					mPushDataToSend = "message";
				}
			}
			else
			{
				Log.v ("mytag", "onCreate - bundle has NO extras");
			}
		}
    }
//////////////////////
    @Override protected void onPause() {
    	if (mPrimaryActivity)
    	{
	        super.onPause();
	        Audio.pauseAudio();
	        mView.onPause();
	    	mView.queueEvent(new Runnable() {
	    		public void run()
	    		{
	    			GL2JNILib.appPaused();
	    		}
	    	});
    	}
    }

    @Override protected void onResume() {
    	if (mPrimaryActivity)
    	{
	        super.onResume();
	        Audio.resumeAudio();
	        mView.onResume();
	    	mView.queueEvent(new Runnable() {
	    		public void run()
	    		{
	    			GL2JNILib.appResumed();
	    		}
	    	});
    	}
    }////////
    //////////////
    
    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event)  {
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.ECLAIR
                && keyCode == KeyEvent.KEYCODE_BACK
                && event.getRepeatCount() == 0) {
            // Take care of calling this method on earlier versions of
            // the platform where it doesn't exist.
            onBackPressed();
            return true;
        }
        
        if (keyCode == KeyEvent.KEYCODE_BACK)
        {
        	mView.queueEvent(new Runnable() {
        		public void run()
        		{
        			GL2JNILib.setKeyInput(0, true);
        		}
        	});
        }

        return super.onKeyDown(keyCode, event);
    }
    
    public boolean onKeyUp(int keyCode, KeyEvent event) {
    	if (keyCode == KeyEvent.KEYCODE_BACK)
    	{
        	mView.queueEvent(new Runnable() {
        		public void run()
        		{
        			GL2JNILib.setKeyInput(0, false);
        		}
        	});
    	}
    	return super.onKeyUp(keyCode, event);
    }
    
    @Override
    public void onBackPressed() {
        // This will be called either automatically for you on 2.0
        // or later, or by the code above on earlier versions of the
        // platform.
    	
    	//Share.share("You scored 0 point in blah.", "http://www.whitebat.co.uk", " http://www.thegreatbrainexperiment.com/images/icon_rounded_corners.png");
    	
        return;
    }
    
    public static void exit() {
		Audio.stopMusicTrack();

		try {
			Thread.sleep(500);
		} catch (Exception e) {

		}

		if (mResult != null) {
			Intent intent = new Intent();
			intent.putExtra("value", mResult);
			mActivity.setResult(RESULT_OK, intent);
			mActivity.finish();
			System.exit(0);
		} else {
			System.exit(0);
		}
	}
    
    
    public static GL2JNIActivity getActivity()
    {
    	return mActivity;
    }
    
    static Context getContext()
    {
    	return mActivity.getApplicationContext();
    }
    
    @Override
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
    }
    
    
    public static void showMessageBox(String title, String body, String buttonText, int messageId)
    {
    	if (mCurrentMessage != messageId)
    	{
	    	mCurrentMessage = messageId;
	    	
	    	AlertDialog dlg = new AlertDialog.Builder(mActivity).create();
	    	dlg.setTitle(title);
	    	dlg.setMessage(body);
	    	
	    	dlg.setButton(buttonText, new DialogInterface.OnClickListener() {
	            public void onClick(DialogInterface dialog, int which) {
	            	mCurrentMessage = -1;
	            }
	    	});
	    	
    		dlg.show();
    	}
    }
    
    public void sendPushData()
    {
		String pushData = GL2JNIActivity.getActivity().getPushData();
		
		if (pushData != null)
		{
			GL2JNILib.setPushNotificationData(pushData);
			GL2JNIActivity.getActivity().clearPushData();
		}
    }

	public void sendMovisensXSData()
	{
		if (mMovisensXSQuestion != null)
		{
			GL2JNILib.setMovisensXSData(mMovisensXSQuestion, mMovisensXSConfig, mMovisensXSRequired);
		}
	}

	public static void setMovisensXSResult(String result)
	{
		mResult = result;
		Log.d("White Bat Engine", "MovisensXS result was " + result);
	}

    
}
