module PC (
    input logic clk,
    input logic en,
    input logic nRST,
    output logic[5:0] out
);
    
    logic[5:0] count;
    
    assign count = out + 1;
    
    register #(
        .DATA_WIDTH (6)
    ) register (
        .data_in(count),
        .clk (clk),
        .nRST (nRST),
        .wr_en (en),
        .data_out (out)
    );
    
    
endmodule
