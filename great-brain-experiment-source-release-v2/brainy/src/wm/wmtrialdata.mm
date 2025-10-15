#include "wmtrialdata.h"
#include "tinyxml/tinyxml.h"
#include "easyxml.h"
#include "time.h"

WMTrialData::WMTrialData()
{

}

WMTrialData::~WMTrialData()
{

}

void WMTrialData::loadFromXML(std::string fname)
{
	TiXmlDocument* doc = EasyXML::createDocument(fname.c_str(), EasyXML::DOC_ASSET);
	int start_s=clock();

	debugPrintf("Parsing XML...\n");

	doc->LoadFile();

	int mid_s=clock();

	debugPrintf("Processing Trials...\n");

	TiXmlNode* trials = EasyXML::firstChildElementNamed(doc, "trials");

	mTrialsOfEachTypePerLevel = EasyXML::getAttributeInt(trials, "trials_of_each_type_per_level");
	mNumTypes = EasyXML::getAttributeInt(trials, "numtypes");
	
	TiXmlNode* trialType = EasyXML::firstChildElementNamed(trials, "trialtype");

	int numTrials = 0;

	mMaxDifficulty = 0;

	while (trialType)
	{
		int type = EasyXML::getAttributeInt(trialType, "type");
		int diff = EasyXML::getAttributeInt(trialType, "difficulty") - 2;

		if (diff > mMaxDifficulty)
		{
			mMaxDifficulty = diff;
		}

		TiXmlNode* trial = EasyXML::firstChildElementNamed(trialType, "trial");

		while (trial)
		{
			WMBoard::Sequence seq;
			seq.readFromXML(trial, type, diff);
			mSequence.push_back(seq);
			numTrials++;

			trial = trial->NextSibling("trial");
		}

		trialType = trialType->NextSibling("trialtype");
	}

	int stop_s = clock();

	debugPrintf("Time taken: %0.0fms, XML Parse: %0.0fms, Trials read from file: %d\n", (stop_s-start_s)/double(CLOCKS_PER_SEC)*1000, (mid_s-start_s)/double(CLOCKS_PER_SEC)*1000, numTrials);
}

WMBoard::Sequence& WMTrialData::getRandomSequence(int type, int difficulty)
{
	std::vector<WMBoard::Sequence *> candidates;

	for (std::vector<WMBoard::Sequence>::iterator it = mSequence.begin(); it != mSequence.end(); it++)
	{
		if (((*it).mType == type) && ((*it).mDifficulty == difficulty))
		{
			candidates.push_back(&*it);
		}
	}

	if (candidates.size() == 0)
	{
		debugPrintf("No trials found for type %d, difficulty %d\n", type, difficulty);
		ASSERT(0);
	}

	int selection = rand() % candidates.size();

	return *candidates[selection];
}

