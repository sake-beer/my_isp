// ISP_SYNC
`default_nettype none

module ISP_SYNC
#( parameter type ST_DATA = logic )
(    // input
    input  wire logic   RST_X   ,
    input  wire logic   CLK     ,
    input  wire ST_DATA IN      , // Async input
    // output
    output      ST_DATA OUT       // Sync output
);
    ST_DATA     lat1;
    ST_DATA     lat2;

    always_ff @( negedge RST_X or posedge CLK ) begin
        if ( ~RST_X ) begin
            lat1    <= '0   ;
            lat2    <= '0   ;
        end else begin
            lat1    <= IN   ;
            lat2    <= lat1 ;
        end
    end

    assign  OUT = lat2;

endmodule :ISP_SYNC
