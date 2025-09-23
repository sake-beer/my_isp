`timescale  1ns/1ps
`default_nettype none

module ISP_REG_CTRL
    import PKG_REG::*;
    import PKG_FUNCS::*;
(   // input
    input wire  logic        RST_X       ,
    input wire  logic        RSTART      ,
    // output
    output      st_reg_ctrl  REG_CTRL
);
<<<<<<< HEAD
    localparam  P_REG_FILE  = "../config/reg.dat";
=======
    localparam  P_REG_FILE  = "config/reg.dat";
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    localparam  P_SETUP     = 30;
    localparam  P_WIDTH     = 40;
    localparam  P_HOLD      = 30;

    task TASK_REG_WRITE( int address, int data );
        REG_CTRL.waddr  = address;
        REG_CTRL.wdata  = data;
        #(P_SETUP);
        REG_CTRL.wen    = 1;
        #(P_WIDTH);
        REG_CTRL.wen    = 0;
        #(P_HOLD);
    endtask

    task TASK_REG_CONFIG( string file );
        int fd;
        fd = $fopen( file, "r" );
        if ( fd == 0 ) begin
            $display( "(ISP_REG_CTRL) [WARNING] cannot open reg config file '%0s'", file );
        end else begin
            while( $feof(fd) == 0 ) begin
                int n;
                string s;
                int a, d;
                n = $fgets( s, fd );
                F_DEL_CONTROL( s );
                F_DEL_COMMENT( s );
                n = $sscanf(s, "%h %h",a, d);
                // $display( "(ISP_REG_CTRL) '%0s' %0d", s, n);
                if ( n == 2 ) begin
                    TASK_REG_WRITE( a, d );
                    $display( "(ISP_REG_CTRL) Write reg: addr=%04hh data=%02hh", a, d );
                end
            end
            $fclose( fd );
            $fflush();
        end
    endtask

    initial begin
        REG_CTRL.reset_x    = 0;
        REG_CTRL.wen        = 0;
        REG_CTRL.waddr      = 0;
        REG_CTRL.wdata      = 0;
        REG_CTRL.raddr      = 0;
        wait ( RSTART === 1 );
        REG_CTRL.reset_x    = 1;
        #(100);
        TASK_REG_CONFIG( P_REG_FILE );
    end

endmodule :ISP_REG_CTRL
