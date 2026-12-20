module EX_stage(
    input  logic            clk,
    input  logic            nRST,
    input  logic[127:0]     rs_data        [2:0],       // rs3, rs2, rs1 in that order
    input  logic[2:0]       rs_data_valid,              // rs1, rs2, rs3 in that order
    input  logic[24:0]      instruction,
    input  logic[4:0]       reg_addr       [3:0],       // rs3, rs2, rs1, rd in that order
    input  logic[127:0]     WB_write_data,
    input  logic[4:0]       WB_write_reg,
    input  logic            WB_wr_en,
    output logic[127:0]     write_data,
    output logic[4:0]       write_reg,
    output logic            wr_en,
    output logic[2:0]       EX_forward                  // rs1, rs2, rs3 in that order (reversed to match reg_addr)
);

    // Create intermediate signals that go between the EX stage and the EX/WB pipeline register
    logic[127:0]    write_val;
    logic[4:0]      write_reg_val;
    logic           wr_en_val;
    
    // Instantiate fowarding mux that takes input from write back stage instead of register file
    // if forwarding is needed to avoid hazard. This is done for all three inputs (rs1, rs2, and rs3).
    // data_in is an unpacked vector of vector, there are 2 128 bit vectors that go into it
    // where data_in[0] corresponds to value from reg_file while data_in[1] corresponds to WB
    logic[127:0] rs_input [2:0];        // rs3, rs2, rs1 in that order
    genvar i;
    generate
        for (i = 0; i < 3; i++) begin : forwarding_muxes
            // Check whether forwarding is needed based on current rs reg and previous rd
            // Also check if previous instruction wrote to rd or not
            logic forward; 
            always_comb begin
                if (reg_addr[i] == WB_write_reg && WB_wr_en == 1'b1 && rs_data_valid[i]) begin
                    forward = 1'b1;
                 end else begin
                    forward = 1'b0;
                 end
            end
            assign EX_forward[i] = forward;
            mux #(
                .NUM_INPUTS (2),
                .DATA_WIDTH (128)
            ) forward_mux (
                .data_in ('{WB_write_data, rs_data[i]}),
                .sel (forward),
                .data_out (rs_input[i])
            );
        end
    endgenerate
    
    // Instantiate ALU for instruction operations
    ALU ALU_inst (
        .instruction (instruction),
        .rs3 (rs_input[0]),
        .rs2 (rs_input[1]),
        .rs1 (rs_input[2]),
        .rd (write_val),
        .reg_dst (write_reg_val),
        .wr_en (wr_en_val)
    );
    
    // Instantiate pipeline register for 
    //ALU out
    register #(
        .DATA_WIDTH (128)
    ) pipeline_alu_out (
        .data_in (write_val),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (write_data)
    );
    
    // reg dst
    register #(
        .DATA_WIDTH (5)
    ) pipeline_reg_dst (
        .data_in (write_reg_val),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (write_reg)
    );
    
    // wr_en
    register #(
        .DATA_WIDTH (1)
    ) pipeline_wr_en (
        .data_in (wr_en_val),
        .clk (clk),
        .nRST (nRST),
        .wr_en (1'b1),
        .data_out (wr_en)
    );
endmodule
