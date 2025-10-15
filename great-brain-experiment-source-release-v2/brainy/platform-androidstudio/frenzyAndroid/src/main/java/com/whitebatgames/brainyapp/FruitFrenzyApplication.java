package com.whitebatgames.brainyapp;

import android.app.Application;
import android.content.Context;
import android.os.Debug;
import android.util.Log;

public class FruitFrenzyApplication extends Application {


	static FruitFrenzyApplication mApp;
	
	public static FruitFrenzyApplication getApplication()
	{
		return mApp;
	}
	
	public void onCreate()
	{
		mApp = this;
	}	
	
	public void onDestroy()
	{
	}
}
