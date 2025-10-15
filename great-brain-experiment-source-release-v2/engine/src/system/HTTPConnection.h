//
//  HTTPConnection.h
//  MarbleNew
//
//  Created by Neil Millstone on 22/12/2012.
//
//

#ifndef _HTTPCONNECTION_H_
#define _HTTPCONNECTION_H_

#include <string>
#include <map>
#ifdef __WIN32__
#include "neon-0.29.6/src/ne_basic.h"
#endif

#ifdef __ANDROID__
#include "jnifunction.h"
#include <vector>
#endif

class HttpConnection;
class TiXmlDocument;

class HttpConnectionHandler
{
public:
    virtual void httpConnectionFailed(HttpConnection& conn, std::string error) = 0;
    virtual void httpConnectionSucceeded(HttpConnection& conn, void* data, int dataSize) = 0;
    virtual void httpConnectionCancelled(HttpConnection& conn) = 0;
};

class HttpConnection
{
public:
    enum eState
    {
        STATE_IDLE,
        STATE_CONNECTING,
        STATE_FAILED,
        STATE_CANCELLED,
        STATE_SUCCEEDED
    };
    
    
    HttpConnection(std::string url, HttpConnectionHandler* handler = NULL, int timeOut = 20);
    virtual ~HttpConnection();

    void    setHandler(HttpConnectionHandler& handler) { mHandler = &handler; }

    void    connect();
    void    cancel();

    bool    hasFinished() const { return mState != STATE_CONNECTING && mState != STATE_IDLE; }
	std::string getErrorMessage() const { return mErrorMessage; }

	void	addParameter(std::string name, std::string value);
	void	addParameter(std::string name, int value);
	void	addParameter(std::string name, float value);

    void*   getResponseData() const { return (void *) mResultString.c_str(); }
    std::string getResponseDataAsString() const { return mResultString; }
    TiXmlDocument* getResponseDataAsXML() const;
    
    int     getResponseDataSize() const { return mResponseDataSize; }
    eState  getState() const { return mState; }

    void    connectionFailed(std::string errorMessage, std::string url);
    void    connectionSucceeded(void* data, int size);

	static std::string urlEncode(std::string str);

	static void	staticInit();			///< Call once on entry to initialise HTTP stack
	static void	staticDestroy();		///< Call once on exit to termianate HTTP stack
	
	void showDebugInfo();

protected:


	typedef std::pair<std::string, std::string> StringPair;
	typedef std::map<std::string, std::string>	StringMap;


    HttpConnectionHandler*      mHandler;
    std::string                 mUrl;
    int                         mTimeOut;
    bool                        mFinished;
    int                         mResultCode;
    eState                      mState;
	std::string					mResultString;
    int                         mResponseDataSize;
	std::string					mErrorMessage;
	StringMap					mParams;

	std::string					mFullUrl;

    
#ifdef __IPHONE__
    id                          mDelegate;
    NSMutableURLRequest*        mRequest;
    NSURLConnection*            mConnection;
#endif

#ifdef __WIN32__
	static const int			DEFAULT_PORT = 80;

	ne_session*					mSession;
	ne_request*					mRequest;

	static int httpResponseReader(void* userData, const char* buf, size_t length);
	static DWORD WINAPI threadFunc(LPVOID param);
	void performTransfer();

	HANDLE						mThreadHandle;

	bool						mCallSuccess;
	bool						mCallFailure;

#endif

#if __ANDROID__
	static std::vector<HttpConnection*>		mHttpConnectionList;
	JNIFunction*							mConnectFunc;
	int										mTag;
	static int								mNextTag;

public:
	int										getTag() { return mTag; }
	static std::vector<HttpConnection*>&	getConnectionList() { return mHttpConnectionList; }

protected:
#endif

};


#endif /* defined(__MarbleNew__HTTPConnection__) */
