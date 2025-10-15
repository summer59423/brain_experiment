#ifndef _FTSCORING_H_
#define _FTSCORING_H_

#include <vector>
#include "servercomms.h"

class FTGameScoring : public SubmitCompletionHandler
{

public:

	struct Trial
	{
		float	delay;
		bool	stop;
		bool	informed;
		bool	right;

		float	goBadDelay;
		bool	result;
		float	resultTime;

		float	leftKeyTime;
		float	rightKeyTime;
	};


	FTGameScoring();
	virtual ~FTGameScoring();

	void	createLevel();
	Trial&	getNextTrial();
	void	setTrialResult(bool success, float time);
	void	setGoBadDelay(float delay);
	void	setKeyTime(bool right, float delay);

	void	finishGame();

	bool	isGameFinished();

	float	getScore() { return mScore; }
	void	addScore(int amount) { mScore += amount; }

	void	submitScores();

	virtual void onSubmitGameDataCompleted(bool success, HttpConnection& conn);


protected:
	static bool	sortByTime(Trial a, Trial b);

	float					mScore;

	std::vector<Trial>		mTrial;
	int						mNumTrial;
};

#endif
