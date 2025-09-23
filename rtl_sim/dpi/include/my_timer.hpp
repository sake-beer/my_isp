#include <stdio.h>
#include <stdint.h>
#include <time.h>

#define MY_TMER_MAX_NUM (100)

class MyTimer {
public:
    MyTimer();
    void Reset();
    double GetVal();
private:
    time_t  reset_time;
};

extern "C" int32_t my_timer_acquire();
<<<<<<< HEAD
extern "C" int32_t my_timer_reset( int32_t timer );
extern "C" double  my_timer_val( int32_t timer );
extern "C" int32_t my_timer_dispose( int32_t timer );
=======
extern "C" void    my_timer_reset( int32_t timer );
extern "C" double  my_timer_val( int32_t timer );
extern "C" void    my_timer_dispose( int32_t timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b

