#include "include/my_timer.hpp"

MyTimer *my_timer[MY_TMER_MAX_NUM];
int     timer_index;

// DPI functions
int32_t my_timer_acquire(){
    for( int32_t i=0; i<MY_TMER_MAX_NUM; i++ ){
        if( my_timer[i] == NULL ){
            my_timer[i] = new MyTimer();
            return i;
        }
    }
    return -1;
}

<<<<<<< HEAD
int32_t my_timer_reset( int32_t timer ){
    if ( (my_timer >= 0) && (my_timer[timer] != NULL )  ) my_timer[timer]->Reset();
    return 0;
=======
void    my_timer_reset( int32_t timer ){
    if ( (my_timer >= 0) && (my_timer[timer] != NULL )  ) my_timer[timer]->Reset();
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
}

double  my_timer_val( int32_t timer ){
    if ( (my_timer >= 0) && (my_timer[timer] != NULL )  ) return my_timer[timer]->GetVal();
    return 0.0;
}

<<<<<<< HEAD
int32_t my_timer_dispose( int32_t timer ){
    if ( (my_timer >= 0) && (my_timer[timer] != NULL )  ) delete my_timer[timer];
    return 0;
=======
void    my_timer_dispose( int32_t timer ){
    if ( (my_timer >= 0) && (my_timer[timer] != NULL )  ) delete my_timer[timer];
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
}


// class MyTimer
MyTimer::MyTimer(){
    Reset();
}

void MyTimer::Reset(){
    reset_time = time( NULL );
}

double MyTimer::GetVal(){
    time_t current = time( NULL );
    return difftime( current, reset_time );
}

