// ISP_CROP_CORE
`default_nettype none

module ISP_CROP_CORE
    import PKG_REG::*;
    import PKG_ISP::*;
(    // input
    input wire  logic            RST_X       ,
    input wire  logic            CLK         ,
    input wire  st_image_info    INFO        ,
    input wire  st_isp_reg_crop  REGS        ,
    input wire  st_isp_in        CORE_IN     ,
    // output
    output      st_crop_out      CORE_OUT     
);
// Wires
    struct packed {
        logic[1:0]      en      ;
        logic[15:0]     v_start ;
        logic[15:0]     v_height;
        logic[15:0]     h_start ;
        logic[15:0]     h_width ;
    } crop;
    st_image_info       info_in ;
    st_isp_reg_crop     regs_in ;
    st_isp_in           in      ;
    struct packed {
        logic           den_d   ;
        struct packed {
            logic       crop    ;
            logic[15:0] start   ;
            logic[15:0] stop    ;
            logic       ven_p   ;
            logic       ven     ;
            logic[15:0] count_p ;
            logic[15:0] count   ;
        } vpix;
        struct packed {
            logic       crop    ;
            logic[15:0] start   ;
            logic[15:0] stop    ;
            logic       trig    ;
            logic       en_p    ;
            logic       en      ;
            logic[15:0] count_p ;
            logic[15:0] count   ;
            logic       hen_p   ;
            logic       hen     ;
        } hpix;
    } ctrl;
    st_crop_out         out_p   ;
    st_crop_out         out     ;

// Input
    assign  crop.en         = REGS.en       ;
    assign  crop.v_start    = REGS.v_start  ;
    assign  crop.v_height   = REGS.v_height ;
    assign  crop.h_start    = REGS.h_start  ;
    assign  crop.h_width    = REGS.h_width  ;
    assign  info_in         = INFO          ;
    assign  regs_in         = REGS          ;
    assign  in              = CORE_IN       ;

// Combination
    assign  ctrl.vpix.crop      = crop.en[1];
    assign  ctrl.vpix.start     = crop.v_start;
    assign  ctrl.vpix.stop      = crop.v_start + crop.v_height;
    assign  ctrl.vpix.count_p   = (in.vsync | in.vob)? 'd0 : (in.vpix)? ctrl.vpix.count + 'd1 : ctrl.vpix.count;
    always_comb begin
        if      ( ~in.vpix                           ) ctrl.vpix.ven_p  = 1'b1;
        else if ( ~ctrl.vpix.crop                    ) ctrl.vpix.ven_p  = 1'b1;
        else if ( ctrl.vpix.count == ctrl.vpix.stop  ) ctrl.vpix.ven_p  = 1'b0;
        else if ( ctrl.vpix.count == ctrl.vpix.start ) ctrl.vpix.ven_p  = 1'b1;
        else if ( ctrl.vpix.count == 'd0             ) ctrl.vpix.ven_p  = (ctrl.vpix.start == 'd0);
        else                                           ctrl.vpix.ven_p  = ctrl.vpix.ven;
    end
    assign  ctrl.hpix.crop      = crop.en[0];
    assign  ctrl.hpix.start     = (crop.h_start)>>2;
    assign  ctrl.hpix.stop      = (crop.h_start + crop.h_width)>>2;
    assign  ctrl.hpix.trig      = (in.vob | in.vpix) & in.hsync;
    assign  ctrl.hpix.en_p      = (ctrl.hpix.trig)? 1'b1 : (out.hdone)? 1'b0 : ctrl.hpix.en;
    assign  ctrl.hpix.count_p   = (ctrl.hpix.trig)? 'd0 : (in.den)? ctrl.hpix.count + 'd1 : ctrl.hpix.count;
    always_comb begin
        if      ( ~(in.vob | in.vpix)                ) ctrl.hpix.hen_p  = 1'b1;
        else if ( ~ctrl.hpix.crop                    ) ctrl.hpix.hen_p  = 1'b1;
        else if ( ctrl.hpix.count == ctrl.hpix.stop  ) ctrl.hpix.hen_p  = 1'b0;
        else if ( ctrl.hpix.count == ctrl.hpix.start ) ctrl.hpix.hen_p  = 1'b1;
        else if ( ctrl.hpix.count == 'd0             ) ctrl.hpix.hen_p  = (ctrl.hpix.start == 'd0);
        else                                           ctrl.hpix.hen_p  = ctrl.hpix.hen;
    end
    assign  out_p.vsync         = in.vsync;
    assign  out_p.vob           = in.vob;
    assign  out_p.vpix          = in.vpix & ctrl.vpix.ven_p;
    assign  out_p.vdone         = in.vdone;
    assign  out_p.hsync         = in.hsync;
    assign  out_p.hdone         = in.hdone;
    assign  out_p.den           = (in.vob | in.vpix)? ctrl.vpix.ven & ctrl.hpix.hen_p & in.den : in.den;
    assign  out_p.data          = in.data;

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.den_d      <= 1'b0 ;
        end else begin
            ctrl.den_d      <= in.den       ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.hpix.en    <= 1'b0 ;
            ctrl.hpix.count <= 'd0  ;
            ctrl.hpix.hen   <= 1'b0 ;
        end else if ( ctrl.hpix.trig | ctrl.hpix.en ) begin
            ctrl.hpix.en    <= ctrl.hpix.en_p       ;
            ctrl.hpix.count <= ctrl.hpix.count_p    ;
            ctrl.hpix.hen   <= ctrl.hpix.hen_p      ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.vpix.count <= 'd0  ;
            ctrl.vpix.ven   <= 1'b0 ;
            out.vsync       <= 1'b0 ;
            out.vob         <= 1'b0 ;
            out.vpix        <= 1'b0 ;
            out.vdone       <= 1'b0 ;
        end else if ( out_p.hsync ) begin
            ctrl.vpix.count <= ctrl.vpix.count_p    ;
            ctrl.vpix.ven   <= ctrl.vpix.ven_p      ;
            out.vsync       <= out_p.vsync          ;
            out.vob         <= out_p.vob            ;
            out.vpix        <= out_p.vpix           ;
            out.vdone       <= out_p.vdone          ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.hsync           <= 1'b0 ;
            out.hdone           <= 1'b0 ;
            out.den             <= 1'b0 ;
        end else begin
            out.hsync           <= out_p.hsync  ;
            out.hdone           <= out_p.hdone  ;
            out.den             <= out_p.den    ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.data            <= '0   ;
        end else if ( out_p.den ) begin
            out.data            <= out_p.data   ;
        end
    end

// Output
    assign  CORE_OUT    = out   ;

endmodule :ISP_CROP_CORE
