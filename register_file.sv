module register_file (
    input  logic            clk,
    input  logic            nRST,
    input  logic            wr_en,
    input  logic[127:0]     write_data,
    input  logic[4:0]       write_reg,
    input  logic[4:0]       rs1_reg,
    input  logic[4:0]       rs2_reg,
    input  logic[4:0]       rs3_reg,
    input  logic[2:0]       rs_data_valid,
    output logic[127:0]     rs1_data,
    output logic[127:0]     rs2_data,
    output logic[127:0]     rs3_data,
    output logic[127:0]     reg_file [31:0]
);

    // Instantiate 32 registers to act as the register file
    logic[127:0] reg_outputs [31:0];
    genvar idx;
    generate
        for (idx = 0; idx < 32; idx++) begin : registers
            register #(
                .DATA_WIDTH (128)
            ) reg_inst (
                .data_in (write_data),
                .clk (clk),
                .nRST (nRST),
                .wr_en ((idx == write_reg) ? wr_en : 1'b0),
                .data_out (reg_outputs[idx])
            );
        end
    endgenerate
    
    // Implement bypass logic and avoid sending register values when not necessary
    always_comb begin
        rs1_data = 128'b0;
        rs2_data = 128'b0;
        rs3_data = 128'b0;
        if (rs_data_valid[0]) begin         // rs1
            rs1_data = (write_reg == rs1_reg && wr_en) ? write_data : reg_outputs[rs1_reg];
        end
        if (rs_data_valid[1]) begin         // rs2
            rs2_data = (write_reg == rs2_reg && wr_en) ? write_data : reg_outputs[rs2_reg];
        end
        if (rs_data_valid[2]) begin         // rs3
            rs3_data = (write_reg == rs3_reg && wr_en) ? write_data : reg_outputs[rs3_reg];
        end
    end

    // For testbench tapping
    assign reg_file = reg_outputs;
endmodule