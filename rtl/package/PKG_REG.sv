`ifndef _PKG_REG__SV_
`define _PKG_REG__SV_

package PKG_REG;
    typedef logic[7:0]      t_reg_data ;
    typedef logic[15:0]     t_reg_addr ;

    typedef struct packed {
        logic               reset_x     ;
        logic               wen         ;
        t_reg_addr          waddr       ;
        t_reg_data          wdata       ;
        t_reg_addr          raddr       ;
    } st_reg_ctrl;

    typedef struct packed {
        logic[1:0]          en          ;
        logic[15:0]         v_start     ;
        logic[15:0]         v_height    ;
        logic[15:0]         h_start     ;
        logic[15:0]         h_width     ;
    } st_isp_reg_crop;

    typedef struct packed {
        logic[1:0]          en          ;
        logic[15:0]         threshold   ;
        logic[15:0]         threshold_vob;
    } st_isp_reg_dpc;

    typedef struct packed {
        logic               en          ;
        logic[15:0]         offset_r    ;
        logic[15:0]         offset_gr   ;
        logic[15:0]         offset_gb   ;
        logic[15:0]         offset_b    ;
    } st_isp_reg_blc;

    typedef struct packed {
        st_isp_reg_crop     crop        ;
        st_isp_reg_dpc      dpc         ;
        st_isp_reg_blc      blc         ;

    } st_isp_reg;

endpackage :PKG_REG

`endif // _PKG_REG__SV_
