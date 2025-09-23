
<<<<<<< HEAD
module top
=======
module TOP
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    import PKG_REG::*;
    import PKG_ISP::*;
();
    logic       rst_x       ;
    logic       clk         ;
    logic       rstart      ;
    logic       fstart      ;
    st_reg_ctrl reg_ctrl    ;
    st_isp_in   isp_in      ;
    logic       clk_out     ;
    st_isp_out  isp_out     ;
    logic       done        ;

    TB  U_TB (
        // input
        .DONE       ( done              ),
        // output
        .RST_X      ( rst_x             ),
        .CLK        ( clk               ),
        .RSTART     ( rstart            ),
        .FSTART     ( fstart            )
    );

    ISP_REG_CTRL  U_REG_CTRL (
        // input
        .RST_X      ( rst_x             ),
        .RSTART     ( rstart            ),
        // output
        .REG_CTRL   ( reg_ctrl          )
    );

    IMAGE  U_IMAGE (
        // input
        .RST_X      ( rst_x             ),
        .CLK        ( clk               ),
        .FSTART     ( fstart            ),
        // output
        .ISP_IN     ( isp_in            ),
        .DONE       ( done              )
    );

    ISP_TOP  U_ISP (    // DUT
        // input
        .RST_X      ( rst_x             ),
        .CLK_IN     ( clk               ),
        .REG_CTRL   ( reg_ctrl          ),
        .ISP_IN     ( isp_in            ),
        // output
        .REG_RODATA (                   ),
        .CLK_OUT    ( clk_out           ),
        .ISP_OUT    ( isp_out           )
    );

    IMAGE_RCV  #(.ST_OUT(st_crop_out))  U_RCV_CROP (
        // input
        .NAME       ( "crop"            ),
        .RST_X      ( U_ISP.U_CROP.RST_X),
        .CLK        ( U_ISP.U_CROP.CLK  ),
        .ISP        ( U_ISP.crop_out    )
    );

    IMAGE_RCV  #(.ST_OUT(st_dpc_out))  U_RCV_DPC (
        // input
        .NAME       ( "dpc"             ),
        .RST_X      ( U_ISP.U_DPC.RST_X ),
        .CLK        ( U_ISP.U_DPC.CLK   ),
        .ISP        ( U_ISP.dpc_out     )
    );


<<<<<<< HEAD
endmodule :top
=======
endmodule :TOP
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
