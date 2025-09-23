// ISP_DPC_CORE
`default_nettype none

module ISP_DPC_CORE
    import PKG_ISP::*;
    import PKG_REG::*;
(    // input
    input  wire logic               RST_X       ,
    input  wire logic               CLK         ,
    input  wire st_image_info       INFO        ,
    input  wire st_isp_reg_dpc      REGS        ,
    input  wire st_dpc_ctrl         CTRL        ,
    input  wire st_dpc_buf_rdq      RDQ         ,
    // output
    output      st_dpc_out          CORE_OUT    
);

// Wires
    typedef logic[11:0] t_d         ;
    struct packed {
<<<<<<< HEAD
        logic           init        ;
        logic           inc         ;
        logic[15:0]     vcount_p    ;
        logic[15:0]     vcount      ;
    } vcount;
    struct packed {
=======
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
        logic[1:0]      dpc_en      ;
        t_d[1:0]        thresh      ;
        st_dpc_ctrl     ctrl        ;
        logic           trig        ;
        logic           den         ;
        logic           done        ;
        logic           head        ;
        logic           tail        ;
    } in;
    struct packed {
        logic           dpc_en      ;
        t_d             thresh      ;
        logic           en_p        ;
        logic           en          ;
        logic[1:0]      hsync_d     ;
        logic[1:0]      den_d       ;
        logic[1:0]      head_d      ;
        logic[2:0]      tail_d      ;
        logic[3:0]      edge_l      ;
        logic[3:0]      edge_r      ;
        logic[3:0]      dead        ;
    } calc;
    struct packed {
        t_d[2:0][3:0]   del0        ;
        t_d[2:0][3:0]   del1        ;
        t_d[2:0][3:0]   del2        ;
        t_d[3:0][2:0][2:0]  pixels  ; // 3x3 data;  [0][0]LT [0][1]T [0][2]RT [1][0]L [1][1]Target [1][2]R [2][0]]LB [2][1]B [2][2]RB
        t_d[3:0]        corrected   ;
    } data;
    st_dpc_out          out_p       ;
    st_dpc_out          out         ;

// Module
    generate
        for ( genvar i=0; i<4; i++ ) begin :loop_pix_unit
            ISP_DPC_PIX  U_PIX (
                // input
                .RST_X      ( RST_X             ),
                .CLK        ( CLK               ),
                .EN         ( calc.dpc_en       ),
                .THRESH     ( calc.thresh       ),
                .T_SIDE     ( in.ctrl.edge_t    ),
                .B_SIDE     ( in.ctrl.edge_b    ),
                .L_SIDE     ( calc.edge_l[i]    ),
                .R_SIDE     ( calc.edge_r[i]    ),
                .PIXELS     ( data.pixels[i]    ),
                // output
                .DEAD       ( calc.dead[i]      ),
                .CORRECTED  ( data.corrected[i] )
            );
        end
    endgenerate

// Input
    assign  in.dpc_en[0]    = REGS.en[0]            ;
    assign  in.dpc_en[1]    = REGS.en[1]            ;
    assign  in.thresh[0]    = REGS.threshold        ;
    assign  in.thresh[1]    = REGS.threshold_vob    ;
    assign  in.ctrl         = CTRL                  ;
    assign  in.trig         = RDQ.trig              ;
    assign  in.den          = RDQ.en                ;
    assign  in.done         = RDQ.done              ;
    assign  in.head         = RDQ.head              ;
    assign  in.tail         = RDQ.tail              ;
    assign  data.del0       = RDQ.data              ;

// Combination
<<<<<<< HEAD
    assign  vcount.init     = in.ctrl.vsync & in.ctrl.hsync;
    assign  vcount.inc      = (in.ctrl.vob | in.ctrl.vpix)  & in.ctrl.hsync;
    assign  vcount.vcount_p = (vcount.init)? '1 : (vcount.inc)? vcount.vcount + 'd1 : vcount.vcount;
=======
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    assign  calc.dpc_en     = (in.ctrl.vob)? in.dpc_en[1] : (in.ctrl.vpix)? in.dpc_en[0] : 1'b0;
    assign  calc.thresh     = (in.ctrl.vob)? in.thresh[1] : in.thresh[0];
    assign  calc.en_p       = (in.trig)? 1'b1 : (out.hdone)? 1'b0 : calc.en;
    assign  calc.edge_l[0]  = calc.head_d[0];
    assign  calc.edge_l[1]  = calc.head_d[0];
    assign  calc.edge_l[2]  = 1'b0;
    assign  calc.edge_l[3]  = 1'b0;
    assign  calc.edge_r[0]  = 1'b0;
    assign  calc.edge_r[1]  = 1'b0;
    assign  calc.edge_r[2]  = calc.tail_d[0];
    assign  calc.edge_r[3]  = calc.tail_d[0];
    assign  data.pixels[0]  = { data.del2[0][2], data.del1[0][0], data.del1[0][2],      // LT T RT
                                data.del2[1][2], data.del1[1][0], data.del1[1][2],      // L  X R
                                data.del2[2][2], data.del1[2][0], data.del1[2][2] };    // LB B RB
    assign  data.pixels[1]  = { data.del2[0][3], data.del1[0][1], data.del1[0][3],      // LT T RT
                                data.del2[1][3], data.del1[1][1], data.del1[1][3],      // L  X R
                                data.del2[2][3], data.del1[2][1], data.del1[2][3] };    // LB B RB
    assign  data.pixels[2]  = { data.del1[0][0], data.del1[0][2], data.del0[0][0],      // LT T RT
                                data.del1[1][0], data.del1[1][2], data.del0[1][0],      // L  X R
                                data.del1[2][0], data.del1[2][2], data.del0[2][0] };    // LB B RB
    assign  data.pixels[3]  = { data.del1[0][1], data.del1[0][3], data.del0[0][1],      // LT T RT
                                data.del1[1][1], data.del1[1][3], data.del0[1][1],      // L  X R
                                data.del1[2][1], data.del1[2][3], data.del0[2][1] };    // LB B RB
    assign  out_p.vsync     = in.ctrl.vsync ;
    assign  out_p.vob       = in.ctrl.vob   ;
    assign  out_p.vpix      = in.ctrl.vpix  ;
    assign  out_p.vdone     = in.ctrl.vdone ;
    assign  out_p.hsync     = calc.hsync_d[0];
    assign  out_p.hdone     = calc.tail_d[1] & ~out.hdone;
    assign  out_p.den       = calc.den_d[0]   ;
    assign  out_p.data      = data.corrected;

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
<<<<<<< HEAD
            vcount.vcount   <= 'd0;
        end else if ( vcount.init | vcount.inc ) begin
            vcount.vcount   <= vcount.vcount_p;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
=======
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
            calc.hsync_d    <= '0;
            out.hsync       <= 1'b0 ;
        end else begin
            calc.hsync_d    <= {calc.hsync_d, in.ctrl.hsync};
            out.hsync       <= out_p.hsync;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            calc.en         <= 1'b0 ;
            calc.den_d      <= '0   ;
            calc.head_d     <= '0   ;
            calc.tail_d     <= '0   ;
            out.hdone       <= 1'b0 ;
            out.den         <= 1'b0 ;
        end else if ( in.trig | calc.en ) begin
            calc.en         <= calc.en_p    ;
            calc.den_d      <= {calc.den_d , in.den };
            calc.head_d     <= {calc.head_d, in.head};
            calc.tail_d     <= {calc.tail_d, in.tail};
            out.hdone       <= out_p.hdone  ;
            out.den         <= out_p.den    ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            data.del1       <= '0;
        end else if ( in.den ) begin
            data.del1       <= data.del0;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            data.del2       <= '0;
        end else if ( calc.den_d[0] ) begin
            data.del2       <= data.del1;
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
        end else if ( calc.den_d[1] ) begin
            out.data    <= out_p.data   ;
        end
    end

// Output
    assign  CORE_OUT    = out   ;

endmodule :ISP_DPC_CORE
