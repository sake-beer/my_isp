// ISP_CROP
`default_nettype none

module IMAGE_RCV
    import PKG_ISP::*;
    import PKG_REG::*;
#( parameter type ST_OUT = st_isp_in )
(    // input
    input       string      NAME        ,
    input wire  logic       RST_X       ,
    input wire  logic       CLK         ,
    input wire  ST_OUT      ISP          
);
    localparam string P_OUTPUT_DIR = "output";
// Function
    function void F_LOG( string s );
        $display( "(IMAGE_RCV)'%0s': %0s   [sim-time=%0.3fus]", NAME, s, $realtime/1000 );
    endfunction

// Wires
    int             frame;
    st_image_info   info;
    int             fd;
    string          file;
    int             format;
    int             width;
    int             height;
    int             max;
    int             h;
    int             v;
    int             n;
    logic           err;
    logic           receiving;

// Procedures
    initial begin
        fd          = 0;
        frame       = -1;
        forever begin
            @(posedge ISP.vsync)
            if ( fd != 0 ) begin
                F_LOG( $sformatf("[WARNING] start frame while receiving; close '%0s'", file) );
                $fclose( fd );
            end
            receiving   = 0;
            err         = 0;
            h           = 0;
            forever begin
                @(posedge CLK)
                if ( ISP.vsync === 0 ) break;
                if ( ISP.den ) begin
                    if          ( h == 512 ) begin
                        info.id         = ISP.data[0][7:0];
                        info.bits_s     = ISP.data[1][4];
                        info.bits       = ISP.data[1][3:0];
                        info.color      = ISP.data[2][1:0];
                        info.flip       = ISP.data[3][1:0];
                    end else if ( h == 516 ) begin
                        info.height     = { ISP.data[0][7:0], ISP.data[1][7:0] };
                        info.width      = { ISP.data[2][7:0], ISP.data[3][7:0] };
                    end else if ( h == 520 ) begin
                        info.vob        = ISP.data[0][7:0];
                        info.para       = ISP.data[1][7:0];
                    end
                    h += 4;
                end
            end
            if ( h < 521 ) begin
                F_LOG( $sformatf("[ERROR] Data short for image information (%0d < 521)", h) );
                continue;
            end
            frame++;
            format      = (info.color==0)? 2 : 3;
            width       = info.width;
            height      = info.vob + info.height;
            max         = (1 << (info.bits[2:0]+8)) -1;
            file        = $sformatf( "%0s/%0s_f%0d.%0s", P_OUTPUT_DIR, NAME, frame, (format==2)?"pgm":"ppm" );
            fd          = $fopen( file, "w" );
            if ( fd == 0 ) begin
                F_LOG( $sformatf("[ERROR] cannot create image file '%0s'", file) );
                continue;
            end
            F_LOG( $sformatf("[LOG] open image file '%0s'  %0dx%0d(max %0d)", file, width, height, max) );
            $fdisplay( fd, "P%0d %0d %0d %0d", format, width, height, max );
            receiving   = 1;
            h           = 0;
            v           = 0;
            n           = 0;
        end
    end

    initial forever begin
        @(posedge CLK)
        if ( receiving & (ISP.vob | ISP.vpix) & ISP.den ) begin
            if ( fd == 0 ) continue;
            if ( info.color == 0 ) begin
                for ( int i=0; i<4; i++ ) begin
                    if ( h<width & v<height ) $fdisplay( fd, "%5d", ISP.data[i] );
                    if ( ++h >= width ) begin
                        h   = 0;
                        v++;
                    end
                end
            end else begin
                for ( int i=0; i<4; i++ ) begin
                    if ( h<width & v<height ) 
                        if      ( (v&1)==0 & (h&1)==0 ) $fdisplay( fd, "    0 %5d     0", ISP.data[i] ); // Green
                        else if ( (v&1)==0 & (h&1)==1 ) $fdisplay( fd, "%5d     0     0", ISP.data[i] ); // Red
                        else if ( (v&1)==1 & (h&1)==0 ) $fdisplay( fd, "    0     0 %5d", ISP.data[i] ); // Blue
                        else if ( (v&1)==1 & (h&1)==1 ) $fdisplay( fd, "    0 %5d     0", ISP.data[i] ); // Green
                        n += 4;
                    if ( ++h >= width ) begin
                        h   = 0;
                        v++;
                        // $display( "* v  %0d -> %0d [time=%0.3f]", v-1, v, $realtime/1000000 );
                    end
                end
            end
        end
    end

    initial forever begin
        @(posedge ISP.vdone)
        F_LOG( $sformatf("[LOG] close image file '%0s'", file) );
        $fclose( fd );
        receiving   = 0;
    end

    final begin
        if ( fd != 0 ) begin
            F_LOG( $sformatf("[WARNING] close '%0s' for finish simulation.", file) );
            $fclose(fd);
        end
    end

endmodule :IMAGE_RCV
