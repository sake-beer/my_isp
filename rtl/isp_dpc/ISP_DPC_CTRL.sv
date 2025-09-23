// ISP_DPC_CTRL
`default_nettype none

module ISP_DPC_CTRL
    import PKG_REG::*;
    import PKG_ISP::*;
(    // input
    input wire  logic           RST_X       ,
    input wire  logic           CLK         ,
    input wire  st_image_info   INFO        ,
    input wire  st_isp_reg_dpc  REGS        ,
    input wire  st_dpc_in       DPC_IN      ,
    // output
    output      st_dpc_buf_ctrl BUF_CTRL    ,
    output      st_dpc_ctrl     CTRL        
);
// Wires
    typedef struct packed {
        logic           vsync  ;
        logic           vob    ;
        logic           vpix   ;
        logic           vdone  ;
    } st_v;
    struct packed {
        logic[1:0]      dpc_en  ;
        logic[15:0]     width   ;
        st_v            v       ;
        logic           hsync   ;
        logic           hdone   ;
        logic           den     ;
        t_isp_din[3:0]  data    ;
    } in;
    struct packed {
        st_v[5:0]       v_d     ;
        logic           hsync_d ;
        logic[2:0]      sel_top ;
        struct packed {
            logic       ven     ;
            logic[2:0]  sel_p   ;
            logic[2:0]  sel     ;
            logic[5:0][2:0]  sel_d  ;
        } wr;
        struct packed {
            st_v        v       ;
            logic       ven     ;
            logic       edge_t_p;
            logic       edge_t  ;
            logic       edge_b_p;
            logic       edge_b  ;
            logic[2:0][2:0] sel_p   ;
            logic[2:0][2:0] sel     ;
            logic       trig    ;
            logic       trig_d  ;
            logic       en_p    ;
            logic       en      ;
            logic[15:0] num     ;
            logic[15:0] count_p ;
            logic[15:0] count   ;
            logic       ren_p   ;
            logic       ren     ;
            logic       head_p  ;
            logic       head    ;
            logic       tail_p  ;
            logic       tail    ;
            logic       done_p  ;
            logic       done    ;
        } rd;
    } ctrl;
    struct packed {
        st_dpc_buf_ctrl buff    ;
        st_dpc_ctrl     ctrl    ;
    } out;

// Input
    assign  in.dpc_en       = REGS.en       ;
    assign  in.width        = INFO.width    ;
    assign  in.v.vsync      = DPC_IN.vsync  ;
    assign  in.v.vob        = DPC_IN.vob    ;
    assign  in.v.vpix       = DPC_IN.vpix   ;
    assign  in.v.vdone      = DPC_IN.vdone  ;
    assign  in.hsync        = DPC_IN.hsync  ;
    assign  in.hdone        = DPC_IN.hdone  ;
    assign  in.den          = DPC_IN.den    ;
    assign  in.data         = DPC_IN.data   ;

// Combination
    assign  ctrl.wr.ven         = in.v.vsync | in.v.vob | in.v.vpix;
    assign  ctrl.wr.sel_p       = (~ctrl.wr.ven)? ctrl.wr.sel : (ctrl.wr.sel == 'd6)? 'd0 : ctrl.wr.sel + 'd1;
    assign  ctrl.rd.v           = ctrl.v_d[4];
    assign  ctrl.rd.ven         = ctrl.rd.v.vsync | ctrl.rd.v.vob | ctrl.rd.v.vpix;
    assign  ctrl.rd.edge_t_p    = (ctrl.v_d[3].vob & ~ctrl.v_d[5].vob) | (ctrl.v_d[3].vpix & ~ctrl.v_d[5].vpix);
    assign  ctrl.rd.edge_b_p    = (ctrl.v_d[3].vob & ~ctrl.v_d[1].vob) | (ctrl.v_d[3].vpix & ~ctrl.v_d[1].vpix);
    assign  ctrl.rd.sel_p[1]    = ctrl.wr.sel_d[2];
    assign  ctrl.rd.sel_p[0]    = (ctrl.rd.edge_t_p | ctrl.v_d[3].vsync)? '1 : ctrl.wr.sel_d[4];
    assign  ctrl.rd.sel_p[2]    = (ctrl.rd.edge_b_p | ctrl.v_d[3].vsync)? '1 : ctrl.wr.sel_d[0];
    assign  ctrl.rd.trig        = ctrl.rd.ven & ctrl.hsync_d;
    assign  ctrl.rd.en_p        = (ctrl.rd.trig)? 1'b1 : (ctrl.rd.done)? 1'b0 : ctrl.rd.en;
    assign  ctrl.rd.count_p     = (ctrl.rd.trig)? 'd0 : (ctrl.rd.ren)? ctrl.rd.count + 'd1 : ctrl.rd.count;
    assign  ctrl.rd.num         = (ctrl.v_d[4].vsync)? 'd130 : (in.width >> 2) - 'd1;
    assign  ctrl.rd.ren_p       = (ctrl.rd.trig_d)? 1'b1 : (ctrl.rd.tail)? 1'b0 : ctrl.rd.ren;
    assign  ctrl.rd.head_p      = (ctrl.rd.trig)? 1'b1 : (ctrl.rd.ren)? 1'b0 : ctrl.rd.head;
    assign  ctrl.rd.tail_p      = (ctrl.rd.count_p == ctrl.rd.num);
    assign  ctrl.rd.done_p      = ctrl.rd.tail & ~ctrl.rd.done;
    assign  out.buff.wr.sel     = ctrl.wr.sel;
    assign  out.buff.wr.trig    = ctrl.wr.ven & in.hsync;
    assign  out.buff.wr.en      = ctrl.wr.ven & in.den;
    assign  out.buff.wr.done    = ctrl.wr.ven & in.hdone;
    assign  out.buff.wr.data    = in.data;
    assign  out.buff.rd.sel     = ctrl.rd.sel;
    assign  out.buff.rd.trig    = ctrl.rd.trig;
    assign  out.buff.rd.en      = ctrl.rd.ren;
    assign  out.buff.rd.done    = ctrl.rd.done;
    assign  out.buff.rd.head    = ctrl.rd.head;
    assign  out.buff.rd.tail    = ctrl.rd.tail;
    assign  out.ctrl.vsync      = ctrl.v_d[4].vsync ;
    assign  out.ctrl.vob        = ctrl.v_d[4].vob   ;
    assign  out.ctrl.vpix       = ctrl.v_d[4].vpix  ;
    assign  out.ctrl.vdone      = ctrl.v_d[4].vdone ;
    assign  out.ctrl.hsync      = ctrl.hsync_d      ;
    assign  out.ctrl.edge_t     = ctrl.rd.edge_t     ;
    assign  out.ctrl.edge_b     = ctrl.rd.edge_b     ;

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.rd.en          <= 1'b0 ;
            ctrl.rd.trig_d      <= 1'b0 ;
            ctrl.rd.count       <= 'd0  ;
            ctrl.rd.ren         <= 1'b0 ;
            ctrl.rd.head        <= 1'b0 ;
            ctrl.rd.tail        <= 1'b0 ;
            ctrl.rd.done        <= 1'b0 ;
        end else if ( ctrl.rd.trig | ctrl.rd.en ) begin
            ctrl.rd.en          <= ctrl.rd.en_p     ;
            ctrl.rd.trig_d      <= ctrl.rd.trig     ;
            ctrl.rd.count       <= ctrl.rd.count_p  ;
            ctrl.rd.ren         <= ctrl.rd.ren_p    ;
            ctrl.rd.head        <= ctrl.rd.head_p   ;
            ctrl.rd.tail        <= ctrl.rd.tail_p   ;
            ctrl.rd.done        <= ctrl.rd.done_p   ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.hsync_d        <= 1'b0 ;
        end else begin
            ctrl.hsync_d        <= in.hsync ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.sel_top        <= 'd0  ;
        end else if ( in.v.vsync & in.hsync ) begin
            ctrl.sel_top        <= ctrl.wr.sel_p    ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.v_d            <= '0   ;
            ctrl.wr.sel         <= '0   ;
            ctrl.wr.sel_d       <= '0   ;
            ctrl.rd.sel         <= '0   ;
            ctrl.rd.edge_b      <= 1'b0 ;
            ctrl.rd.edge_t      <= 1'b0 ;
        end else if ( in.hsync ) begin
            ctrl.v_d            <= {ctrl.v_d, in.v};
            ctrl.wr.sel         <= ctrl.wr.sel_p    ;
            ctrl.wr.sel_d       <= {ctrl.wr.sel_d, ctrl.wr.sel} ;
            ctrl.rd.sel         <= ctrl.rd.sel_p    ;
            ctrl.rd.edge_b      <= ctrl.rd.edge_b_p ;
            ctrl.rd.edge_t      <= ctrl.rd.edge_t_p ;
        end
    end

// Output
    assign  BUF_CTRL    = out.buff  ;
    assign  CTRL        = out.ctrl  ;

endmodule :ISP_DPC_CTRL
