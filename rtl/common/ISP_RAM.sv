// ISP_RAM
`default_nettype none

module ISP_RAM
#( parameter P_BITS=64, P_WORDS=64 )
(    // input
    input  wire logic                           CLK     ,
    input  wire logic                           NCE     ,
    input  wire logic                           NWE     ,
    input  wire logic[$clog2(P_WORDS+1)-1:0]    AD      ,
    input  wire logic[P_BITS-1:0]               DIN     ,
    // output
    output      logic[P_BITS-1:0]               DOUT    
);
<<<<<<< HEAD
    logic[P_WORDS-1:0][P_BITS-1:0]    ram_data;
=======
    logic[P_WORDS-1:0][P_BITS-1]    ram_data;
>>>>>>> 498ffb963d490c0514baae2df76e765d591d737b
    logic   wen;
    logic   ren;
    assign  wen = ~NCE & ~NWE;
    assign  ren = ~NCE & NWE;

    always_ff @( posedge CLK ) begin
        if ( wen ) ram_data[AD] <= DIN;
        if ( ren ) DOUT         <= ram_data[AD];
    end

endmodule :ISP_RAM
