
`include "class/IMAGE_DATA.sv"

module IMAGE
    import PKG_ISP::*, DPI_TIMER::*, DPI_PPM::*;
(   // input
    input  logic        RST_X   ,
    input  logic        CLK     ,
    input  logic        FSTART  ,
    // output
    output st_isp_in    ISP_IN  ,
    output logic        DONE 
);
<<<<<<< HEAD
    localparam string P_SOURCE_PPM = "../image/source.ppm";
=======
    localparam string P_SOURCE_PPM = "./image/source.ppm";
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    localparam P_FCYCLE     = 1;
    localparam P_VOB_NUM    = 4;
    localparam P_VBLANK_NUM = 8;
    localparam P_HBLANK_NUM = 40;

    IMAGE_DATA      im      ;
    int             frame   ;
    int             fcycle  ;
    int             fcount  ;
    int             hcount  ;
    int             vcount  ;
    st_image_info   info    ;
    t_isp_din[11:0] info_data;
    int             timer   ;

    function t_isp_din[11:0] F_INFO_DATA( st_image_info INFO );
        F_INFO_DATA[0]  = INFO.id;
        F_INFO_DATA[1]  = { INFO.bits_s, INFO.bits };
        F_INFO_DATA[2]  = INFO.color;
        F_INFO_DATA[3]  = INFO.flip;
        F_INFO_DATA[4]  = INFO.height[15:8];
        F_INFO_DATA[5]  = INFO.height[ 7:0];
        F_INFO_DATA[6]  = INFO.width[15:8];
        F_INFO_DATA[7]  = INFO.width[ 7:0];
        F_INFO_DATA[8]  = INFO.vob;
        F_INFO_DATA[9]  = INFO.para;
        F_INFO_DATA[10] = 0;
        F_INFO_DATA[11] = 0;
    endfunction

    initial begin
        int r;
        int header[4];
        timer       = DPI_TIMER::acquire();
<<<<<<< HEAD
        r = DPI_TIMER::reset( timer );
=======
        DPI_TIMER::reset( timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
        $display( "(IMAGE) start [real-time=%.2f]", DPI_TIMER::val(timer) );
        im = new();
        r = DPI_PPM::load( P_SOURCE_PPM, header, im.data );
        im.set_header( header );
        $display( "(IMAGE) load_ppm done [real-time=%.2f]", DPI_TIMER::val(timer) );
<<<<<<< HEAD
        r = DPI_PPM::save( "output/source.ppm", im.header, im.data );
=======
        r = DPI_PPM::save( "output/test.ppm", im.header, im.data );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
        $display( "(IMAGE) save_ppm done [real-time=%.2f]", DPI_TIMER::val(timer) );
        fcycle      = P_FCYCLE;
        hcount      = im.width/4 + P_HBLANK_NUM;
        vcount      = P_VOB_NUM + im.height + P_VBLANK_NUM;
        fcount      = hcount * vcount;
        info        = '0;
        info_data   = '0;
        info.id     = 0;
        info.bits_s = 0;
        info.bits   = 4;
        info.color  = 1;
        info.flip   = 0;
        info.height = im.height;
        info.width  = im.width;
        info.vob    = P_VOB_NUM;
        info.para   = 4;
        im.set_vob_random(257);
        im.add_blevel(128);
        im.set_bayer( info.flip );
        im.dead_vob(100);
<<<<<<< HEAD
        r = DPI_PPM::bayer( im.header, im.data, im.bayer, info.flip );
        im.dead_pix(1000);
        r = DPI_PPM::save_bayer( "output/source_bayer.ppm", im.header, im.bayer, info.flip );
    end

    final begin
        int r;
        r = DPI_TIMER::dispose( timer );
=======
        im.dead_pix(50000);
        DPI_PPM::bayer( im.header, im.data, im.bayer, info.flip );
        r = DPI_PPM::save_bayer( "output/test_bayer.ppm", im.header, im.bayer, info.flip );
    end

    final begin
        DPI_TIMER::dispose( timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    end

    default clocking cb@(posedge CLK);
    endclocking

    task TASK_HSYNC();
        ISP_IN.hsync    = 1;
        ##(1)
        ISP_IN.hsync    = 0;
    endtask

    task TASK_VBLANK();
        ISP_IN.vsync    = 0;
        ISP_IN.vob      = 0;
        ISP_IN.vpix     = 0;
        ISP_IN.vdone    = 0;
        ISP_IN.den      = 0;
        ISP_IN.data     = 0;
        TASK_HSYNC();
        ##(hcount-1);
    endtask

    task TASK_VSYNC();
        ISP_IN.vsync    = 1;
        ISP_IN.vob      = 0;
        ISP_IN.vpix     = 0;
        ISP_IN.vdone    = 0;
        ISP_IN.den      = 0;
        TASK_HSYNC();
        ISP_IN.den      = 1;
        for ( int h=0; h<3; h++ ) begin
            ISP_IN.data[0] = info_data[h*4+0];
            ISP_IN.data[1] = info_data[h*4+1];
            ISP_IN.data[2] = info_data[h*4+2];
            ISP_IN.data[3] = info_data[h*4+3];
            ##1;
        end
        ISP_IN.den      = 0;
        ISP_IN.hdone    = 1;
        ##1
        ISP_IN.hdone    = 0;
        ##(hcount-3-2);
    endtask

    task TASK_VDONE();
        ISP_IN.vsync    = 0;
        ISP_IN.vob      = 0;
        ISP_IN.vpix     = 0;
        ISP_IN.vdone    = 1;
        ISP_IN.den      = 0;
        ISP_IN.data     = 0;
        TASK_HSYNC();
        ##(hcount-1);
    endtask


    task TASK_VOB( int v );
        int hcycle;
        hcycle = im.width/4;
        ISP_IN.vsync    = 0;
        ISP_IN.vob      = 1;
        ISP_IN.vpix     = 0;
        ISP_IN.vdone    = 0;
        ISP_IN.den      = 0;
        ISP_IN.data     = '0;
        TASK_HSYNC();
        ISP_IN.den      = 1;
        for ( int h=0; h<hcycle; h++ ) begin
            ISP_IN.data[0] = im.bayer_vob[v][h*4+0];
            ISP_IN.data[1] = im.bayer_vob[v][h*4+1];
            ISP_IN.data[2] = im.bayer_vob[v][h*4+2];
            ISP_IN.data[3] = im.bayer_vob[v][h*4+3];
            ##1;
        end
        ISP_IN.den      = 0;
        ISP_IN.hdone    = 1;
        ##1
        ISP_IN.hdone    = 0;
        ##(hcount-hcycle-2);
    endtask

    task TASK_VPIX( int v );
        int hcycle;
        hcycle = im.width/4;
        ISP_IN.vsync    = 0;
        ISP_IN.vob      = 0;
        ISP_IN.vpix     = 1;
        ISP_IN.vdone    = 0;
        ISP_IN.den      = 0;
        ISP_IN.data     = '0;
        TASK_HSYNC();
        ISP_IN.den      = 1;
        for ( int h=0; h<hcycle; h++ ) begin
            ISP_IN.data[0] = im.bayer[v][h*4+0];
            ISP_IN.data[1] = im.bayer[v][h*4+1];
            ISP_IN.data[2] = im.bayer[v][h*4+2];
            ISP_IN.data[3] = im.bayer[v][h*4+3];
            ##1;
        end
        ISP_IN.den      = 0;
        ISP_IN.hdone    = 1;
        ##1
        ISP_IN.hdone    = 0;
        ##(hcount-hcycle-2);
    endtask

    task TASK_FRAME();
        TASK_VSYNC();
        for( int v=0; v<P_VOB_NUM; v++ )
            TASK_VOB( v );
        for( int v=0; v<im.height; v++ )
            TASK_VPIX( v );
        TASK_VDONE();
        for( int v=0; v<P_VBLANK_NUM-2; v++ )
            TASK_VBLANK();
    endtask

    initial begin
        DONE    = 0;
        ISP_IN  = '0;
        wait ( FSTART === 1 );
        ##1;
        for ( frame=0; frame<fcycle; frame++ )  begin :loop_frame
            $display( "(IMAGE) Frame %d Start  [sim-time=%0dus][real-time=%.0fsec]", frame, $time/1000,  DPI_TIMER::val(timer) );
            info.id     = frame;
            info_data   = F_INFO_DATA( info );
            TASK_FRAME();
        end
        repeat(64) TASK_VBLANK;
        DONE    = 1;
    end

endmodule :IMAGE
