// ISP_DPC_INFO
`default_nettype none

module ISP_DPC_INFO
    import PKG_REG::*;
    import PKG_ISP::*;
(    // input
    input  wire logic           RST_X       ,
    input  wire logic           CLK         ,
    input  wire st_dpc_in       DPC_IN      ,
    // output
    output      st_image_info   INFO        ,
    output      st_isp_reg_dpc  REGS        
);
// Wires
    struct packed {
        logic           vsync   ;
        logic           hsync   ;
        logic           den     ;
        logic[3:0][7:0] data    ;
    } in;
    struct packed {
        logic           trig    ;
        logic           done    ;
        logic           en_p    ;
        logic           en      ;
        logic[7:0]      count_p ;
        logic[7:0]      count   ;
        logic[2:0]      info_lat;
        logic[1:0]      regs_lat;
    } ctrl;
    struct packed {
        logic[11:0][7:0] din    ;
        st_image_info   in      ;
    } info;
    struct packed {
        st_isp_reg_dpc  in_p    ;
        st_isp_reg_dpc  in      ;
    } regs;

// Input
    assign  in.vsync    = DPC_IN.vsync          ;
    assign  in.hsync    = DPC_IN.hsync          ;
    assign  in.den      = DPC_IN.den            ;
    assign  in.data[0]  = DPC_IN.data[0][7:0]   ;
    assign  in.data[1]  = DPC_IN.data[1][7:0]   ;
    assign  in.data[2]  = DPC_IN.data[2][7:0]   ;
    assign  in.data[3]  = DPC_IN.data[3][7:0]   ;

// Combination
    assign  ctrl.trig               = in.vsync & in.hsync   ;
    assign  ctrl.en_p               = (ctrl.trig)? 1'b1 : (ctrl.done)? 1'b0 : ctrl.en;
    assign  ctrl.count_p            = (ctrl.trig)? 'd0 : (in.den)? ctrl.count + 'd1 : ctrl.count;
    assign  ctrl.done               = (ctrl.count == 'd131);
    assign  ctrl.info_lat[0]        = (ctrl.count == 'd128) & in.den;
    assign  ctrl.info_lat[1]        = (ctrl.count == 'd129) & in.den;
    assign  ctrl.info_lat[2]        = (ctrl.count == 'd130) & in.den;
    assign  ctrl.regs_lat[0]        = (ctrl.count == 'd8) & in.den;
    assign  ctrl.regs_lat[1]        = (ctrl.count == 'd9) & in.den;
    assign  regs.in_p.en            = in.data[0][1:0];
    assign  regs.in_p.threshold     = { in.data[1], in.data[2] };
    assign  regs.in_p.threshold_vob = { in.data[3], in.data[0] };
    assign  info.in                 = F_INFODATA2INFO( info.din[9:0] );

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.en             <= 1'b0 ;
            ctrl.count          <= 'd0  ;
        end else if ( ctrl.trig | ctrl.en ) begin
            ctrl.en             <= ctrl.en_p    ;
            ctrl.count          <= ctrl.count_p ;
        end
    end
    generate
        for ( genvar i=0; i<3; i++ ) begin :loop_info_lat
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
                    info.din[i*4+3:i*4]     <= '0;
                end else if ( ctrl.info_lat[i] ) begin
                    info.din[i*4+3:i*4]     <= in.data;
                end
            end
        end
    endgenerate
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            regs.in.en                  <= 'd0  ;
            regs.in.threshold           <= 'd0  ;
            regs.in.threshold_vob[15:8] <= 'd0  ;
        end else if ( ctrl.regs_lat[0] ) begin
            regs.in.en                  <= regs.in_p.en                 ;
            regs.in.threshold           <= regs.in_p.threshold          ;
            regs.in.threshold_vob[15:8] <= regs.in_p.threshold_vob[15:8];
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            regs.in.threshold_vob[7:0]  <= 'd0  ;
        end else if ( ctrl.regs_lat[1] ) begin
            regs.in.threshold_vob[7:0]  <= regs.in_p.threshold_vob[7:0] ;
        end
    end

// Output
    assign  REGS        = regs.in   ;
    assign  INFO        = info.in   ;

endmodule :ISP_DPC_INFO
