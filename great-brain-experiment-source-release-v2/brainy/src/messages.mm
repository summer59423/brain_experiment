#include "messages.h"
#include "servercomms.h"
#include "easyxml.h"
#include "savedata.h"
#include "textmanager.h"
#include "rh/rhgame.h"

MessageManager::MessageManager()
	: Singleton<MessageManager>(this), mHasMessage(false), mMessageToProcess(false), mIsNewMessage(false), mCheckingNow(false), mResetCheckingNow(false), mErrorChecking(false), mSuccessChecking(false)
{
	mIsNewMessage = SaveData::getInstance()->getValueInt("push", "newmessage", 0)? 1: 0;
}

MessageManager::~MessageManager()
{

}

void MessageManager::checkForMessages()
{
#ifdef LAB_TEST_VERSION
	return;
#endif
	/*
	// We can only check for messages if we're successfully registered
	if (SaveData::getInstance()->getValueInt("server", "userid", -1) != -1)
	{
		ServerComms::getInstance()->checkForMessages(this);
		mCheckingNow = true;
		mResetCheckingNow = false;
		mErrorChecking = false;
		mSuccessChecking = false;
	}
	else
	{
		mErrorChecking = true;
	}*/
}

void MessageManager::update()
{
	if (mMessageToProcess)
	{
		mHasMessage = true;

		int lastMessageId = SaveData::getInstance()->getValueInt("push", "lastreadmessageid", -1);

		mIsNewMessage = (mMessage.messageId > lastMessageId);

		SaveData::getInstance()->setValueInt("push", "newmessage", mIsNewMessage? 1: 0);
		SaveData::getInstance()->commit();

		mMessageToProcess = false;

		debugPrintf("Received message:\nid: %d\nSubject: %s\nBody: %s\nLink: %s\nTrackUser: %d\n\n",
			mMessage.messageId, mMessage.subject.c_str(), mMessage.body.c_str(), mMessage.link.c_str(), mMessage.trackUser);
	}

	if (mResetCheckingNow)
	{
		mCheckingNow = false;
		mResetCheckingNow = false;
	}

	if (mSuccessChecking && !mHasMessage && mIsNewMessage)
	{
		// If we've checked the server and there's no message, reset the read message flag.
		// This may happen if a message is removed from the server that was present on the last run.
		// This just stops the message icon from glowing when nothing is actually there.
		setMessageAsRead();
	}		
}

void MessageManager::setMessageAsRead()
{
	if (mIsNewMessage)
	{
		if (mHasMessage)
		{
			SaveData::getInstance()->setValueInt("push", "lastreadmessageid", mMessage.messageId);
		}

		SaveData::getInstance()->setValueInt("push", "newmessage", 0);
		SaveData::getInstance()->commit();
		mIsNewMessage = false;
	}
}

void MessageManager::onCheckForMessagesComplete(bool success, HttpConnection& http)
{
	mResetCheckingNow = true;

	if (success)
	{
		TiXmlDocument* doc = http.getResponseDataAsXML();

		if (doc && doc->Error() == 0)
		{
			mSuccessChecking = true;
			TiXmlNode* getMessages = EasyXML::firstChildElementNamed(doc, "getmessages", false);

			if (getMessages)
			{
				TiXmlNode* message = EasyXML::firstChildElementNamed(getMessages, "message", false);

				if (message)
				{
					TiXmlNode* messageId = EasyXML::firstChildElementNamed(message, "messageid", false);
					TiXmlNode* subject = EasyXML::firstChildElementNamed(message, "subject", false);
					TiXmlNode* body = EasyXML::firstChildElementNamed(message, "body", false);
					TiXmlNode* link = EasyXML::firstChildElementNamed(message, "link", false);
					TiXmlNode* linkLabel = EasyXML::firstChildElementNamed(message, "linklabel", false);
					TiXmlNode* trackUser = EasyXML::firstChildElementNamed(message, "trackuser", false);

					if (messageId == NULL)
					{
						debugPrintf("Message ID missing!");
						return;
					}
					else
					{
						if (EasyXML::getText(messageId))
						{
							mMessage.messageId = atoi(EasyXML::getText(messageId));
						}
					}

					if (subject == NULL)
					{
						debugPrintf("Subject missing!");
						return;
					}
					else
					{
						mMessage.subject = EasyXML::getText(subject);
					}

					if (body != NULL)
					{
						mMessage.body = EasyXML::getText(body);
					}
					else
					{
						mMessage.body = "";
					}

					if (link != NULL)
					{
						mMessage.link = EasyXML::getText(link);
					}
					else
					{
						mMessage.link = "";
					}

					if (linkLabel != NULL)
					{
						mMessage.linkLabel = EasyXML::getText(linkLabel);
					}
					else
					{
						mMessage.linkLabel = "Open Link";
					}


					if (trackUser != NULL)
					{
						std::string track = EasyXML::getText(trackUser);

						mMessage.trackUser = track == "true";
					}
					else
					{
						mMessage.trackUser = false;
					}

					if (trackUser && mMessage.link != "")
					{
						// If tracking user is turned on, and we have a link in the message,
						// add the user id to the link url.
						
						// If there's a ? in the string, some parameters were provided, so ours
						// is an additional one.  Otherwise, we need to add the ? ourselves.
						if (mMessage.link.find('?') != std::string::npos)
						{
							mMessage.link += "&";
						}
						else
						{
							mMessage.link += "?";
						}

						mMessage.link += "uid=";

						char uidString[32];
                        sprintf(uidString, "%d", SaveData::getInstance()->getValueInt("server", "userid", -1));
						mMessage.link += uidString;
					}

					mMessageToProcess = true;
				}
			}
		}	
	}
	else
	{
		mErrorChecking = true;
	}
}



Reference<MessageWindow> MessageWindow::create()
{
    Reference<MessageWindow> b(new MessageWindow(Vec2(0, 0), Vec2(640, 960), 0, WeakReference<Entity>(NULL)));
    b->init(b);
    b->setup();
    return b;
}

void MessageWindow::setupMessage()
{
	// Remove any previously existing controls
	if (mMessageText.isValid())
	{
		EntityManager::getInstance()->remove(mMessageText.lock());
	}

	if (mLinkButton.isValid())
	{
		EntityManager::getInstance()->remove(mLinkButton.lock());
	}

	mMessageText = TextScrollView::create(Vec2(10, 220), Vec2(640 - 20, 540), mMessage->body.c_str(), 5, 0.6f, mThis);

	// Check if we have a link in the message, if so, set up the button
	if (mMessage->link != "")
	{
		mLinkButton = Button::create(Vec2(320-192/2, 800), Vec2(192, 64), 4, Texture::getRes(RSC("button192")), mThis);
		mLinkButton.lock()->setTextSize(0.6f);
		mLinkButton.lock()->setTextColour(32, 64, 32);
		mLinkButton.lock()->setText(mMessage->linkLabel.c_str());
	}

	// Now we're showing the message so mark it as read
	MessageManager::getInstance()->setMessageAsRead();
}

void MessageWindow::setup()
{
	if (MessageManager::getInstance()->hasMessage())
	{
		// A message has already been downloaded, so show it
		mMessage = &MessageManager::getInstance()->getMessage();
		setupMessage();
		mState = STATE_SHOWING_MESSAGE;
	}
	else if (MessageManager::getInstance()->isCheckingNow())
	{
		// A check is in progress, show wait message and wait for check to finish
		mState = STATE_CHECKING;
	}
	else
	{
		// Check has failed, or has no message.  Check again, in case this has changed!
		MessageManager::getInstance()->checkForMessages();
		mState = STATE_CHECKING;
	}
    
#ifdef __IPHONE__
    // On iphone, a badge number is displayed on the app icon when the message
    // is shown.  This clears it now that we've opened the message.
    //Base::clearBadgeNumber();
#endif

	StackedWindow::setup();
}

bool MessageWindow::update()
{
	switch (mState)
	{
		case STATE_CHECKING:
		{
			// Have we finished checking?
			if (!MessageManager::getInstance()->isCheckingNow())
			{
				// Does a message exist
				if (MessageManager::getInstance()->hasMessage())
				{
					// Show the message
					mMessage = &MessageManager::getInstance()->getMessage();
					setupMessage();
					mState = STATE_SHOWING_MESSAGE;
				}
				else if (MessageManager::getInstance()->messageCheckSucceeded())
				{
					// We don't have a message, but the check succeeded, so there are no messages
					mState = STATE_NO_MESSAGES;
				}
				else
				{
					// We have no message and the check didn't succeed so show error
					mState = STATE_CHECK_FAILED;
				}
			}
		}
	}


	return StackedWindow::update();
}

void MessageWindow::render()
{
	Vec2 wp = getWorldPos();

	Texture::getRes(RSC("front"))->draw(wp.x, wp.y - MainMode::getVirtualOffsetY());

	Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 30, 640, "Your Message", 255, 0.55f, Font::ALIGN_CENTRE, 32, 64, 32);

	switch (mState)
	{
		case STATE_SHOWING_MESSAGE:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 120, 600, mMessage->subject.c_str(), 255, 0.7f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}

		case STATE_CHECK_FAILED:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 220, 600, "Sorry, we can't retrieve your message right now, please try again later.", 255, 0.7f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}

		case STATE_CHECKING:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 220, 600, "Please wait.\nChecking for messages...", 255, 0.7f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}

		case STATE_NO_MESSAGES:
		{
			Font::getRes(RSC("kidprint"))->draw(wp.x + 320, wp.y + 220, 600, "You have no messages yet.\n\nIf you get a high score, we'll contact you with more information on how to participate further in The Great Brain Experiment!", 255, 0.7f, Font::ALIGN_CENTRE, 32, 64, 32);
			break;
		}
	}
}

void MessageWindow::onEvent(WeakReference<Entity> object, int classType, int eventType, void* eventData)
{
	if (object == mLinkButton && eventType == Button::EVENT_CLICK)
	{
		Base::openURL((char *) mMessage->link.c_str());
	}

	StackedWindow::onEvent(object, classType, eventType, eventData);
}


