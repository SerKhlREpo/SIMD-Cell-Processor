module instruction_buffer (
    input logic[24:0] instr_in,
    input logic clk,
    input logic wr_en,
    input logic[5:0] PC,
    input logic nRST,
    output logic[24:0] instr_out
);
    // Define collection of all register outputs
    logic[24:0] reg_out [63:0];
    
    // Generate all of the register and connections
    genvar idx;
    generate
        for (idx = 0; idx < 64; idx++) begin : buffer_line
            register #(
                .DATA_WIDTH (25)
            ) instruction (
                .data_in(instr_in),
                .clk (clk),
                .nRST (nRST),
                .wr_en ((idx == PC) ? wr_en : 1'b0),
                .data_out (reg_out[idx])
            );
        end
    endgenerate

    // Instantiate mux to pass the specific register to data_out
    mux #(
        .NUM_INPUTS (64),
        .DATA_WIDTH (25)
    ) output_mux (
        .data_in (reg_out),
        .sel (PC),
        .data_out (instr_out)
    );
endmodule
