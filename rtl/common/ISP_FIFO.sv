// ISP_FIFO
`default_nettype none

module ISP_FIFO
    import PKG_ISP::*;
#( parameter type ST_DATA = st_isp_in )
(    // input
    input  wire logic   RST_X       ,
    input  wire logic   CLK_WR      ,
    input  wire ST_DATA IN          ,
    input  wire logic   CLK_RD      ,
    // output
    output      ST_DATA OUT         
);
    localparam P_STAGE  = 8;
    localparam P_W_AD   = 3;
    localparam P_READY  = 3;

// Wires
    typedef logic[P_W_AD-1:0]   t_a     ;
    struct packed {
        t_a                     ad_p    ;
        t_a                     ad      ;
        logic[P_STAGE-1:0]      en      ;
        logic                   ready_p ;
        logic                   ready   ;
    } wr;
    struct packed {
        t_a                     ad_p    ;
        t_a                     ad      ;
        logic                   ready   ;
    } rd;
    struct packed {
        ST_DATA                 din     ;
        ST_DATA[P_STAGE-1:0]    fifo    ;
        ST_DATA                 out_p   ;
        ST_DATA                 out     ;
    } data;

// Module
    ISP_SYNC  U_SYNC_READY ( .RST_X(RST_X), .CLK(CLK_RD), .IN(wr.ready), .OUT(rd.ready) );

// Input
    assign  data.din    = IN;

// Combination
    assign  wr.ad_p     = wr.ad + 'd1;
    assign  wr.ready_p  = (wr.ad == P_READY);
    assign  rd.ad_p     = (rd.ready)? rd.ad + 'd1 : rd.ad;
    assign  data.out_p  = (rd.ready)? data.fifo[rd.ad] : '0;

// Flip-flop
    always_ff @( negedge RST_X or posedge CLK_WR ) begin
        if ( ~RST_X ) begin
            wr.ad       <= 'd0  ;
            wr.ready    <= 'd0  ;
        end else begin
            wr.ad       <= wr.ad_p      ;
            wr.ready    <= wr.ready_p   ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK_RD ) begin
        if ( ~RST_X ) begin
            rd.ad       <= 'd0  ;
            ata.dout    <= 'd0  ;
        end else begin
            rd.ad       <= rd.ad_p      ;
            ata.dout    <= data.out     ;
        end
    end

// Output
    assign  OUT     = data.out  ;

endmodule :ISP_FIFO
