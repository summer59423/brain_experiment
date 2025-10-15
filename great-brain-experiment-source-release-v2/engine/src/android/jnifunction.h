#ifndef _JNIFUNCTION_H_
#define _JNIFUNCTION_H_

#include "base.h"
#include <jni.h>

#define JNIVALCAST(X) ((void *) (long long int) (X))

class JNIFunction
{

public:

	static const int MAX_PARAMS = 4;

	enum ParamType
	{
		PARAM_NONE = 0,
		PARAM_STRING,
		PARAM_BYTE_ARRAY,
		PARAM_BOOL,
		PARAM_INT
	};

	enum ReturnType
	{
		RETURN_VOID = 0,
		RETURN_INT,
		RETURN_BYTE_ARRAY,
		RETURN_STRING
	};

	static void setJNIEnvironment(JNIEnv* env) { mEnv = env; }
	static void setJavaVM(JavaVM* vm) { mJavaVM = vm; }

	JNIFunction(char* objectName, char* functionName, char* signature, ReturnType returnType);
	JNIFunction(char* objectName, char* functionName, char* signature, ParamType paramType1, ReturnType returnType);
	JNIFunction(char* objectName, char* functionName, char* signature, ParamType paramType1, ParamType paramType2, ReturnType returnType);
	JNIFunction(char* objectName, char* functionName, char* signature, ParamType paramType1, ParamType paramType2, ParamType paramType3, ReturnType returnType);
	JNIFunction(char* objectName, char* functionName, char* signature, ParamType paramType1, ParamType paramType2, ParamType paramType3, ParamType paramType4, ReturnType returnType);
	virtual ~JNIFunction();

	void init(char* objectName, char* functionName, char* signature, ParamType paramType1, ParamType paramType2, ParamType paramType3, ParamType paramType4, ReturnType returnType, int numParams);

	void setByteArraySize(int size) { mByteArraySize = size; }

	void call(int numParams, void* param1 = NULL, void* param2 = NULL, void* param3 = NULL, void* param4 = NULL);

	void call() { call(0); }
	void call(void* param1) { call(1, param1); }
	void call(void* param1, void* param2) { call(2, param1, param2); }
	void call(void* param1, void* param2, void* param3) { call(3, param1, param2, param3); }
	void call(void* param1, void* param2, void* param3, void* param4) { call(4, param1, param2, param3, param4); }

	int getResultInt() { return mReturnInt; }
	jobject getResultObject();
	char* getResultString() { return mStringResult; }

	int getResultArraySize() { return mReturnByteArraySize; }
	unsigned char* getResultArray() { return mReturnByteArray; }
	void freeArray();

protected:
	void findClassInfo();
	void freeClassInfo();

	jclass			mClass;
	jmethodID		mMethod;
	ReturnType		mReturnType;
	ParamType		mParamType[MAX_PARAMS];
	int				mByteArraySize;

	int				mReturnInt;

	unsigned char*	mReturnByteArray;
	int				mReturnByteArraySize;

	char			mObjectName[256];
	char			mFunctionName[256];
	char			mSignature[256];

	char*			mStringResult;

	static JavaVM*	mJavaVM;
	static JNIEnv*	mEnv;
};

#endif
