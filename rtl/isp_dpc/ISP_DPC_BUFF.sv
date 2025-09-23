// ISP_DPC_BUFF
`default_nettype none

module ISP_DPC_BUFF
    import PKG_REG::*;
    import PKG_ISP::*;
(    // input
    input  wire logic           RST_X       ,
    input  wire logic           CLK         ,
    input  wire st_dpc_buf_ctrl CTRL        ,
    // output
    output      st_dpc_buf_rdq  RDQ         
);
    `include "ISP_PARAMS.sv"
    localparam  P_BITS  = $size(t_dpc_din)*4;
    localparam  P_WORDS = P_MAX_H/4;
    localparam  P_W_AD  = $clog2(P_WORDS+1);

// Wires
    typedef logic[P_W_AD-1:0]   t_a;
    typedef logic[P_BITS-1:0]   t_d;
    st_dpc_buf_ctrl     in      ;
    typedef struct packed {
<<<<<<< HEAD
=======
        logic           ren     ;
        logic           ren_d   ;
        logic           wen     ;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
        logic           nce     ;
        logic           nwe     ;
        t_a             ad      ;
        t_d             di      ;
    } st_ram;
    struct packed {
        struct packed {
            logic       en_p    ;
            logic       en      ;
            t_a         ad_p    ;
            t_a         ad      ;
            logic       wen     ;
        } wr;
        struct packed {
            logic       en_p    ;
            logic       en      ;
            logic[2:0]  ren_d   ;
            logic[2:0]  head_d  ;
            logic[2:0]  tail_d  ;
            logic[2:0]  done_d  ;
            t_a         ad_p    ;
            t_a         ad      ;
            logic[2:0]  ren     ;
        } rd;
<<<<<<< HEAD
        struct packed {
            logic[6:0]  ren_p   ;
            logic[6:0]  ren     ;
            logic[6:0]  ren_d   ;
            logic[6:0]  wen_p   ;
            logic[6:0]  wen     ;
        } ram;
=======
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    } ctrl;
    st_ram[6:0]         ram_p   ;
    st_ram[6:0]         ram     ;
    t_d   [6:0]         dq_p    ;
    t_d   [6:0]         dq      ;
    st_dpc_buf_rdq      out_p   ;
    st_dpc_buf_rdq      out     ;

// Module
    generate
        for ( genvar i=0; i<7; i++ ) begin :loop_ram
            ISP_RAM  #( .P_BITS($size(t_dpc_din)*4), .P_WORDS(P_MAX_H/4) )  U_RAM (
                // input
                .CLK    ( CLK           ),
                .NCE    ( ram[i].nce    ),
                .NWE    ( ram[i].nwe    ),
                .AD     ( ram[i].ad     ),
                .DIN    ( ram[i].di     ),
                // output
                .DOUT   ( dq_p[i]       )
            );
        end
    endgenerate

// Input
    assign  in      = CTRL      ;

// Combination
    assign  ctrl.wr.en_p    = (in.wr.trig)? 1'b1 : (in.wr.done)? 1'b0 :  ctrl.wr.en;
<<<<<<< HEAD
    assign  ctrl.wr.wen     = (|ctrl.ram.wen);
=======
    assign  ctrl.wr.wen     = ram[0].wen | ram[1].wen | ram[2].wen | ram[3].wen | ram[4].wen | ram[5].wen | ram[6].wen;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    assign  ctrl.wr.ad_p    = (in.wr.trig)? 'd0 : (ctrl.wr.wen)? ctrl.wr.ad + 'd1 :  ctrl.wr.ad;
    assign  ctrl.rd.en_p    = (in.rd.trig)? 1'b1 : (out.done)? 1'b0 :  ctrl.rd.en;
    assign  ctrl.rd.ad_p    = (in.rd.trig)? 'd0 : (ctrl.rd.ren_d)? ctrl.rd.ad + 'd1 :  ctrl.rd.ad;
    always_comb begin
        for ( int i=0; i<7; i++ ) begin :loop_ram_ctrl
<<<<<<< HEAD
            ctrl.ram.wen_p[i]   = (in.wr.sel == i[2:0]) & in.wr.en;
            ctrl.ram.ren_p[i]   = ((in.rd.sel[0] == i[2:0]) | (in.rd.sel[1] == i[2:0]) | (in.rd.sel[2] == i[2:0])) & in.rd.en;
            ram_p[i].nce    = ~(ctrl.ram.wen_p[i] | ctrl.ram.ren_p[i]);
            ram_p[i].nwe    = ~ctrl.ram.wen_p[i];
            ram_p[i].ad     = (ctrl.ram.wen_p[i])? ctrl.wr.ad_p : ctrl.rd.ad_p;
=======
            ram_p[i].wen    = (in.wr.sel == i[2:0]) & in.wr.en;
            ram_p[i].ren    = ((in.rd.sel[0] == i[2:0]) | (in.rd.sel[1] == i[2:0]) | (in.rd.sel[2] == i[2:0])) & in.rd.en;
            ram_p[i].nce    = ~(ram_p[i].wen | ram_p[i].ren);
            ram_p[i].nwe    = ~ram_p[i].wen;
            ram_p[i].ad     = (ram_p[i].wen)? ctrl.wr.ad_p : ctrl.rd.ad_p;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
            ram_p[i].di     = in.wr.data;
        end
    end
    always_comb begin
        for ( int i=0; i<3; i++ ) begin :loop_rdq_sel
            if      ( ~in.rd.en           ) ctrl.rd.ren[i] = 1'b0;
            else if ( in.rd.sel[i] == 'd0 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd1 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd2 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd3 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd4 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd5 ) ctrl.rd.ren[i] = 1'b1;
            else if ( in.rd.sel[i] == 'd6 ) ctrl.rd.ren[i] = 1'b1;
            else                            ctrl.rd.ren[i] = 1'b0;
            if      ( in.rd.sel[i] == 'd0 ) out_p.data [i] = dq[0];
            else if ( in.rd.sel[i] == 'd1 ) out_p.data [i] = dq[1];
            else if ( in.rd.sel[i] == 'd2 ) out_p.data [i] = dq[2];
            else if ( in.rd.sel[i] == 'd3 ) out_p.data [i] = dq[3];
            else if ( in.rd.sel[i] == 'd4 ) out_p.data [i] = dq[4];
            else if ( in.rd.sel[i] == 'd5 ) out_p.data [i] = dq[5];
            else if ( in.rd.sel[i] == 'd6 ) out_p.data [i] = dq[6];
            else                            out_p.data [i] = '0;
        end
    end
    assign  out_p.trig      = in.rd.trig;
    assign  out_p.en        = ctrl.rd.ren_d[2];
    assign  out_p.head      = ctrl.rd.head_d[2];
    assign  out_p.tail      = ctrl.rd.tail_d[2];
    assign  out_p.done      = ctrl.rd.done_d[2];

// Flip-Flop
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.wr.en      <= 1'b0 ;
            ctrl.wr.ad      <= 'd0  ;
        end else if ( in.wr.trig | ctrl.wr.en ) begin
            ctrl.wr.en      <= ctrl.wr.en_p ;
            ctrl.wr.ad      <= ctrl.wr.ad_p ;
        end
    end
    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            ctrl.rd.en      <= 1'b0 ;
            ctrl.rd.ren_d   <= '0   ;
            ctrl.rd.ad      <= 'd0  ;
            ctrl.rd.head_d  <= '0   ;
            ctrl.rd.tail_d  <= '0   ;
            ctrl.rd.done_d  <= '0   ;
            out.trig        <= 1'b0 ;
            out.en          <= 1'b0 ;
            out.head        <= 1'b0 ;
            out.tail        <= 1'b0 ;
            out.done        <= 1'b0 ;
        end else if ( in.rd.trig | ctrl.rd.en ) begin
            ctrl.rd.en      <= ctrl.rd.en_p     ;
            ctrl.rd.ren_d   <= {ctrl.rd.ren_d, ctrl.rd.ren[1]};
            ctrl.rd.ad      <= ctrl.rd.ad_p     ;
            ctrl.rd.head_d  <= {ctrl.rd.head_d, in.rd.head};
            ctrl.rd.tail_d  <= {ctrl.rd.tail_d, in.rd.tail};
            ctrl.rd.done_d  <= {ctrl.rd.done_d, in.rd.done};
            out.trig        <= out_p.trig       ;
            out.en          <= out_p.en         ;
            out.head        <= out_p.head       ;
            out.tail        <= out_p.tail       ;
            out.done        <= out_p.done       ;
        end
    end
    generate
        for ( genvar i=0; i<7; i++ ) begin :loop_ram_ff
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
<<<<<<< HEAD
                    ctrl.ram.ren[i]     <= 1'b0 ;
                    ctrl.ram.ren_d[i]   <= 1'b0 ;
                    ctrl.ram.wen[i]     <= 1'b0 ;
                    ram[i].nce          <= 1'b1 ;
                    ram[i].nwe          <= 1'b1 ;
                    ram[i].ad           <= 'd0  ;
                end else if ( ctrl.wr.en | ctrl.rd.en ) begin
                    ctrl.ram.ren  [i]   <= ctrl.ram.ren_p[i];
                    ctrl.ram.ren_d[i]   <= ctrl.ram.ren  [i];
                    ctrl.ram.wen  [i]   <= ctrl.ram.wen_p[i];
                    ram[i].nce          <= ram_p[i].nce   ;
                    ram[i].nwe          <= ram_p[i].nwe   ;
                    ram[i].ad           <= ram_p[i].ad    ;
=======
                    ram[i].ren      <= 1'b0 ;
                    ram[i].ren_d    <= 1'b0 ;
                    ram[i].wen      <= 1'b0 ;
                    ram[i].nce      <= 1'b1 ;
                    ram[i].nwe      <= 1'b1 ;
                    ram[i].ad       <= 'd0  ;
                end else if ( ctrl.wr.en | ctrl.rd.en ) begin
                    ram[i].ren      <= ram_p[i].ren   ;
                    ram[i].ren_d    <= ram  [i].ren   ;
                    ram[i].wen      <= ram_p[i].wen   ;
                    ram[i].nce      <= ram_p[i].nce   ;
                    ram[i].nwe      <= ram_p[i].nwe   ;
                    ram[i].ad       <= ram_p[i].ad    ;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
                end
            end
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
                    ram[i].di       <= 'd0  ;
                end else if ( ~ram_p[i].nwe ) begin
                    ram[i].di       <= ram_p[i].di  ;
                end
            end
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
                    dq[i]           <= 'd0  ;
<<<<<<< HEAD
                end else if ( ctrl.ram.ren_d[i] ) begin
=======
                end else if ( ram[i].ren_d ) begin
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
                    dq[i]           <= dq_p[i]  ;
                end
            end
        end
        for ( genvar i=0; i<3; i++ ) begin :loop_rdata_ff
            always_ff @( negedge RST_X or posedge CLK ) begin
                if ( ~RST_X ) begin
                    out.data[i]     <= '0   ;
                end else if ( out_p.en ) begin
                    out.data[i]     <= out_p.data[i]    ;
                end
            end
        end
    endgenerate

// Output
    assign  RDQ         = out   ;

endmodule :ISP_DPC_BUFF
