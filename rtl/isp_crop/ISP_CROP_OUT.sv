// ISP_CROP_OUT
`default_nettype none

module ISP_CROP_OUT
    import PKG_REG::*;
    import PKG_ISP::*;
(    // input
    input  wire logic           RST_X       ,
    input  wire logic           CLK         ,
    input  wire st_image_info   INFO        ,
    input  wire st_isp_reg_crop REGS        ,
    input  wire st_crop_out     CORE_OUT    ,
    // output
    output      st_crop_out     CROP_OUT    
);
// Wires
    st_isp_reg_crop     regs_in ;
    st_crop_out         in      ;
    struct packed {
        logic           trig    ;
        logic           en_p    ;
        logic           en      ;
        logic[15:0]     count_p ;
        logic[15:0]     count   ;
    } ctrl;
    struct packed {
        st_image_info   in      ;
        st_image_info   out     ;
        t_info_data     dout    ;
    } info;
    st_crop_out         out_p   ;
    st_crop_out         out     ;

// Input
    assign  info.in         = INFO          ;
    assign  regs_in         = REGS          ;
    assign  in              = CORE_OUT      ;

// Combination
    assign  ctrl.trig           = in.vsync & in.hsync;
    assign  ctrl.en_p           = (ctrl.trig)? 1'b1 : (out.hdone)? 1'b0 : ctrl.en;
    assign  ctrl.count_p        = (ctrl.trig)? 'd0 : (in.den)? ctrl.count + 'd1 : ctrl.count;
    assign  info.out.id         = info.in.id         ;
    assign  info.out.bits_s     = info.in.bits_s     ;
    assign  info.out.bits       = info.in.bits       ;
    assign  info.out.color      = info.in.color      ;
    assign  info.out.flip       = info.in.flip       ;
    assign  info.out.height     = (regs_in.en[1])? regs_in.v_height : info.in.height    ;
    assign  info.out.width      = (regs_in.en[0])? regs_in.h_width  : info.in.width     ;
    assign  info.out.vob        = info.in.vob        ;
    assign  info.out.para       = info.in.para       ;
    assign  info.dout           = F_INFO2INFODATA( info.out );
    assign  out_p.vsync         = in.vsync  ;
    assign  out_p.vob           = in.vob    ;
    assign  out_p.vpix          = in.vpix   ;
    assign  out_p.vdone         = in.vdone  ;
    assign  out_p.hsync         = in.hsync  ;
    assign  out_p.hdone         = in.hdone  ;
    assign  out_p.den           = in.den    ;
    always_comb begin
        if      ( ~in.vsync           ) begin
            out_p.data      = in.data;
        end else if ( ctrl.count == 'd128 ) begin
            out_p.data[0]       = info.dout[0];
            out_p.data[1]       = info.dout[1];
            out_p.data[2]       = info.dout[2];
            out_p.data[3]       = info.dout[3];
        end else if ( ctrl.count == 'd129 ) begin
            out_p.data[0]       = info.dout[4];
            out_p.data[1]       = info.dout[5];
            out_p.data[2]       = info.dout[6];
            out_p.data[3]       = info.dout[7];
        end else if ( ctrl.count == 'd130 ) begin
            out_p.data[0]       = info.dout[8];
            out_p.data[1]       = info.dout[9];
            out_p.data[2]       = 'd0;
            out_p.data[3]       = 'd0;
        end else begin
            out_p.data          = in.data;
        end
    end

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.en     <= 1'b0  ;
            ctrl.count  <= 'd0   ;
        end else if ( ctrl.trig | ctrl.en ) begin
            ctrl.en     <= ctrl.en_p       ;
            ctrl.count  <= ctrl.count_p    ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.hsync   <= 1'b0 ;
            out.hdone   <= 1'b0 ;
            out.den     <= 1'b0 ;
        end else begin
            out.hsync   <= out_p.hsync  ;
            out.hdone   <= out_p.hdone  ;
            out.den     <= out_p.den    ;
        end
    end

    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.vsync   <= 1'b0 ;
            out.vob     <= 1'b0 ;
            out.vpix    <= 1'b0 ;
            out.vdone   <= 1'b0 ;
        end else if ( out_p.hsync ) begin
            out.vsync   <= out_p.vsync  ;
            out.vob     <= out_p.vob    ;
            out.vpix    <= out_p.vpix   ;
            out.vdone   <= out_p.vdone  ;
        end
    end

    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.data    <= '0   ;
        end else if ( out_p.den ) begin
            out.data    <= out_p.data   ;
        end
    end

// Output
    assign  CROP_OUT    = out   ;

endmodule :ISP_CROP_OUT
