package com.whitebatgames.brainyapp;

import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.URL;
import java.util.Iterator;
import java.util.Vector;
import java.io.BufferedInputStream;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.lang.String;

class ConnectionInfo
{
	int			 		tag;
	HttpURLConnection	conn;
	String				result;	
	boolean				cancel;
}

public class HttpConnection {
////////////////////////
	
	static Vector<ConnectionInfo>		mConnections = new Vector<ConnectionInfo>();
	static int							mCurrentId;
	
	static void connect(String urlString, int timeout, int tag) 
	{
		try {
			final URL url = new URL(urlString);
			
			final ConnectionInfo connInfo = new ConnectionInfo();
			connInfo.tag = tag;
			connInfo.conn = null;
			connInfo.cancel = false;
			mConnections.add(connInfo);
			
			new Thread() {
				public void run()
				{
					try {
						HttpURLConnection urlConnection = (HttpURLConnection) url.openConnection();
						connInfo.conn = urlConnection;
						connInfo.result = new String();
						
						
						InputStream in = new BufferedInputStream(urlConnection.getInputStream());
						BufferedReader br = new BufferedReader(new InputStreamReader(in, "UTF-8"));
						try
						{
							String inputLine;
							while (((inputLine = br.readLine()) != null) && (!connInfo.cancel))
							{
								connInfo.result += inputLine;
								connInfo.result += "\n";
							}
						}
						finally
						{
							urlConnection.disconnect();
						}
						
						if (!connInfo.cancel)
						{
							System.out.println("Http Finsished, result code " + urlConnection.getResponseCode() + 
									"\nResult data:\n" + connInfo.result);
							
							GL2JNILib.httpConnectionFinished(urlConnection.getResponseCode(),
									connInfo.result, connInfo.tag);						
						}				
						else
						{
							System.out.println("Http connection cancelled!");
						}
					} catch (IOException e) {
						System.out.println("Couldn't connect to url: " + url.toString());
						GL2JNILib.httpConnectionFinished(0, "", connInfo.tag);				
					}
					
				}//////////////
			}.start();
		
		} catch (MalformedURLException e) {
			System.out.println("Malformed url: " + urlString);
			e.printStackTrace();
		}		
	}
	
	static void cancel(int tag)
	{
		Iterator<ConnectionInfo> it = mConnections.iterator();
		
		ConnectionInfo connInfo;
		while ((connInfo = it.next()) != null)
		{
			if (connInfo.tag == tag)
			{
				connInfo.cancel = true;
				System.out.println("Cancelled http with tag " + tag);
				return;
			}
		}
		
		System.out.println("Cancel http fail: No http found with tag " + tag);		
	}
	
}
