
package DPI_TIMER;
    import "DPI-C" pure function int  my_timer_acquire();
<<<<<<< HEAD
    import "DPI-C" pure function int  my_timer_reset( input int timer );
    import "DPI-C" pure function real my_timer_val( input int timer );
    import "DPI-C" pure function int   my_timer_dispose( input int timer );
=======
    import "DPI-C" pure function void my_timer_reset( input int timer );
    import "DPI-C" pure function real my_timer_val( input int timer );
    import "DPI-C" pure function void my_timer_dispose( input int timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b

    function int acquire();
        return  my_timer_acquire();
    endfunction
<<<<<<< HEAD
    function int reset( int timer);
        return my_timer_reset( timer );
=======
    function void reset( int timer);
        my_timer_reset( timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    endfunction
    function real val( int timer);
        return  my_timer_val( timer );
    endfunction
<<<<<<< HEAD
    function int dispose( int timer);
        return my_timer_dispose( timer );
=======
    function void dispose( int timer);
        my_timer_dispose( timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    endfunction

endpackage :DPI_TIMER


package DPI_PPM;
    `include "ISP_PARAMS.sv"
<<<<<<< HEAD
    import "DPI-C" context function int  my_ppm_load( input string file, output int header[4], output int data[P_MAX_V][P_MAX_H][3] );
    import "DPI-C" pure function int  my_ppm_save( input string file, input int header[4], input int data[P_MAX_V][P_MAX_H][3] );
    import "DPI-C" context function int  my_ppm_bayer( input int header[4], input int data[P_MAX_V][P_MAX_H][3], output int bayer[P_MAX_V][P_MAX_H], input int flip );
=======
    import "DPI-C" pure function int  my_ppm_load( input string file, output int header[4], output int data[P_MAX_V][P_MAX_H][3] );
    import "DPI-C" pure function int  my_ppm_save( input string file, input int header[4], input int data[P_MAX_V][P_MAX_H][3] );
    import "DPI-C" pure function void my_ppm_bayer( input int header[4], input int data[P_MAX_V][P_MAX_H][3], output int bayer[P_MAX_V][P_MAX_H], input int flip );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    import "DPI-C" pure function int  my_ppm_save_bayer( input string file, input int header[4], input int bayer[P_MAX_V][P_MAX_H], input int flip );

    function int  load( input string file, output int header[4], output int data[P_MAX_V][P_MAX_H][3] );
        return my_ppm_load( file, header, data );
    endfunction
    function int  save( input string file, input int header[4], input int data[P_MAX_V][P_MAX_H][3] );
        return my_ppm_save( file, header, data );
    endfunction
<<<<<<< HEAD
    function int bayer( input int header[4], input int data[P_MAX_V][P_MAX_H][3], output int b[P_MAX_V][P_MAX_H], input logic[1:0] flip=2'b00  );
        int flip_int;
        flip_int = flip;
        return my_ppm_bayer( header, data, b, flip_int );
=======
    function void bayer( input int header[4], input int data[P_MAX_V][P_MAX_H][3], output int bayer[P_MAX_V][P_MAX_H], input logic[1:0] flip=2'b00  );
        int flip_int;
        flip_int = flip;
        my_ppm_bayer( header, data, bayer, flip_int );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    endfunction
    function int  save_bayer( input string file, input int header[4], input int bayer[P_MAX_V][P_MAX_H], input logic[1:0] flip = 2'b00 );
        int flip_int;
        flip_int = flip;
        return my_ppm_save_bayer( file, header, bayer, flip_int );
    endfunction

endpackage :DPI_PPM
