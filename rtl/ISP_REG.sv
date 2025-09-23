// ISP_REG
`default_nettype none

module ISP_REG
    import PKG_REG::*;
    import PKG_ISP::*;
(   // input
    input wire  logic            RST_X       ,
    input wire  logic            CLK         ,
    input wire  st_reg_ctrl      REG_CTRL    ,
    input wire  st_isp_in        ISP_IN      ,
    // output
    output      t_reg_data       REG_RODATA  ,
    output      st_isp_in        ISP_START  
);
    localparam logic[0:511][7:0] P_REG_INIT = {
        /*[  0.. 15]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 16.. 31] CROP*/  8'h03, 8'h00, 8'h00, 8'h01, 8'he8, 8'h00, 8'h00, 8'h02, 8'h88, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 32.. 47] DPC */  8'h03, 8'h01, 8'h00, 8'h00, 8'h40, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 48.. 63] BLC */  8'h01, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 64.. 79]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 80.. 95]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[ 96..111]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[112..127]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[128..143]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[144..159]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[160..175]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[176..191]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[192..207]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[208..223]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[224..239]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[240..255]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[256..271]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[272..287]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[288..303]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[304..319]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[320..335]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[336..351]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[352..367]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[368..383]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[384..399]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[400..415]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[416..431]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[432..447]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[448..463]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[464..479]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[480..495]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, //
        /*[496..511]     */  8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00  //
    };

// Wires
    typedef logic[7:0]      t_count ;
    struct packed {
        st_reg_ctrl         reg_ctrl;
        logic               vsync   ;
        logic               hsync   ;
        logic               hdone   ;
        logic               den     ;
    } in;
    struct packed {
        struct packed {
            logic[511:0]    wr      ;
        } regs;
        logic               trig    ;
        struct packed {
            logic           en_p    ;
            logic           en      ;
            logic[1:0]      count_p ;
            logic[1:0]      count   ;
            logic           done_p  ;
            logic           done    ;
            logic[2:0]      wr      ;
        } info;
        logic               en_p    ;
        logic               en      ;
        t_count             count_p ;
        t_count             count   ;
        logic               den_p   ;
        logic               den     ;
        logic               done_p  ;
        logic               done    ;
    } ctrl;
    struct packed {
        logic               hdone_p ;
        logic               hdone   ;
        logic               den_p   ;
        logic               den     ;
    } out;
    struct packed {
        t_isp_din[3:0]      din     ;
        t_reg_data[3:0]     dinfo   ;
        t_reg_data[11:0]    info    ;
        t_reg_data[511:0]   regs    ;
        t_reg_data          ro      ;
        t_isp_din[3:0]      dout_p  ;
        t_isp_din[3:0]      dout    ;
    } data;

// Input
    assign  in.reg_ctrl     = REG_CTRL              ;
    assign  in.vsync        = ISP_IN.vsync          ;
    assign  in.hsync        = ISP_IN.hsync          ;
    assign  in.hdone        = ISP_IN.hdone          ;
    assign  in.den          = ISP_IN.den            ;
    assign  data.din        = ISP_IN.data           ;
    assign  data.dinfo[0]   = ISP_IN.data[0][7:0]   ;
    assign  data.dinfo[1]   = ISP_IN.data[1][7:0]   ;
    assign  data.dinfo[2]   = ISP_IN.data[2][7:0]   ;
    assign  data.dinfo[3]   = ISP_IN.data[3][7:0]   ;

// Combination
    generate
        for ( genvar i=0; i<512; i++ ) begin :loop_wr_ctrl
            assign  ctrl.regs.wr[i] = in.reg_ctrl.wen & (in.reg_ctrl.waddr[8:0] == i[8:0]);
        end
    endgenerate
    assign  data.ro             = data.regs[in.reg_ctrl.raddr];
    assign  ctrl.trig           = in.vsync & in.hsync;
    assign  ctrl.info.en_p      = (ctrl.trig)? 1'b1 : (ctrl.info.done)? 1'b0 : ctrl.info.en;
    assign  ctrl.info.count_p   = (ctrl.trig)? 'd0 : (in.den)? ctrl.info.count + 'd1 : ctrl.info.count;
    assign  ctrl.info.done_p    = (ctrl.info.count == 'd2) & in.den;
    assign  ctrl.info.wr[0]     = ctrl.info.en & (ctrl.info.count == 'd0) & in.den;
    assign  ctrl.info.wr[1]     = ctrl.info.en & (ctrl.info.count == 'd1) & in.den;
    assign  ctrl.info.wr[2]     = ctrl.info.en & (ctrl.info.count == 'd2) & in.den;
    assign  ctrl.en_p           = (ctrl.trig)? 1'b1 : (out.hdone)? 1'b0 : ctrl.en;
    assign  ctrl.count_p        = (ctrl.trig)? 'd0 : (out.den)? ctrl.count + 'd1 : ctrl.count;
    assign  ctrl.done_p         = (ctrl.count == 'd130);
    assign  ctrl.den_p          = (in.den)? 1'b1 : (ctrl.done_p)? 1'b0 : ctrl.den;
    always_comb begin
        out.hdone_p             = (in.vsync)? ctrl.done_p : in.hdone;
        out.den_p               = (in.vsync)? ctrl.den_p  : in.den;
        if ( ~in.vsync ) begin
            data.dout_p         = data.din;
        end else if ( ctrl.count_p[7] ) begin
            data.dout_p[0]      = ((ctrl.count_p[6:2]== 'd0) & (ctrl.count_p[1:0] != 'd3))? { 4'b0, data.info[{ctrl.count_p[1:0],2'd0} ]} : '0;
            data.dout_p[1]      = ((ctrl.count_p[6:2]== 'd0) & (ctrl.count_p[1:0] != 'd3))? { 4'b0, data.info[{ctrl.count_p[1:0],2'd1} ]} : '0;
            data.dout_p[2]      = ((ctrl.count_p[6:2]== 'd0) & (ctrl.count_p[1:0] != 'd3))? { 4'b0, data.info[{ctrl.count_p[1:0],2'd2} ]} : '0;
            data.dout_p[3]      = ((ctrl.count_p[6:2]== 'd0) & (ctrl.count_p[1:0] != 'd3))? { 4'b0, data.info[{ctrl.count_p[1:0],2'd3} ]} : '0;
        end else begin
            data.dout_p[0]      = { 4'b0, data.regs[{ctrl.count_p[6:0],2'd0} ]};
            data.dout_p[1]      = { 4'b0, data.regs[{ctrl.count_p[6:0],2'd1} ]};
            data.dout_p[2]      = { 4'b0, data.regs[{ctrl.count_p[6:0],2'd2} ]};
            data.dout_p[3]      = { 4'b0, data.regs[{ctrl.count_p[6:0],2'd3} ]};
        end
    end

// Flip-Flop
    generate
        for ( genvar i=0; i<512; i++ ) begin :loop_wr_regs
            always_ff @( negedge in.reg_ctrl.reset_x or posedge ctrl.regs.wr[i] ) begin
                if ( ~in.reg_ctrl.reset_x ) begin
                    data.regs[i]    <= P_REG_INIT[i];
                end else begin
                    data.regs[i]    <= in.reg_ctrl.wdata;
                end
            end
        end
        for ( genvar i=0; i<3; i++ ) begin :loop_wr_info
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
                    data.info[i*4+3:i*4]    <= 'd0;
                end else if ( ctrl.info.wr[i] ) begin
                    data.info[i*4+3:i*4]    <= data.dinfo;
                end
            end
        end
    endgenerate

    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.info.en    <= 1'b0 ;
            ctrl.info.count <= 'd0  ;
            ctrl.info.done  <= 'd0  ;
        end else begin
            ctrl.info.en    <= ctrl.info.en_p   ;
            ctrl.info.count <= ctrl.info.count_p;
            ctrl.info.done  <= ctrl.info.done_p ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.en         <= 1'b0 ;
            ctrl.count      <= 'd0  ;
            ctrl.done       <= 1'b0 ;
            ctrl.den        <= 1'b0 ;
        end else if ( ctrl.trig | ctrl.en ) begin
            ctrl.en         <= ctrl.en_p    ;
            ctrl.count      <= ctrl.count_p ;
            ctrl.done       <= ctrl.done_p  ;
            ctrl.den        <= ctrl.den_p   ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            out.hdone       <= 1'b0 ;
            out.den         <= 1'b0 ;
        end else begin
            out.hdone       <= out.hdone_p  ;
            out.den         <= out.den_p    ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            data.dout       <= 'd0  ;
        end else if ( out.den_p ) begin
            data.dout       <= data.dout_p  ;
        end
    end

// Output
    assign  REG_RODATA      = data.ro       ;
    assign  ISP_START.vsync = ISP_IN.vsync  ;
    assign  ISP_START.vob   = ISP_IN.vob    ;
    assign  ISP_START.vpix  = ISP_IN.vpix   ;
    assign  ISP_START.vdone = ISP_IN.vdone  ;
    assign  ISP_START.hsync = ISP_IN.hsync  ;
    assign  ISP_START.hdone = out.hdone     ;
    assign  ISP_START.den   = out.den       ;
    assign  ISP_START.data  = data.dout     ;

endmodule :ISP_REG
