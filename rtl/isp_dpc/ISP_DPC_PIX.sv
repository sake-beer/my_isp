// ISP_DPC_PIX
`default_nettype none

module ISP_DPC_PIX
    import PKG_ISP::*;
(    // input
    input  wire logic           RST_X       ,
    input  wire logic           CLK         ,
    input  wire logic           EN          ,
    input  wire logic[11:0]     THRESH      ,
    input  wire logic           T_SIDE      ,
    input  wire logic           B_SIDE      ,
    input  wire logic           L_SIDE      ,
    input  wire logic           R_SIDE      ,
    input  wire logic[2:0][2:0][11:0]   PIXELS  , // [0][0]LT [0][1]T [0][2]RT [1][0]L [1][1]Target [1][2]R [2][0]]LB [2][1]B [2][2]RB
    // output
    output      logic           DEAD        ,
    output      logic[11:0]     CORRECTED   
);

// Wires
    struct packed {
        logic               en          ;
        logic     [11:0]    thresh      ;
        logic               side_t      ;
        logic               side_b      ;
        logic               side_l      ;
        logic               side_r      ;
    } in;
    struct packed {
        logic[7:0]          over        ; // [0]LT [1]T [2]RT [3]L [4]R [5]LB [6]B [7]RB
        logic               over_all    ;
        logic[7:0]          under       ; // [0]LT [1]T [2]RT [3]L [4]R [5]LB [6]B [7]RB
        logic               under_all   ;
        logic               corner      ;
        logic               dead        ;
        logic[1:0]          ave_sel     ;
    } calc;
    struct packed {
        logic     [11:0]    targ        ;
        logic     [12:0]    targ_p      ; // + threshold
        logic[7:0][11:0]    nb          ; // [0]LT [1]T [2]RT [3]L [4]R [5]LB [6]B [7]RB
        logic[7:0][12:0]    nb_p        ; // + threshold
        logic[3:0][12:0]    dif         ; // [0]L-R [1]B-T [2]LB-RT [3]LT-RB
        logic[3:0][12:0]    add         ; // [0]L-R [1]B-T [2]LB-RT [3]LT-RB
        logic[3:0][11:0]    ave         ; // [0]L-R [1]B-T [2]LB-RT [3]LT-RB
        logic     [11:0]    sel         ;
    } data;

// Input
    assign  in.en           = EN        ;
    assign  in.thresh       = THRESH    ;
    assign  in.side_t       = T_SIDE    ;
    assign  in.side_b       = B_SIDE    ;
    assign  in.side_l       = L_SIDE    ;
    assign  in.side_r       = R_SIDE    ;
    assign  data.targ       = PIXELS[1][1]  ;
    assign  data.nb         = {PIXELS[0][0], PIXELS[0][1], PIXELS[0][2], PIXELS[1][0], PIXELS[1][2], PIXELS[2][0], PIXELS[2][1], PIXELS[2][2]};

// Combination
    always_comb begin
        data.targ_p     = {1'b0, data.targ} + {1'b0, in.thresh};
        for ( int i=0; i<=7; i++ ) data.nb_p[i] = {1'b0, data.nb[i]} + {1'b0, in.thresh};
    end
    assign  calc.corner     = (in.side_l | in.side_r) | (in.side_b | in.side_r);
    assign  calc.over[0]    = in.side_l | in.side_t | (data.targ > data.nb_p[0]);  // [0] LT
<<<<<<< HEAD
    assign  calc.over[1]    =             in.side_t | (data.targ > data.nb_p[1]);  // [1] T 
    assign  calc.over[2]    = in.side_r | in.side_t | (data.targ > data.nb_p[2]);  // [2] RT
    assign  calc.over[3]    = in.side_l |             (data.targ > data.nb_p[3]);  // [3] L 
    assign  calc.over[4]    = in.side_r |             (data.targ > data.nb_p[4]);  // [4] R 
    assign  calc.over[5]    = in.side_l | in.side_b | (data.targ > data.nb_p[5]);  // [5] LB
    assign  calc.over[6]    =             in.side_b | (data.targ > data.nb_p[6]);  // [6] B 
    assign  calc.over[7]    = in.side_r | in.side_b | (data.targ > data.nb_p[7]);  // [7] RB
    assign  calc.over_all   = (&calc.over);
    assign  calc.under[0]   = in.side_l | in.side_t | (data.targ_p < data.nb[0]);  // [0] LT
    assign  calc.under[1]   =             in.side_t | (data.targ_p < data.nb[1]);  // [1] T 
    assign  calc.under[2]   = in.side_r | in.side_t | (data.targ_p < data.nb[2]);  // [2] RT
    assign  calc.under[3]   = in.side_l |             (data.targ_p < data.nb[3]);  // [3] L 
    assign  calc.under[4]   = in.side_r |             (data.targ_p < data.nb[4]);  // [4] R 
    assign  calc.under[5]   = in.side_l | in.side_b | (data.targ_p < data.nb[5]);  // [5] LB
    assign  calc.under[6]   =             in.side_b | (data.targ_p < data.nb[6]);  // [6] B 
    assign  calc.under[7]   = in.side_r | in.side_b | (data.targ_p < data.nb[7]);  // [7] RB
=======
    assign  calc.over[1]    =             in.side_t | (data.targ > data.nb_p[0]);  // [1] T 
    assign  calc.over[2]    = in.side_r | in.side_t | (data.targ > data.nb_p[0]);  // [2] RT
    assign  calc.over[3]    = in.side_l |             (data.targ > data.nb_p[0]);  // [3] L 
    assign  calc.over[4]    = in.side_r |             (data.targ > data.nb_p[0]);  // [4] R 
    assign  calc.over[5]    = in.side_l | in.side_b | (data.targ > data.nb_p[0]);  // [5] LB
    assign  calc.over[6]    =             in.side_b | (data.targ > data.nb_p[0]);  // [6] B 
    assign  calc.over[7]    = in.side_r | in.side_b | (data.targ > data.nb_p[0]);  // [7] RB
    assign  calc.over_all   = (&calc.over);
    assign  calc.under[0]   = in.side_l | in.side_t | (data.targ_p < data.nb[0]);  // [0] LT
    assign  calc.under[1]   =             in.side_t | (data.targ_p < data.nb[0]);  // [1] T 
    assign  calc.under[2]   = in.side_r | in.side_t | (data.targ_p < data.nb[0]);  // [2] RT
    assign  calc.under[3]   = in.side_l |             (data.targ_p < data.nb[0]);  // [3] L 
    assign  calc.under[4]   = in.side_r |             (data.targ_p < data.nb[0]);  // [4] R 
    assign  calc.under[5]   = in.side_l | in.side_b | (data.targ_p < data.nb[0]);  // [5] LB
    assign  calc.under[6]   =             in.side_b | (data.targ_p < data.nb[0]);  // [6] B 
    assign  calc.under[7]   = in.side_r | in.side_b | (data.targ_p < data.nb[0]);  // [7] RB
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    assign  calc.under_all  = (&calc.under);
    assign  calc.dead       = in.en & ~calc.corner & (calc.over_all | calc.under_all);
    assign  data.dif[0]     = (data.nb[3] > data.nb[4])? data.nb[3]-data.nb[4] : data.nb[4]-data.nb[3]; // [0] L-R
    assign  data.dif[1]     = (data.nb[1] > data.nb[6])? data.nb[1]-data.nb[6] : data.nb[6]-data.nb[1]; // [1] B-T
    assign  data.dif[2]     = (data.nb[5] > data.nb[2])? data.nb[5]-data.nb[2] : data.nb[2]-data.nb[5]; // [2] LB-RT
    assign  data.dif[3]     = (data.nb[0] > data.nb[7])? data.nb[0]-data.nb[7] : data.nb[7]-data.nb[0]; // [3] LT-RB
    assign  data.add[0]     = data.nb[3] + data.nb[4]; // [0] L-R
    assign  data.add[1]     = data.nb[1] + data.nb[6]; // [1] B-T
    assign  data.add[2]     = data.nb[5] + data.nb[2]; // [2] LB-RT
    assign  data.add[3]     = data.nb[0] + data.nb[7]; // [3] LT-RB
    assign  data.ave[0]     = data.add[0] >> 1;
    assign  data.ave[1]     = data.add[1] >> 1;
    assign  data.ave[2]     = data.add[2] >> 1;
    assign  data.ave[3]     = data.add[3] >> 1;
    always_comb begin
        if      ( in.side_b | in.side_t )    calc.ave_sel = 'd0;
        else if ( in.side_l | in.side_r )    calc.ave_sel = 'd1;
        else if ( data.dif[0]<data.dif[1] )
            if ( data.dif[2]<data.dif[3] ) calc.ave_sel = (data.dif[0]<data.dif[2])? 'd0 : 'd2;
            else                           calc.ave_sel = (data.dif[0]<data.dif[3])? 'd0 : 'd3;
        else
            if ( data.dif[2]<data.dif[3] ) calc.ave_sel = (data.dif[1]<data.dif[2])? 'd1 : 'd2;
            else                           calc.ave_sel = (data.dif[1]<data.dif[3])? 'd1 : 'd3;
    end
    assign  data.sel        = (calc.dead)? data.ave[calc.ave_sel] : data.targ;

// Output
    assign  DEAD            = calc.dead     ;
    assign  CORRECTED       = data.sel      ;

endmodule :ISP_DPC_PIX
