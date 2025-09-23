#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <ctype.h>

<<<<<<< HEAD
#define P_MAX_H (5000)
#define P_MAX_V (5000)

extern "C" int32_t  my_ppm_load( const char *file, int32_t header[4], int32_t data[P_MAX_V][P_MAX_H][3] );
extern "C" int32_t  my_ppm_save( const char *file, const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3] );
extern "C" int32_t  my_ppm_bayer( const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3], int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip );
=======
#define P_MAX_H (10000)
#define P_MAX_V (10000)

extern "C" int32_t  my_ppm_load( const char *file, int32_t header[4], int32_t data[P_MAX_V][P_MAX_H][3] );
extern "C" int32_t  my_ppm_save( const char *file, const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3] );
extern "C" void     my_ppm_bayer( const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3], int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
extern "C" int32_t  my_ppm_save_bayer( const char *file, const int32_t header[4], const int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip );
