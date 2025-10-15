//
//  socialshare.h
//  MarbleNew
//
//  Created by Neil Millstone on 07/01/2013.
//
//

#ifndef __SOCIALSHARE_H_
#define __SOCIALSHARE_H_

#include <string>

class SocialShare
{
    
public:
    
    static void init();
    static void finishStartup(std::string appName, std::string appURL);
    
    static bool isInitialised();
    
    static void setFacebookData(std::string appId);
    static void setTwitterData(std::string consumerId, std::string consumerSecret);
    
	static void post(std::string text, std::string url, std::string imageFileName, std::string imageURL);
    
#ifdef __IPHONE__
    static inline std::string getFacebookId() { return mFacebookAppId; }

    static void postFacebook(std::string text, std::string url, std::string imageFilename, std::string imageURL);

    static void postTwitter(std::string text, std::string url, std::string imageFilename, std::string imageURL);
#endif
    
protected:
    static bool mInitialised;
    
#ifdef __IPHONE__
    static std::string mFacebookAppId;
    static std::string mTwitterId;
    static std::string mTwitterSecret;
#endif

};


#endif
