`ifndef _IMAGE_DATA__SV_
`define _IMAGE_DATA__SV_


class IMAGE_DATA;
    `include "ISP_PARAMS.sv"
    localparam  P_MAX_VOB = 16;

    int data[P_MAX_V][P_MAX_H][3];
    int data_vob[P_MAX_VOB][P_MAX_H][3];
    int bayer[P_MAX_V][P_MAX_H];
    int bayer_vob[P_MAX_VOB][P_MAX_H];
    int mono[P_MAX_V][P_MAX_H];
    int mono_vob[P_MAX_V][P_MAX_H];
    int format  ;
    int width   ;
    int height  ;
    int max     ;
    int header[4];

    function new();
        format  = 0;
        width   = 0;
        height  = 0;
        max     = 0;
        foreach (header[i]) header[i] = 0;
    endfunction

    function void set_header( int header[4] );
        format  = header[0];
        width   = header[1];
        height  = header[2];
        max     = header[3];
        this.header = header;
    endfunction

    function void show_header();
        $display( "IMAGE_DATA::show_info() : P%0d %0dx%0d (max %0d)", format, width, height, max );
    endfunction


    function int load_ppm( string file );
        int     fd;
        int     index;
        int     v,h,c;
        int     n, d;
        byte    d0;
        fd  = $fopen( file, "rb" );
        if ( fd == 0 ) begin
            $display( "IMAGE_DATA::load_ppm() : [Error] cannot open image file (%0s)", file );
            return -1;
        end
        forever begin
            n   = $fread( d0, fd );
            if ( d0>="0" & d0<="9" ) break;
            if ( $feof(fd) ) begin
                $display( "IMAGE_DATA::load_ppm() : [Error] reach end of file before read number. (%0s)", file );
                return -1;
            end
        end
        if ( d0 != "3" ) begin
            $display( "IMAGE_DATA::load_ppm() : [Error] first number(format) should be '3'; not '%0d' (%0s)", d0-"0", file );
            return -1;
        end
        format = 3;
        index = 1;
        v = 0; h = 0; c = 0;
        d = 0; n = 0;
        while ( ~$feof(fd) ) begin
            n   += $fread( d0, fd );
            if ( d0>="0" & d0<="9" ) begin
                d = d*10 + d0 - "0";
                // $display( "d=%0d", d );
            end else if ( n==1 ) begin
                n = 0;
            end else begin
                if ( index==1 ) begin
                    width   = d;
                    // $display( "width=%0d", width );
                    index++;
                end else if ( index == 2 ) begin
                    height  = d;
                    // $display( "height=%0d", height );
                    index++;
                end else if ( index == 3 ) begin
                    max     = d;
                    // $display( "max=%0d", max );
                    index++;
                end else begin
                    data[v][h][c] = d;
                    // $display("n=%0d   (%0d,%0d,%0d) = %0d", n, v, h, c, d);
                    c++;
                    if ( c >= 3 ) begin
                        c = 0;
                        h++;
                        if ( h >= width ) begin
                            h = 0;
                            v++;
                            if ( v >= height ) break;
                        end
                    end
                end
                d = 0;
                n = 0;
            end
        end
        $fclose( fd );
        $display( "IMAGE_DATA::load_ppm() : [Note] Read image '%0s' done;  %0d x %0d (max %0d)", file, width, height, max );
        return  0;
    endfunction

    function int save_ppm( string file );
        int fd;
        fd = $fopen( file, "w" );
        if ( fd == 0 ) begin
            $display( "IMAGE_DATA::save_ppm() : [Error] cannot create file (%0s)", file );
            return -1;
        end
        $fdisplay( fd, "P%0d %0d %0d %0d", format, width, height, max );
        for ( int v=0; v<height; v++ )
            for ( int h=0; h<width; h++ )
                $fdisplay( fd, "%-6d %-6d %-6d", data[v][h][0], data[v][h][1], data[v][h][2] );
        $fclose(fd);
        $display( "IMAGE_DATA::save_ppm() : [Note] Write image '%0s' done;  %0d x %0d (max %0d)", file, width, height, max );
        return  0;
    endfunction

    function void set_bayer( logic[1:0] flip );
        for ( int v=0; v<height; v++ ) begin
            for ( int h=0; h<width; h++ ) begin
                if ( flip == 2'b00 ) begin
                    if      ( {v[0],h[0]} == 2'b00 ) bayer[v][h] = data[v][h][1];    // Green
                    else if ( {v[0],h[0]} == 2'b01 ) bayer[v][h] = data[v][h][0];    // Red
                    else if ( {v[0],h[0]} == 2'b10 ) bayer[v][h] = data[v][h][2];    // Blue
                    else if ( {v[0],h[0]} == 2'b11 ) bayer[v][h] = data[v][h][1];    // Green
                end else if ( flip == 2'b01 ) begin // H-flip
                end else if ( flip == 2'b10 ) begin // V-flip
                end else if ( flip == 2'b11 ) begin // HV-flip
                end
            end
        end
        for ( int v=0; v<P_MAX_VOB; v++ ) begin
            for ( int h=0; h<width; h++ ) begin
                if ( flip == 2'b00 ) begin
                    if      ( {v[0],h[0]} == 2'b00 ) bayer_vob[v][h] = data_vob[v][h][1];    // Green
                    else if ( {v[0],h[0]} == 2'b01 ) bayer_vob[v][h] = data_vob[v][h][0];    // Red
                    else if ( {v[0],h[0]} == 2'b10 ) bayer_vob[v][h] = data_vob[v][h][2];    // Blue
                    else if ( {v[0],h[0]} == 2'b11 ) bayer_vob[v][h] = data_vob[v][h][1];    // Green
                end else if ( flip == 2'b01 ) begin // H-flip
                end else if ( flip == 2'b10 ) begin // V-flip
                end else if ( flip == 2'b11 ) begin // HV-flip
                end
            end
        end
    endfunction

    function int save_bayer( string file, logic[1:0] flip );
        int fd;
        fd = $fopen( file, "w" );
        if ( fd == 0 ) begin
            $display( "IMAGE_DATA::save_bayer() : [Error] cannot create file (%0s)", file );
            return -1;
        end
        $fdisplay( fd, "P%0d %0d %0d %0d", format, width, height, max );
        if ( flip == 2'b00 ) begin
            for ( int v=0; v<height; v++ ) begin
                for ( int h=0; h<width; h++ ) begin
                    if      ( {v[0], h[0]} == 2'b00 ) $fdisplay( fd, "    0 %-5d     0", bayer[v][h] ); // Green
                    else if ( {v[0], h[0]} == 2'b01 ) $fdisplay( fd, "%-5d     0     0", bayer[v][h] ); // Red
                    else if ( {v[0], h[0]} == 2'b10 ) $fdisplay( fd, "    0     0 %-5d", bayer[v][h] ); // Blue
                    else if ( {v[0], h[0]} == 2'b11 ) $fdisplay( fd, "    0 %-5d     0", bayer[v][h] ); // Green
                end
            end
        end
        $fclose(fd);
        $display( "IMAGE_DATA::save_bayer() : [Note] Write image '%0s' done;  %0d x %0d (max %0d)", file, width, height, max );
        return  0;
    endfunction

    function void set_vob_solid( int d );
        for ( int v=0; v<P_MAX_VOB; v++ ) begin
            for ( int h=0; h<width; h++ ) begin
                data_vob[v][h][0] = d;
                data_vob[v][h][1] = d;
                data_vob[v][h][2] = d;
            end
        end
    endfunction

    function void set_vob_random( int d );
        for ( int v=0; v<P_MAX_VOB; v++ ) begin
            for ( int h=0; h<width; h++ ) begin
                data_vob[v][h][0] = $urandom % (d+1);
                data_vob[v][h][1] = $urandom % (d+1);
                data_vob[v][h][2] = $urandom % (d+1);
            end
        end
    endfunction

    function void add_blevel( int d );
        int a;
        for ( int v=0; v<height; v++ ) begin
            for ( int h=0; h<width; h++ ) begin
                for ( int c=0; c<3; c++ ) begin
                    a = data[v][h][c] + d;
                    if ( a>max ) a = max;
                    data[v][h][c] = a;
                end
            end
        end
    endfunction

    function void dead_vob( int n );
        int v, h;
        for( int i=0; i<n; i++ ) begin
            v = $urandom % P_MAX_VOB;
            h = $urandom % width;
            bayer_vob[v][h] = $urandom % (max+1);
        end
    endfunction

    function void dead_pix( int n );
        int v, h;
        for( int i=0; i<n; i++ ) begin
            v = $urandom % height;
            h = $urandom % width;
            bayer[v][h] = $urandom % (max+1);
        end
    endfunction


endclass :IMAGE_DATA

`endif // _IMAGE_DATA__SV_
