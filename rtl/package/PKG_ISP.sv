`ifndef _PKG_ISP__SV_
`define _PKG_ISP__SV_

package PKG_ISP;
    typedef logic[11:0]     t_isp_din   ;
    typedef logic[2:0][7:0] t_isp_dout  ;

    typedef logic[9:0][7:0] t_info_data ;
    typedef struct packed {
        logic[7:0]      id      ;
        logic           bits_s  ;
        logic[3:0]      bits    ;
        logic[1:0]      color   ;
        logic[1:0]      flip    ;
        logic[15:0]     height  ;
        logic[15:0]     width   ;
        logic[7:0]      vob     ;
        logic[7:0]      para    ;
    } st_image_info;
    function automatic st_image_info F_INFODATA2INFO( t_info_data  data );
        F_INFODATA2INFO.id      = data[0];
        F_INFODATA2INFO.bits_s  = data[1][4];
        F_INFODATA2INFO.bits    = data[1][3:0];
        F_INFODATA2INFO.color   = data[2][1:0];
        F_INFODATA2INFO.flip    = data[3][1:0];
        F_INFODATA2INFO.height  = {data[4], data[5]};
        F_INFODATA2INFO.width   = {data[6], data[7]};
        F_INFODATA2INFO.vob     = data[8];
        F_INFODATA2INFO.para    = data[9];
    endfunction
    function automatic t_info_data   F_INFO2INFODATA( st_image_info info );
        F_INFO2INFODATA[0]      = info.id;
        F_INFO2INFODATA[1]      = {3'b0, info.bits_s, info.bits};
        F_INFO2INFODATA[2]      = {6'b0, info.color};
        F_INFO2INFODATA[3]      = {6'b0, info.flip};
        F_INFO2INFODATA[4]      = info.height[15:8];
        F_INFO2INFODATA[5]      = info.height[7:0];
        F_INFO2INFODATA[6]      = info.width[15:8];
        F_INFO2INFODATA[7]      = info.width[7:0];
        F_INFO2INFODATA[8]      = info.vob;
        F_INFO2INFODATA[9]      = info.para;
    endfunction

    typedef struct packed {
        logic               vsync   ;
        logic               vob     ;
        logic               vpix    ;
        logic               vdone   ;
        logic               hsync   ;
        logic               den     ;
        logic               hdone   ;
        t_isp_din[3:0]      data    ;  // u12
    } st_isp_in;

    typedef struct packed {
        logic               vsync   ;
        logic               ven     ;
        logic               vdone   ;
        logic               hsync   ;
        logic               hdone   ;
        logic               den     ;
        t_isp_dout[3:0]     data    ;  // u12
    } st_isp_out;

    //// CROP
    typedef t_isp_din   t_crop_din;
    typedef t_isp_din   t_crop_out;
    typedef struct packed {
        logic               vsync   ;
        logic               vob     ;
        logic               vpix    ;
        logic               vdone   ;
        logic               hsync   ;
        logic               hdone   ;
        logic               den     ;
        t_isp_din[3:0]      data    ;  // u12
    } st_crop_out;

    //// DPC
    typedef t_isp_din   t_dpc_din;
    typedef t_isp_din   t_dpc_out;
    typedef st_crop_out st_dpc_in;
    typedef struct packed {
        struct packed {
            logic[2:0]      sel     ;
            logic           trig    ;
            logic           en      ;
            logic           done    ;
            t_dpc_din[3:0]  data    ;
        } wr;
        struct packed {
            logic[2:0][2:0] sel     ;
            logic           trig    ;
            logic           en      ;
            logic           head    ;
            logic           tail    ;
            logic           done    ;
        } rd;
    } st_dpc_buf_ctrl;
    typedef struct packed {
        logic               vsync   ;
        logic               vob     ;
        logic               vpix    ;
        logic               vdone   ;
        logic               hsync   ;
        logic               edge_t  ;
        logic               edge_b  ;
    } st_dpc_ctrl;
    typedef struct packed {
        logic               trig    ;
        logic               en      ;
        logic               done    ;
        logic               head    ;
        logic               tail    ;
        t_dpc_din[2:0][3:0] data    ;
    } st_dpc_buf_rdq;
    typedef struct packed {
        logic               vsync   ;
        logic               vob     ;
        logic               vpix    ;
        logic               vdone   ;
        logic               hsync   ;
        logic               hdone   ;
        logic               den     ;
        t_dpc_out[3:0]      data    ;  // u12
    } st_dpc_out;

    //// BLC
    typedef t_isp_din   t_blc_din;
    typedef logic[12:0] t_blc_out;
    typedef st_dpc_out  st_blc_in;
    typedef struct packed {
        logic               vsync   ;
        logic               ven     ;
        logic               vdone   ;
        logic               hsync   ;
        logic               hdone   ;
        logic               den     ;
        logic[3:0][13:0]    data    ;  // s13
    } st_blc_out;

endpackage :PKG_ISP

`endif // _PKG_ISP__SV_
