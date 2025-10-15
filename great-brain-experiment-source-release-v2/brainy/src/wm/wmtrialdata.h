#ifndef _WMTRIALDATA_H_
#define _WMTRIALDATA_H_

#include <vector>
#include "wmwindow.h"

class WMTrialData
{
public:
	WMTrialData();
	virtual ~WMTrialData();

	void loadFromXML(std::string fname);
	WMBoard::Sequence& getRandomSequence(int type, int difficulty);

	int			getNumTypes() { return mNumTypes; }
	int			getTrialsOfEachTypePerLevel() { return mTrialsOfEachTypePerLevel; }
	int			getMaxDifficulty() { return mMaxDifficulty; }

protected:
	std::vector<WMBoard::Sequence>		mSequence;
	int									mTrialsOfEachTypePerLevel;
	int									mNumTypes;
	int									mMaxDifficulty;
};

#endif
