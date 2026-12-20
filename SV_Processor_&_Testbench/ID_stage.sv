module ID_stage(
    input  logic            nRST,
    input  logic            clk,
    input  logic[24:0]      instr_input,
    input  logic            reg_wr_en,
    input  logic[4:0]       write_reg,
    input  logic[127:0]     write_data,
    output logic[24:0]      instr_output,
    output logic[127:0]     rs_data         [2:0],      // rs3, rs2, rs1 in that order
    output logic[2:0]       rs_data_valid,              // rs1, rs2, rs3 in that order (reversed to match rs_data when indexing)
    output logic[127:0]     reg_file        [31:0],
    output logic[4:0]       reg_addr        [3:0],      // rs3, rs2, rs1, rd in that order
    output logic[2:0]       ID_forward                  // rs1, rs2, rs3 in that order (reversed to match rs_data when indexing)
);

    // Create intermediate signals that go between ID and ID/EX pipeline register
    logic[127:0]    rs_val [2:0];
    logic[4:0]      reg_addr_temp [3:0];        // rs3, rs2, rs1, rd (in that order)
    logic[2:0]      id_match;                   // rs1, rs2, rs3 in that order
    logic[2:0]      rs_data_valid_temp;         // rs1, rs2, rs3 in that order (reverse to match rs_data when indexing)

    // Decode instruction to determine what instruction type it is and determine what
    // rs1, rs2, and rs3 are
    
    always_comb begin
        reg_addr_temp[0] = 5'b00000;
        reg_addr_temp[1] = 5'b00000;
        reg_addr_temp[2] = 5'b00000;
        reg_addr_temp[3] = 5'b00000;
        rs_data_valid_temp = 3'b000;
        if (instr_input[24] == 1'b0) begin                  // 4.1 type | By convention, LI is a in-place instruction
            reg_addr_temp[2] = instr_input[4:0];            // rs1
            reg_addr_temp[3] = instr_input[4:0];            // rd
            rs_data_valid_temp = 3'b100;
        end else if (instr_input[24:23] == 2'b10) begin     // 4.2 type
            reg_addr_temp[2] = instr_input[9:5];            // rs1
            reg_addr_temp[1] = instr_input[14:10];          // rs2
            reg_addr_temp[0] = instr_input[19:15];          // rs3
            reg_addr_temp[3] = instr_input[4:0];            // rd
            rs_data_valid_temp = 3'b111;
        end else if (instr_input[24:23] == 2'b11) begin     // 4.3 type
            reg_addr_temp[2] = instr_input[9:5];            // rs1
            reg_addr_temp[1] = instr_input[14:10];          // rs2
            reg_addr_temp[3] = instr_input[4:0];            // rd
            rs_data_valid_temp = 3'b110;
            if (instr_input[18:15] == 4'b0011 || instr_input[18:15] == 4'b0110 || instr_input[18:15] == 4'b1010 || instr_input[18:15] == 4'b1100) begin
                rs_data_valid_temp = 3'b100;
            end
            if (instr_input[18:15] == 4'b0000) begin
                rs_data_valid_temp = 3'b000;
            end
        end
    end

    // Instantiate the register file and connect signals, the decoding is done through the slices
    // done within the module instantiation
    register_file reg_file_inst (
        .clk            (clk),
        .nRST           (nRST),
        .wr_en          (reg_wr_en),
        .write_data     (write_data),
        .write_reg      (write_reg),
        .rs1_reg        (reg_addr_temp[0]),
        .rs2_reg        (reg_addr_temp[1]),
        .rs3_reg        (reg_addr_temp[2]),
        .rs_data_valid  (rs_data_valid_temp),
        .rs1_data       (rs_val[0]),
        .rs2_data       (rs_val[1]),
        .rs3_data       (rs_val[2]),
        .reg_file       (reg_file)
    );
    
    // Check whether there is a value being bypassed
    assign id_match[2] = (reg_addr_temp[2] == write_reg) && reg_wr_en && rs_data_valid_temp[2]; // rs1
    assign id_match[1] = (reg_addr_temp[1] == write_reg) && reg_wr_en && rs_data_valid_temp[1]; // rs2
    assign id_match[0] = (reg_addr_temp[0] == write_reg) && reg_wr_en && rs_data_valid_temp[0]; // rs3
    assign ID_forward  = id_match;
    
    // Instantiate ID/EX pipeline registers, each signal will be done individually
    // rs reg values
    genvar i;
    generate
        for (i = 0; i < 3; i++) begin : rs_reg_value
            register #(
                .DATA_WIDTH (128)
            ) pipeline_rs_reg (
                .data_in (rs_val[i]),
                .clk (clk),
                .nRST (nRST),
                .wr_en (1'b1),
                .data_out (rs_data[i])
            );
        end
    endgenerate
    
    // rs and rd reg addresses
    genvar j;
    generate
        for (j = 0; j < 4; j++) begin : reg_addr_loop
            register #(
                .DATA_WIDTH (5)
            ) pipeline_reg_addr (
                .data_in (reg_addr_temp[j]),
                .clk (clk),
                .nRST (nRST),
                .wr_en (1'b1),
                .data_out (reg_addr[j])
            );
        end
    endgenerate
    
    // Instruction
    register #(
        .DATA_WIDTH (25),
        .RESET_VAL (25'b1100000000000000000000000)
    ) pipeline_instr_reg (
        .data_in (instr_input),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (instr_output)
    );
    
    // rs_data_valid
    register #(
        .DATA_WIDTH (3)
    ) pipeline_rs_data_valid_reg (
        .data_in (rs_data_valid_temp),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (rs_data_valid)
    );
    
endmodule
