#ifndef _DATALINE_H_
#define _DATALINE_H_

#include <string>
#include <vector>
#include <sstream>
#include <chrono>
#include <ctime>

class TimeStamp
{
	std::time_t val;
    std::chrono::system_clock::duration fraction;
    bool hasValue;

public:
	TimeStamp()
	{
		hasValue = false;
	}

	TimeStamp(std::time_t val, std::chrono::system_clock::duration fraction)
    {
	    this->val = val;
	    this->fraction = fraction;
	    this->hasValue = true;
    }

    bool isSet()
	{
		return hasValue;
	}

	static TimeStamp now(int secondsAdd = 0)
	{
        using namespace std;
        using namespace std::chrono;

        system_clock::time_point now = system_clock::now();
        now += seconds(secondsAdd);

        system_clock::duration tp = now.time_since_epoch();

        tp -= duration_cast<seconds>(tp);

        time_t tt = system_clock::to_time_t(now);

		return TimeStamp(tt, tp);
	}

    static TimeStamp now(float secondsAdd)
    {
        using namespace std;
        using namespace std::chrono;

        system_clock::time_point now = system_clock::now();
        now += milliseconds((int) (secondsAdd * 1000.0));

        system_clock::duration tp = now.time_since_epoch();

        tp -= duration_cast<seconds>(tp);

        time_t tt = system_clock::to_time_t(now);

        return TimeStamp(tt, tp);
    }

    std::string asString() const
	{
        using namespace std::chrono;

        if (hasValue)
        {
			tm *t = std::localtime(&val);

			char timeStr[128];
			sprintf(timeStr, "[%04u-%02u-%02u %02u:%02u:%02u.%03u]", t->tm_year + 1900,
					t->tm_mon + 1, t->tm_mday, t->tm_hour, t->tm_min, t->tm_sec,
					static_cast<unsigned>(fraction / milliseconds(1)));

			std::string s = timeStr;
			return s;
		}
		else
		{
			return "";
		}

	}
};

template <class T>
class DataLine
{
public:
	DataLine() : mFloatDecimals(2) { }
	
	void add(T data) { mData.push_back(data); }
	std::string asString();

	void setFloatDecimals(int dec) { mFloatDecimals = dec; }

protected:
	std::vector<T>	mData;
	int				mFloatDecimals;
};


template <class T>
inline std::string DataLine<T>::asString()
{
	std::string out;

	for (typename std::vector<T>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		std::stringstream ss;
		ss << *it;

		out += ss.str();

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}

template <>
inline std::string DataLine<TimeStamp>::asString()
{
	std::string out;

	for (typename std::vector<TimeStamp>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		out += (*it).asString();

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}

template <>
inline std::string DataLine<float>::asString()
{
	std::string out;

	for (std::vector<float>::iterator it = mData.begin(); it != mData.end(); it++)
	{
		char formatString[32];
		sprintf(formatString, "%%1.%df", mFloatDecimals);

		char value[64];
		sprintf(value, formatString, *it);

		out += value;

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}


template <>
inline std::string DataLine< std::vector<int> >::asString()
{
	std::string out;

	for (std::vector< std::vector<int> >::iterator it = mData.begin(); it != mData.end(); it++)
	{
		std::string item;

		item += "[";

		for (std::vector<int>::iterator inner = (*it).begin(); inner != (*it).end(); inner++)
		{
			std::stringstream ss;
			ss << *inner;
			item += ss.str();

			if (inner != (*it).end() - 1)
			{
				item += ",";
			}
		}

		item += "]";

		out += item;

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}

template <>
inline std::string DataLine< std::vector<float> >::asString()
{
	std::string out;

	for (std::vector< std::vector<float> >::iterator it = mData.begin(); it != mData.end(); it++)
	{
		std::string item;

		item += "[";

		for (std::vector<float>::iterator inner = (*it).begin(); inner != (*it).end(); inner++)
		{
			std::stringstream ss;
			ss.precision(mFloatDecimals);
			ss << std::fixed << *inner;
			item += ss.str();

			if (inner != (*it).end() - 1)
			{
				item += ",";
			}
		}

		item += "]";

		out += item;

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}

template <>
inline std::string DataLine< std::vector<TimeStamp> >::asString()
{
	std::string out;

	for (std::vector< std::vector<TimeStamp> >::iterator it = mData.begin(); it != mData.end(); it++)
	{
		std::string item;

		item += "[";

		for (std::vector<TimeStamp>::iterator inner = (*it).begin(); inner != (*it).end(); inner++)
		{
			item += (*inner).asString();

			if (inner != (*it).end() - 1)
			{
				item += ",";
			}
		}

		item += "]";

		out += item;

		if (it != mData.end() - 1)
		{
			out += ",";
		}
	}

	return out;
}

#endif
