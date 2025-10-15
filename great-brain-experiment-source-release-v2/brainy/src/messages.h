#include "singleton.h"
#include "servercomms.h"
#include "frontendwindows.h"

class MessageManager : public Singleton<MessageManager>, public CheckForMessagesCompletionHandler
{

public:

	struct Message
	{
		int				messageId;
		std::string		subject;
		std::string		body;
		std::string		link;
		std::string     linkLabel;
		bool			trackUser;
	};

	MessageManager();
	virtual ~MessageManager();

	void update();

	bool hasMessage() { return mHasMessage; }
	bool isNewMessage() { return mIsNewMessage; }

	bool isCheckingNow() { return mCheckingNow; }
	bool messageCheckFailed() { return mErrorChecking; }
	bool messageCheckSucceeded() { return mSuccessChecking; }

	void setMessageAsRead();

	void setNewMessageReceived() { mIsNewMessage = true; }

	void checkForMessages();

	Message& getMessage() { return mMessage; }

	virtual void onCheckForMessagesComplete(bool success, HttpConnection& http);

protected:

	Message mMessage;
	bool	mHasMessage;
	bool	mIsNewMessage;
	bool	mMessageToProcess;

	bool	mErrorChecking;
	bool	mSuccessChecking;
	bool	mResetCheckingNow;
	bool	mCheckingNow;

};

class MessageWindow : public StackedWindow
{
	ENTITY_IMPL(MessageWindow, StackedWindow, 398);

public:

	static Reference<MessageWindow>		create();

	virtual void						setup();

	virtual bool						update();
	virtual void						render();

	virtual void						onEvent(WeakReference<Entity> object, int classType, 
												int eventType, void* eventData);

protected:
	void	setupMessage();

	WeakReference<TextScrollView>		mMessageText;
	WeakReference<Button>				mLinkButton;
	MessageManager::Message*			mMessage;

	enum eState
	{
		STATE_CHECKING = 0,
		STATE_SHOWING_MESSAGE,
		STATE_CHECK_FAILED,
		STATE_NO_MESSAGES
	};

	eState								mState;
};



