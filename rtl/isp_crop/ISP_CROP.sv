// ISP_CROP
`default_nettype none

module ISP_CROP
    import PKG_ISP::*;
    import PKG_REG::*;
(    // input
    input wire  logic       RST_X       ,
    input wire  logic       CLK         ,
    input wire  st_isp_in   CROP_IN     ,
    // output
    output      st_crop_out CROP_OUT    
);
// Wires
    st_image_info   info        ;
    st_isp_reg_crop regs        ;
    st_crop_out     core_out    ;

// Modules
    ISP_CROP_INFO  U_INFO (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .CROP_IN    ( CROP_IN       ),
        // output
        .INFO       ( info          ),
        .REGS       ( regs          )
    );

    ISP_CROP_CORE  U_CORE (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .INFO       ( info          ),
        .REGS       ( regs          ),
        .CORE_IN    ( CROP_IN       ),
        // output
        .CORE_OUT   ( core_out      )
    );

    ISP_CROP_OUT  U_OUT (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .INFO       ( info          ),
        .REGS       ( regs          ),
        .CORE_OUT   ( core_out      ),
        // output
        .CROP_OUT   ( CROP_OUT      )
    );

endmodule :ISP_CROP
