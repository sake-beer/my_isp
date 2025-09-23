`timescale  1ns/1ps


module TB
    import DPI_TIMER::*;
(
    input  logic    DONE    ,
    output logic    RST_X   ,
    output logic    CLK     ,
    output logic    RSTART  ,
    output logic    FSTART   
);
    localparam  P_PERIOD = 10;

    event   e_standby;
    event   e_clocking;
    event   e_run;
    event   e_finish;
    int     timer;

    function void F_LOG( string s );
        $display( "(TB) %-40s  [sim-time=%0d][real-rime=%0d]", s, $time, DPI_TIMER::val(timer) );
    endfunction


    initial begin
        timer = DPI_TIMER::acquire();
        F_LOG( "Start simulation" );
        #(1000) ->e_standby;
        #(10000) ->e_clocking;
        #(1000) ->e_run;
    end

    final begin
<<<<<<< HEAD
        int r;
        r = DPI_TIMER::dispose( timer );
=======
        DPI_TIMER::dispose( timer );
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    end

    initial begin
        RST_X   = 0;
        RSTART  = 0;
        wait( e_standby.triggered );
        F_LOG( "Release reset" );
        RST_X = 1;
        #(500)  RSTART = 1;
        #(10)   RSTART = 0;
    end

    initial begin
        CLK     = 0;
        @( e_clocking.triggered );
        F_LOG( "Start clocking" );
        forever #(P_PERIOD/2) CLK = ~CLK;
    end
    default clocking cb@(posedge CLK);
    endclocking

    initial begin
        FSTART  = 0;
        wait( e_run.triggered );
        F_LOG( "Start running" );
        FSTART  = 1;
        ##1
        FSTART  = 0;
        wait( DONE === 1 );
        -> e_finish;
    end

    initial begin
        wait( e_finish.triggered );
        F_LOG( "Finish simulation" );
        $finish();
    end

endmodule :TB
