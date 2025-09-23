#include "include/my_ppm.hpp"

int32_t  my_ppm_load( const char *file, int32_t header[4], int32_t data[P_MAX_V][P_MAX_H][3] ){
    const char hier[] = "(DPI-C)my_ppm_load() ";
    int width, height, max, format;
    for(int i=0; i<4; i++) header[i] = 0;
    FILE *fp = fopen(file, "rb");
    if (fp == NULL) {
        printf("%s: [Error] cannot open image file (%s)\n", hier, file);
        return -1;
    }
    int ch;
    do {
        if (feof(fp)) {
            printf("%s: [Error] reach end of file before read number. (%s)\n", hier, file);
            fclose(fp);
            return -1;
        }
        ch = fgetc(fp);
    } while (!isdigit(ch));
    if (ch != '3') {
        printf("%s: [Error] first number(format) should be '3'; not '%c' (%s)\n", hier, ch, file);
        fclose(fp);
        return -1;
    }
    format = 3;
    int index = 1;
    int v = 0, h = 0, c = 0;
    int d = 0, n = 0;
    while (!feof(fp)) {
        ch = fgetc(fp);
        n++;
        if (isdigit(ch)) {
            d = d * 10 + (ch - '0');
            n = 1;
        } else if (n == 1) {
            n = 0;
        } else {
            if      (index == 1) width=d, index++;
            else if (index == 2) height = d, index++;
            else if (index == 3) max = d,index++;
            else {
                if (v<P_MAX_V && h<P_MAX_H && c<3) data[v][h][c] = d;
                if (++c >= 3) {
                    c = 0;
                    if (++h >= width) {
                        h = 0;
                        if (++v >= height) break;
                    }
                }
            }
            d = 0;
            n = 0;
        }
    }
    fclose(fp);
    header[0] = format;
    header[1] = width;
    header[2] = height;
    header[3] = max;
    printf("%s: [Note] Read image '%s' done; %d x %d (max %d)\n", hier, file, width, height, max);
    return 0;
}

int32_t  my_ppm_save( const char *file, const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3] ){
    const char hier[] = "(DPI-C)my_ppm_save() ";
    FILE *fp = fopen(file, "w");
    if (fp == NULL) {
        printf("%s: [Error] cannot create file (%s)\n", hier, file);
        return -1;
    }
    fprintf( fp, "P%0d %0d %0d %0d\n", header[0], header[1], header[2], header[3] );
    for ( int v=0; v<header[2]; v++ )
        for ( int h=0; h<header[1]; h++ )
            fprintf( fp, "%5d %5d %5d\n", data[v][h][0], data[v][h][1], data[v][h][2] );
    fclose(fp);
    printf("%s: [Note] Save image '%s' done; %d x %d (max %d)\n", hier, file, header[1], header[2], header[3]);
    return 0;
}

<<<<<<< HEAD
int32_t  my_ppm_bayer( const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3], int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip ){
    if ( header[2] > P_MAX_V ) return 0;
    if ( header[1] > P_MAX_H ) return 0;
=======
void     my_ppm_bayer( const int32_t header[4], const int32_t data[P_MAX_V][P_MAX_H][3], int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip ){
    if ( header[2] > P_MAX_V ) return;
    if ( header[1] > P_MAX_H ) return;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    for ( int v=0; v<header[2]; v++ ){
        for ( int h=0; h<header[1]; h++ ){
            if ( flip == 0 ){       // No-flip
                if      ( (v&1)==0 && (h&1)==0 ) bayer[v][h] = data[v][h][1];    // Green
                else if ( (v&1)==0 && (h&1)==1 ) bayer[v][h] = data[v][h][0];    // Red
                else if ( (v&1)==1 && (h&1)==0 ) bayer[v][h] = data[v][h][2];    // Blue
                else if ( (v&1)==1 && (h&1)==1 ) bayer[v][h] = data[v][h][1];    // Green
            } else if ( flip == 1 ) { // H-flip
            } else if ( flip == 2 ) { // V-flip
            } else if ( flip == 3 ) { // HV-flip
            }
        }
    }
<<<<<<< HEAD
    return 0;
=======
    return;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
}

int32_t  my_ppm_save_bayer( const char *file, const int32_t header[4], const int32_t bayer[P_MAX_V][P_MAX_H], int32_t flip ){
    const char hier[] = "(DPI-C)my_ppm_save_bayer() ";
    FILE *fp = fopen(file, "w");
    if (fp == NULL) {
        printf("%s: [Error] cannot create file (%s)\n", hier, file);
        return -1;
    }
    fprintf( fp, "P%0d %0d %0d %0d\n", header[0], header[1], header[2], header[3] );
    if ( flip == 0 ){   // No-flip
        for ( int v=0; v<header[2]; v++ ){
            for ( int h=0; h<header[1]; h++ ){
                if      ( (v&1)==0 && (h&1)==0 ) fprintf( fp, "    0 %5d     0\n", bayer[v][h] ); // Green
                else if ( (v&1)==0 && (h&1)==1 ) fprintf( fp, "%5d     0     0\n", bayer[v][h] ); // Red
                else if ( (v&1)==1 && (h&1)==0 ) fprintf( fp, "    0     0 %5d\n", bayer[v][h] ); // Blue
                else if ( (v&1)==1 && (h&1)==1 ) fprintf( fp, "    0 %5d     0\n", bayer[v][h] ); // Green
            }
        }
    } else if ( flip == 1 ){   // H-flip
    } else if ( flip == 2 ){   // V-flip
    } else if ( flip == 3 ){   // HV-flip
    }
    fclose(fp);
    printf("%s: [Note] Save image '%s' done; %d x %d (max %d)\n", hier, file, header[1], header[2], header[3]);
    return 0;
}
