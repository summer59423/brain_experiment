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

// Wrapper for native library
//////
public class GL2JNILib {

     static {
    	 try
    	 {
    		 System.loadLibrary("gl2jni");
    	 }
    	 catch (Exception e)
    	 {
    		 System.out.println("Library loading exception: " + e.toString());
    	 }
     }
     //////////////////////////////////////////
     

    /**
     * @param width the current view width
     * @param height the current view height
     */
     ////
     public static native void init(int width, int height);
     public static native void update();
     public static native void render();
     public static native void endFrame();
     
     public static native void appPaused();
     public static native void appResumed();
     
     public static native void setTouch(boolean en, int x, int y, int pointerId);
     public static native void setKeyInput(int keyCode, boolean pressed);
     public static native void setCurrentTime(int timeMs);

     public static native void reloadOpenGLData();
     
     public static native void setAnnouncement(String message);
     
     public static native void httpConnectionFinished(int resultCode, String result, int tag);
     
     public static native void gcmRegistrationFinished(boolean success, String gcmToken);
     
     public static native void setPushNotificationData(String data);

     public static native void setMovisensXSData(String question, String config, boolean required);

}
////////////////////////////////