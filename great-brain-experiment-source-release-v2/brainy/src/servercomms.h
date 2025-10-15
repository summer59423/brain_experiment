#ifndef _SERVERCOMMS_H_
#define _SERVERCOMMS_H_

#include <string>
#include <map>
#include "base.h"
#include "singleton.h"
#include "mainmode.h"
#include "httpconnection.h"
#include "tinyxml/TinyXML.h"

class StatsCompletionHandler
{
public:
	virtual void onGetStatsCompleted(bool success, HttpConnection& http) = 0;
};

class SubmitCompletionHandler
{
public:
	virtual void onSubmitGameDataCompleted(bool success, HttpConnection& http) = 0;
};

class KillRequestCompletionHandler
{
public:
	virtual void onKillRequestCompleted(bool success, HttpConnection& http) = 0;
};

class RegisterUserCompletionHandler
{
public:
	virtual void onRegisterUserCompleted(bool success, HttpConnection& http) = 0;
};

class CheckForMessagesCompletionHandler
{
public:
	virtual void onCheckForMessagesComplete(bool success, HttpConnection& http) = 0;
};


class ServerComms : public Singleton<ServerComms>, HttpConnectionHandler
{
public:
	static const int HTTP_TIME_OUT = 25;

	enum eOperation
	{
		OP_IDLE = 0,
		OP_SUBMIT_DATA = 1,
		OP_GET_STATS = 2,
		OP_KILL_REQUEST = 3,
		OP_REGISTER_USER = 4,
		OP_CHECK_FOR_MESSAGES = 5,

		OP_COUNT
	};

	static const char* mOperationName[OP_COUNT];

	typedef std::map<std::string, std::string>		ParamsMap;
	typedef std::pair<std::string, std::string>		ParamsEntry;

	ServerComms(std::string configFilename);
	virtual ~ServerComms();

	bool submitGameData(Game::eGameId gameId, float score, ParamsMap params, SubmitCompletionHandler* handler);
	void getGameStats(Game::eGameId gameId, int age, int gender, StatsCompletionHandler* handler);
	void submitKillRequest(KillRequestCompletionHandler* handler);
	void registerUser(RegisterUserCompletionHandler* handler);
	void checkForMessages(CheckForMessagesCompletionHandler* handler);

	virtual void httpConnectionFailed(HttpConnection& conn, std::string error);
    virtual void httpConnectionSucceeded(HttpConnection& conn, void* data, int dataSize);
    virtual void httpConnectionCancelled(HttpConnection& conn);

	bool isRunning() { return mRunning; }
    
    void cancel();

	void update();

protected:
	void loadConfig(std::string configFilename);
	void startComms();
	void addHttpParameters(ParamsMap params);
	void setNewUserInfo(TiXmlNode* node);
	void addDemographicParameters(HttpConnection* http);
	void addPushMessagingParameters(HttpConnection* http);


	struct Operation
	{
		std::string		url;
		ParamsMap		params;
		bool			debug;
	};

	Operation							mOperation[OP_COUNT];
	bool								mRunning;

	eOperation							mCurrentOperation;
	StatsCompletionHandler*				mStatsHandler;
	SubmitCompletionHandler*			mSubmitHandler;
	KillRequestCompletionHandler*		mKillRequestHandler;
	RegisterUserCompletionHandler*		mRegisterUserHandler;
	CheckForMessagesCompletionHandler*	mCheckForMessagesHandler;
	HttpConnection*						mHttp;

	bool								mNeedsSetUserInfo;
	int									mSetUserId;
	int									mSetKillCode;
	bool								mSetResubmitRegister;
};

#endif
