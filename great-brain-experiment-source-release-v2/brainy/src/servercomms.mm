#include "base.h"
#include "servercomms.h"
#include "easyxml.h"
#include "savedata.h"
#include "rh/rhgame.h"
#include <sstream>
#include "dataline.h"
#include "frontendwindows.h"

const char* ServerComms::mOperationName[OP_COUNT] = {"idle", "submitdata", "getstats", "killrequest", "registeruser", "checkmessages"};


ServerComms::ServerComms(std::string configFilename)
	: Singleton<ServerComms>(this), mHttp(NULL), mRunning(false), mNeedsSetUserInfo(false), mSetResubmitRegister(false)
{
	loadConfig(configFilename);
}

ServerComms::~ServerComms()
{
    if (mHttp)
    {
        delete mHttp;
    }
}

void ServerComms::addHttpParameters(ParamsMap params)
{
	for (ParamsMap::iterator it = params.begin(); it != params.end(); it++)
	{
		ParamsEntry ent = *it;
		mHttp->addParameter(ent.first, ent.second);
	}
}

void ServerComms::addPushMessagingParameters(HttpConnection* http)
{
#ifdef __IPHONE__
	http->addParameter("apntoken", SaveData::getInstance()->getValue("push", "token", ""));
#endif
#ifdef __ANDROID__
	http->addParameter("gcmtoken", SaveData::getInstance()->getValue("push", "token", ""));
#endif
#ifdef __WIN32__
	// On Windows, pretend you're an iphone
	http->addParameter("apntoken", SaveData::getInstance()->getValue("push", "token", ""));
#endif
}

void ServerComms::addDemographicParameters(HttpConnection* http)
{
	http->addParameter("gender", SaveData::getInstance()->getValueInt("demographic", "gender", -1));
	http->addParameter("nativelanguage", SaveData::getInstance()->getValueInt("demographic", "nativelanguage", -1));
	http->addParameter("age", SaveData::getInstance()->getValueInt("demographic", "age", -1));
	http->addParameter("education", SaveData::getInstance()->getValueInt("demographic", "education", -1));
	http->addParameter("happiness", SaveData::getInstance()->getValueInt("demographic", "happiness", -1));
	http->addParameter("location", SaveData::getInstance()->getValueInt("demographic", "location", -1));
    http->addParameter("devicetype", Base::getDeviceName());

	// Push notification parameters
	addPushMessagingParameters(http);

	// Location settings
    http->addParameter("latitude", SaveData::getInstance()->getValue("location", "lat", "0"));
    http->addParameter("longitude", SaveData::getInstance()->getValue("location", "long", "0"));
    http->addParameter("allowlocation", SaveData::getInstance()->getValue("location", "enable", "-1"));
}

#if PLATFORM==WINDOWS
#define WRITE_DATA_TO_FILE
#endif

bool ServerComms::submitGameData(Game::eGameId gameId, float score, ParamsMap params, SubmitCompletionHandler* handler)
{
	// Server comms features removed for source release
	return true;

#ifdef WRITE_DATA_TO_FILE
	time_t t = time(0);
	struct tm* now = localtime(&t);

	int userId = 0;

	if (Base::isOptionEnabled("id"))
	{
		userId = atoi(Base::getCommandLineOption("id").c_str());
	}

	char fname[512];
	sprintf(fname, "%04d_happy_%04d-%02d-%02d-%02d-%02d.csv", userId, 1900 + now->tm_year, now->tm_mon + 1, now->tm_mday, now->tm_hour, now->tm_min);

	std::string filename;

	if (Base::isOptionEnabled("dataout"))
	{
		filename = Base::getCommandLineOption("dataout") + "\\" + std::string(fname);
	}
	else
	{
		filename = fname;
	}

	FILE* file = Base::fileOpenUserData(filename.c_str(), true);
	
	if (file)
	{
		Base::close(file);
		
		file = Base::fileOpenUserData(filename.c_str(), true, true, true);
	}
	else
	{
		file = Base::fileOpenUserData(filename.c_str(), true, true, true);

		std::string data("");

		for (ParamsMap::iterator it = params.begin(); it != params.end(); it++)
		{
			std::pair<std::string, std::string> param = *it;

			data += param.first;

			data += ",";
		}

		data += "uid,altuserid\n";

		Base::write(file, data.length(), (unsigned char *) data.c_str());
	}

	std::string data("");

	for (ParamsMap::iterator it = params.begin(); it != params.end(); it++)
	{
		std::pair<std::string, std::string> param = *it;

		data += "\"" + param.second + "\"";

		data += ",";
	}

	if (SaveData::getInstance()->getValueInt("server", "userid", -1) != -1)
	{
		std::stringstream ss;

		ss << SaveData::getInstance()->getValueInt("server", "userid", -1);
		data += ss.str();
	}

	data += ",";

	std::stringstream ss;

	ss << userId;
	data += ss.str();
	

	data += "\n";

	Base::write(file, data.length(), (unsigned char *) data.c_str());

	Base::close(file);
#endif

	if (MainMode::getInstance()->isMovisensXSMode())
	{
		std::string data("");

		ParamsMap localParams(params);

		char str[32];
		sprintf(str, "%d", (int) score);
		localParams.insert(ParamsEntry("score", str));
		localParams.insert(ParamsEntry("appversion", "MovisensXS-12"));
		localParams.insert(ParamsEntry("timestarted", GameLoadWindow::getGameStartTimeStamp().asString()));
        localParams.insert(ParamsEntry("timesubmitted", TimeStamp::now().asString()));


		for (ParamsMap::iterator it = localParams.begin(); it != localParams.end(); it++)
		{
			std::pair<std::string, std::string> param = *it;

			data += param.first;

			data += ",";
		}

		data += "\n";

		for (ParamsMap::iterator it = localParams.begin(); it != localParams.end(); it++)
		{
			std::pair<std::string, std::string> param = *it;

			data += "\"" + param.second + "\"";

			data += ",";
		}

		debugPrintf("Movisens Data: '%s'", data.c_str());

        Base::setMovisensXSResult(data);

		return true;

	}
	else if (SaveData::getInstance()->getValueInt("config", "submit", 1) == 1)
	{
        if (mHttp)
        {
            delete mHttp;
        }

		mHttp = new HttpConnection(mOperation[OP_SUBMIT_DATA].url, this, HTTP_TIME_OUT);

		mHttp->addParameter("game", (int) gameId);
		mHttp->addParameter("score", score);
		mHttp->addParameter("timesplayed", SaveData::getInstance()->getValueInt(Game::getGameShortName(gameId), "numplays", 0));

#ifdef LAB_TEST_VERSION
		if (Base::isOptionEnabled("id"))
		{
			mHttp->addParameter("altuserid", Base::getCommandLineOption("id"));
		}
#endif
		if (SaveData::getInstance()->getValueInt("server", "userid", -1) != -1)
		{
			mHttp->addParameter("userid", SaveData::getInstance()->getValueInt("server", "userid", -1));
		}

		addDemographicParameters(mHttp);
               
		addHttpParameters(mOperation[OP_SUBMIT_DATA].params);
		addHttpParameters(params);

		mSubmitHandler = handler;

		mCurrentOperation = OP_SUBMIT_DATA;
		mRunning = true;

		startComms();

		return true;
	}
	else
	{
		return false;
	}
}

void ServerComms::getGameStats(Game::eGameId gameId, int age, int gender, StatsCompletionHandler* handler)
{
	// Server comms features removed for source release
	return;


	if (mHttp)
    {
        delete mHttp;
    }

	mHttp = new HttpConnection(mOperation[OP_GET_STATS].url, this, HTTP_TIME_OUT);

    mHttp->addParameter("devicetype", Base::getDeviceName());

	addHttpParameters(mOperation[OP_GET_STATS].params);
	mHttp->addParameter("game", (int) gameId);
	mHttp->addParameter("age", (int) age);
	mHttp->addParameter("gender", (int) gender);

	mStatsHandler = handler;

	mCurrentOperation = OP_GET_STATS;
	mRunning = true;

	startComms();
}

void ServerComms::registerUser(RegisterUserCompletionHandler* handler)
{
	// Server comms features removed for source release
	return;

	if (mHttp)
    {
        delete mHttp;
    }

	mHttp = new HttpConnection(mOperation[OP_REGISTER_USER].url, this, HTTP_TIME_OUT);

	addHttpParameters(mOperation[OP_REGISTER_USER].params);
	addDemographicParameters(mHttp);

	// If we've already got a userid, attach the uid and killcode to the request.  This
	// will cause the server to update the demographic data for the existing user.
	if (SaveData::getInstance()->getValueInt("server", "userid", -1) != -1)
	{
		mHttp->addParameter("userid", SaveData::getInstance()->getValue("server", "userid", "-1"));
		mHttp->addParameter("kc", SaveData::getInstance()->getValue("server", "killcode", "-1"));
	}

	mCurrentOperation = OP_REGISTER_USER;
	mRunning = true;

	mRegisterUserHandler = handler;

	startComms();
}

void ServerComms::checkForMessages(CheckForMessagesCompletionHandler* handler)
{
	// Server comms features removed for source release
	return;

	if (mHttp)
    {
        delete mHttp;
    }

	mHttp = new HttpConnection(mOperation[OP_CHECK_FOR_MESSAGES].url, this, HTTP_TIME_OUT);

	addHttpParameters(mOperation[OP_CHECK_FOR_MESSAGES].params);

	mHttp->addParameter("userid", SaveData::getInstance()->getValue("server", "userid", "-1"));
	mHttp->addParameter("kc", SaveData::getInstance()->getValue("server", "killcode", "-1"));

	addPushMessagingParameters(mHttp);

	mCurrentOperation = OP_CHECK_FOR_MESSAGES;
	mRunning = true;

	mCheckForMessagesHandler = handler;

	startComms();
}


void ServerComms::submitKillRequest(KillRequestCompletionHandler* handler)
{
	// Server comms features removed for source release
	return;

	if (mHttp)
    {
        delete mHttp;
    }
    
	mHttp = new HttpConnection(mOperation[OP_KILL_REQUEST].url, this, HTTP_TIME_OUT);

    mHttp->addParameter("devicetype", Base::getDeviceName());

	addHttpParameters(mOperation[OP_KILL_REQUEST].params);
	mHttp->addParameter("userid", SaveData::getInstance()->getValueInt("server", "userid", -1));
	mHttp->addParameter("killcode", SaveData::getInstance()->getValueInt("server", "killcode", -1));

	mKillRequestHandler = handler;

	mCurrentOperation = OP_KILL_REQUEST;
	mRunning = true;

	startComms();
}

void ServerComms::startComms()
{
	// Server comms features removed for source release
	return;

	mHttp->setHandler(*this);
	mHttp->connect();
}

void ServerComms::cancel()
{
	// Server comms features removed for source release
	return;

	if (mHttp)
    {
        debugPrintf("Cancelled server comms\n");
        mHttp->cancel();
    }
}

void ServerComms::httpConnectionFailed(HttpConnection& conn, std::string error)
{
#ifdef __SDL__
	if (mOperation[mCurrentOperation].debug)
	{
		mHttp->showDebugInfo();
	}
#endif

	switch (mCurrentOperation)
	{
		case OP_SUBMIT_DATA:
		{
			ASSERT(mSubmitHandler);

			mSubmitHandler->onSubmitGameDataCompleted(false, conn);
			break;
		}

		case OP_GET_STATS:
		{
			ASSERT(mStatsHandler);
			mStatsHandler->onGetStatsCompleted(false, conn);
			break;
		}

		case OP_KILL_REQUEST:
		{
			ASSERT(mKillRequestHandler);
			mKillRequestHandler->onKillRequestCompleted(false, conn);
			break;
		}

		case OP_REGISTER_USER:
		{
			if (mRegisterUserHandler)
			{
				mRegisterUserHandler->onRegisterUserCompleted(false, conn);
			}

			mSetResubmitRegister = true;

			break;
		}

		case OP_CHECK_FOR_MESSAGES:
		{
			ASSERT(mCheckForMessagesHandler);
			mCheckForMessagesHandler->onCheckForMessagesComplete(false, conn);		
			break;
		}
	}

	mRunning = false;
}

void ServerComms::update()
{
	// Server comms features removed for source release
	return;

	if (mNeedsSetUserInfo)
	{
        SaveData::getInstance()->setValueInt("server", "userid", mSetUserId);
        SaveData::getInstance()->setValueInt("server", "killcode", mSetKillCode);
        SaveData::getInstance()->setValueInt("server", "resubmitregister", 0);
        SaveData::getInstance()->commit();

		mNeedsSetUserInfo = false;
	}

	if (mSetResubmitRegister)
	{
        SaveData::getInstance()->setValueInt("server", "resubmitregister", 1);
        SaveData::getInstance()->commit();

		mSetResubmitRegister = false;
	}
}

void ServerComms::setNewUserInfo(TiXmlNode* node)
{
	// Server comms features removed for source release
	return;

	if (node)
    {
        TiXmlNode* userId = EasyXML::firstChildElementNamed(node, "userid", false);
        TiXmlNode* killCode = EasyXML::firstChildElementNamed(node, "killcode", false);

        if (userId && killCode)
        {
			// Store these and set them in the main thread where it's safe
			mSetUserId = atoi(EasyXML::getText(userId));
			mSetKillCode = atoi(EasyXML::getText(killCode));

			mNeedsSetUserInfo = true;
        }
    }
}

void ServerComms::httpConnectionSucceeded(HttpConnection& conn, void* data, int dataSize)
{
#ifdef __SDL__
	if (mOperation[mCurrentOperation].debug)
	{
		mHttp->showDebugInfo();
	}
#endif

	switch (mCurrentOperation)
	{
		case OP_REGISTER_USER:
		{
			TiXmlDocument* doc = conn.getResponseDataAsXML();
            
            if (doc && doc->Error() == 0)
            {
                TiXmlNode* registerUser = EasyXML::firstChildElementNamed(doc, "registeruser", false);

				TiXmlNode* error = EasyXML::firstChildElementNamed(registerUser, "error", false);

				if (error == NULL)
				{
					setNewUserInfo(registerUser);
				}
				else
				{
					mSetResubmitRegister = true;
				}
			}

			if (mRegisterUserHandler)
			{
				mRegisterUserHandler->onRegisterUserCompleted(true, conn);
			}

			break;
		}

		case OP_SUBMIT_DATA:
		{
			ASSERT(mSubmitHandler);

			TiXmlDocument* doc = conn.getResponseDataAsXML();
            
            if (doc && doc->Error() == 0)
            {
                TiXmlNode* submitScore = EasyXML::firstChildElementNamed(doc, "submitscore", false);
				setNewUserInfo(submitScore);
            }

			mSubmitHandler->onSubmitGameDataCompleted(true, conn);
			break;
		}

		case OP_GET_STATS:
		{
			ASSERT(mStatsHandler);
			mStatsHandler->onGetStatsCompleted(true, conn);
			break;
		}

		case OP_KILL_REQUEST:
		{
			ASSERT(mKillRequestHandler);
			mKillRequestHandler->onKillRequestCompleted(true, conn);
			break;
		}

		case OP_CHECK_FOR_MESSAGES:
		{
			ASSERT(mCheckForMessagesHandler);
			mCheckForMessagesHandler->onCheckForMessagesComplete(true, conn);
			break;
		}
	}

	mRunning = false;
}

void ServerComms::httpConnectionCancelled(HttpConnection& conn)
{
	mRunning = false;
}

void ServerComms::loadConfig(std::string fname)
{
	// Server comms features removed for source release
	return;

	TiXmlDocument* doc = EasyXML::createDocument(fname.c_str());
	doc->LoadFile();
	
	TiXmlNode* server = EasyXML::firstChildElementNamed(doc, "comms");
	TiXmlNode* operation = EasyXML::firstChildElementNamed(server, "operation");

	while (operation)
	{
		char* opName = (char *) EasyXML::getAttributeString(operation, "name");

		int opId = -1;

		for (int r = 0; r < OP_COUNT; r++)
		{
			if (!strcmp(opName, mOperationName[r]))
			{
				opId = r;
				break;
			}
		}

		if (opId == -1)
		{
			ASSERT_M(0, "Operation name '%s' not valid", opName);
			return;
		}
		else
		{
			mOperation[opId].url = std::string(EasyXML::getAttributeString(operation, "url"));
			mOperation[opId].debug = EasyXML::getAttributeBool(operation, "debug");

			TiXmlNode* params = EasyXML::firstChildElementNamed(operation, "params", false);

			if (params)
			{
				TiXmlNode* param = EasyXML::firstChildElementNamed(params, "param");

				while (param)
				{
					const char* paramName = EasyXML::getAttributeString(param, "name");
					const char* paramValue = EasyXML::getAttributeString(param, "value");

					mOperation[opId].params.insert(ParamsEntry(paramName, paramValue));

					param = param->NextSibling("param");
				}
			}
		}

		operation = operation->NextSibling("operation");
	}

	delete doc;
}

