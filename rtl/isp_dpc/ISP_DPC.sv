// ISP_DPC
`default_nettype none

module ISP_DPC
    import PKG_ISP::*;
    import PKG_REG::*;
(    // input
    input wire  logic       RST_X       ,
    input wire  logic       CLK         ,
    input wire  st_dpc_in   DPC_IN      ,
    // output
    output      st_dpc_out  DPC_OUT     
);
// Wires
    st_image_info   info        ;
    st_isp_reg_dpc  regs        ;
    struct packed {
        st_dpc_buf_ctrl ctrl    ;
        st_dpc_buf_rdq  rdq     ;
    } buff;
    st_dpc_ctrl     ctrl        ;

// Modules
    ISP_DPC_INFO  U_INFO (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .DPC_IN     ( DPC_IN        ),
        // output
        .INFO       ( info          ),
        .REGS       ( regs          )
    );

    ISP_DPC_CTRL  U_CTRL (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .INFO       ( info          ),
        .REGS       ( regs          ),
        .DPC_IN     ( DPC_IN        ),
        // output
        .BUF_CTRL   ( buff.ctrl     ),
        .CTRL       ( ctrl          )
    );

    ISP_DPC_BUFF  U_BUFF (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .CTRL       ( buff.ctrl     ),
        // output
        .RDQ        ( buff.rdq      )
    );

    ISP_DPC_CORE  U_CORE (
        // input
        .RST_X      ( RST_X         ),
        .CLK        ( CLK           ),
        .INFO       ( info          ),
        .REGS       ( regs          ),
        .CTRL       ( ctrl          ),
        .RDQ        ( buff.rdq      ),
        // output
        .CORE_OUT   ( DPC_OUT       )
    );

endmodule :ISP_DPC
