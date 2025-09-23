// ISP_TOP
`default_nettype none

module ISP_TOP
    import PKG_REG::*;
    import PKG_ISP::*;
(   // input
    input wire  logic        RST_X       ,
    input wire  logic        CLK_IN      ,
    input wire  st_reg_ctrl  REG_CTRL    ,
    input wire  st_isp_in    ISP_IN      ,
    // output
    output      t_reg_data   REG_RODATA  ,
    output      logic        CLK_OUT     ,
    output      st_isp_out   ISP_OUT 
);
// Wires
    logic           clk_crop    ;
    logic           clk_dpc     ;
    logic           clk_blc     ;
    logic           clk_dout    ;
    t_reg_data[3:0] reg_data    ;
    st_isp_in       isp_start   ;
    st_crop_out     crop_out    ;
    st_dpc_out      dpc_out     ;
    st_blc_out      blc_out     ;

// Clocks
    assign  clk_crop = CLK_IN   ;
    assign  clk_dpc  = CLK_IN   ;
    assign  clk_blc  = CLK_IN   ;

// Modules
    ISP_REG  U_REG (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK_IN        ),
        .REG_CTRL   ( REG_CTRL      ),
        .ISP_IN     ( ISP_IN        ),
        // output
        .REG_RODATA ( REG_RODATA    ),
        .ISP_START  ( isp_start     )
    );

    ISP_CROP  U_CROP (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( clk_crop      ),
        .CROP_IN    ( isp_start     ),
        // output
        .CROP_OUT   ( crop_out      )
    );
    ISP_DPC  U_DPC (

        // input
        .RST_X      ( RST_X         ),
        .CLK        ( clk_dpc       ),
        .DPC_IN     ( crop_out      ),
        // output
        .DPC_OUT    ( dpc_out       )
    );

/*
    ISP_BLC  U_BLC (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( clk_blc       ),
        .BLC_IN     ( dpc_out       ),
        // output
        .BLC_OUT    ( blc_out       )
    );

    ISP_DOUT  U_DOUT (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( clk_dout      ),
        .DOUT_IN    ( blc_out       ),
        // output
        .CLK_OUT    ( CLK_OUT       ),
        .DOUT_OUT   ( ISP_OUT       )
    );
*/

endmodule :ISP_TOP
