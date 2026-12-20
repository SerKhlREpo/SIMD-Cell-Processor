module IF_stage(
    input  logic[24:0]      instruction_input,
    input  logic            clk,
    input  logic            nRST,
    input  logic            instr_buf_wr_en,
    input  logic            PC_rst,
    output logic[5:0]       PC_out,
    output logic            done,
    output logic[24:0]      IF_ID_Reg_Out,
    output logic[24:0]      IF_instr_out
);

    // Define signals/modules for IF stage
    logic[5:0] PC;
    logic[24:0] instruction;
    logic PC_en;
    instruction_buffer program_data (
        .instr_in (instruction_input),
        .clk (clk),
        .wr_en (instr_buf_wr_en),
        .PC (PC),
        .nRST (nRST),
        .instr_out (instruction)
    );
    PC PC_inst (
        .clk (clk),
        .en (PC_en),
        .nRST (PC_rst),
        .out (PC)
    );
    assign IF_instr_out = instruction;
    
    // Define IF/ID pipeline register signals and modules
    logic[24:0] IF_ID_Reg_In;
    // Create logic that stops PC and IF/ID reg after the 64th instruction is read
    always_ff @(posedge clk or negedge PC_rst) begin
        if (!PC_rst) begin
        done <= 1'b0;
        end else if (PC == 63) begin
            done <= 1'b1;
        end
    end
    // Take care of signals for stopping condition
    // Stop PC incrementing and feed nops into pipeline
    assign PC_en = ~done;
    assign IF_ID_Reg_In = (PC_en && !instr_buf_wr_en) ? instruction : 25'b1100000000000000000000000;
    assign PC_out = PC;
    register #(
        .DATA_WIDTH (25),
        .RESET_VAL (25'b1100000000000000000000000)
    ) pipeline_instruction (
        .data_in (IF_ID_Reg_In),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (IF_ID_Reg_Out)
    );
endmodule
