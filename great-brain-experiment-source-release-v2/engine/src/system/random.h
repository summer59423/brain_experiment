#ifndef _RANDOM_H_
#define _RANDOM_H_

namespace Base
{
	static const int MAXIMUM_RANDOM = 32767;

	// Return random number between 0 and MAXIMUM_RANDOM
	int rand();

	// Return an int where min <= X <= max
	int irand(int min=0, int max = MAXIMUM_RANDOM);
	
	// Return a float were min <= X <= max
	float frand(float min=0.0f, float max=1.0f);
	
	// Seed the random number generator with a fixed value
	void srand(unsigned int seed);

	// Returns the current seed
	unsigned long getRandomSeed();
}

#endif
