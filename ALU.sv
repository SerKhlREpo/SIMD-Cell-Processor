module ALU (
    input logic[24:0] instruction,
    input logic[127:0] rs3,
    input logic[127:0] rs2,
    input logic[127:0] rs1,
    output logic[127:0] rd,
    output logic[4:0] reg_dst,
    output logic wr_en 
);

    // Define the parameters for the ALU
    localparam REG_WIDTH = 128;
    localparam BYTE_WIDTH = 8;
    localparam MAX_POS_HALFINT = 16'h7FFF;
    localparam MAX_NEG_HALFINT = 16'h8000;
    localparam INT_WIDTH = 32;
    localparam HALF_INT_WIDTH = 16;
    localparam MAX_POS_INT = 32'h7FFFFFFF;
    localparam MAX_NEG_INT = 32'h80000000;
    localparam LONG_WIDTH = 64;
    localparam HALF_LONG_WIDTH = 32;
    localparam MAX_POS_LONG = 64'h7FFFFFFFFFFFFFFF;
    localparam MAX_NEG_LONG = 64'h8000000000000000;

    always_comb begin
        // Declare temp variable to be used
        logic[INT_WIDTH-1:0] temp1, temp2;
        logic[LONG_WIDTH-1:0] temp1_long, temp2_long;
        logic[HALF_INT_WIDTH-1:0] temp1_half;
        logic[4:0] shamt;
        
        // Assign default values to avoid inferring latches on the outputs
        rd = 128'b0; 
        wr_en = 1'b0;
        // The register destination address will always be the last 5 bits
        // NOP is accounted for with unasserting the wr_en signal
        reg_dst = instruction[4:0];
        // Start with Load Immediate:
        if (instruction[24] == 1'b0) begin
            wr_en = 1'b1;
            rd = rs1;
            rd[instruction[23:21] * HALF_INT_WIDTH +: HALF_INT_WIDTH] = instruction[20:5];
        end 
        // multiply add/subtract R4 instructs
        else if (instruction[24:23] == 2'b10) begin
            unique case (instruction[22:20])
                // Multiple and int/add/low
                3'b000: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        temp1 = $signed (rs3[(i * INT_WIDTH) +: HALF_INT_WIDTH]) * $signed (rs2[(i * INT_WIDTH) +: HALF_INT_WIDTH]);
                        temp2 = $signed (temp1) + $signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]);
                        // Check for overflow
                        if (temp1[INT_WIDTH-1] == 1'b0 && rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b0 && temp2[INT_WIDTH-1] == 1'b1) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_POS_INT;
                        end // Check for underflow
                        else if (temp1[INT_WIDTH-1] == 1'b1 && rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b1 && temp2[INT_WIDTH-1] == 1'b0) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_NEG_INT;
                        end 
                        else begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = temp2;
                        end
                    end
                end
                // Multiple and int/add/high
                3'b001: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        temp1 = $signed (rs3[(i * INT_WIDTH + HALF_INT_WIDTH) +: HALF_INT_WIDTH]) * $signed (rs2[(i * INT_WIDTH + HALF_INT_WIDTH) +: HALF_INT_WIDTH]);
                        temp2 = $signed (temp1) + $signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]);
                        // Check for overflow
                        if (temp1[INT_WIDTH-1] == 1'b0 && rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b0 && temp2[INT_WIDTH-1] == 1'b1) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_POS_INT;
                        end // Check for underflow
                        else if (temp1[INT_WIDTH-1] == 1'b1 && rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b1 && temp2[INT_WIDTH-1] == 1'b0) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_NEG_INT;
                        end 
                        else begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = temp2;
                        end
                    end
                end
                // Multiple and int/sub/low
                3'b010: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        temp1 = $signed (rs3[(i * INT_WIDTH) +: HALF_INT_WIDTH]) * $signed (rs2[(i * INT_WIDTH) +: HALF_INT_WIDTH]);
                        temp2 = $signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]) -  $signed (temp1);
                        // Check for overflow
                        if (rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b0 && temp1[INT_WIDTH-1] == 1'b1 && temp2[INT_WIDTH-1] == 1'b1) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_POS_INT;
                        end // Check for underflow
                        else if (rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b1 && temp1[INT_WIDTH-1] == 1'b0 && temp2[INT_WIDTH-1] == 1'b0) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_NEG_INT;
                        end 
                        else begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = temp2;
                        end
                    end
                end
                // Multiple and int/sub/high
                3'b011: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        temp1 = $signed (rs3[(i * INT_WIDTH + HALF_INT_WIDTH) +: HALF_INT_WIDTH]) * $signed (rs2[(i * INT_WIDTH + HALF_INT_WIDTH) +: HALF_INT_WIDTH]);
                        temp2 = $signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]) -  $signed (temp1);
                        // Check for overflow
                        if (rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b0 && temp1[INT_WIDTH-1] == 1'b1 && temp2[INT_WIDTH-1] == 1'b1) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_POS_INT;
                        end // Check for underflow
                        else if (rs1[(i * INT_WIDTH) + INT_WIDTH-1] == 1'b1 && temp1[INT_WIDTH-1] == 1'b0 && temp2[INT_WIDTH-1] == 1'b0) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = MAX_NEG_INT;
                        end 
                        else begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] = temp2;
                        end
                    end
                end
                // Multiple and long/add/low
                3'b100: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 2; i++) begin
                        temp1_long = $signed (rs3[(i * LONG_WIDTH) +: HALF_LONG_WIDTH]) * $signed (rs2[(i * LONG_WIDTH) +: HALF_LONG_WIDTH]);
                        temp2_long = $signed (rs1[(i * LONG_WIDTH) +: LONG_WIDTH]) + $signed (temp1_long);
                        // Check for overflow
                        if (temp1_long[LONG_WIDTH-1] == 1'b0 && rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b0 && temp2_long[LONG_WIDTH-1] == 1'b1) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_POS_LONG;
                        end // Check for underflow
                        else if (temp1_long[LONG_WIDTH-1] == 1'b1 && rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b1 && temp2_long[LONG_WIDTH-1] == 1'b0) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_NEG_LONG;
                        end 
                        else begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = temp2_long;
                        end
                    end
                end
                // Multiple and long/add/high
                3'b101: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 2; i++) begin
                        temp1_long = $signed (rs3[(i * LONG_WIDTH + HALF_LONG_WIDTH) +: HALF_LONG_WIDTH]) * $signed (rs2[(i * LONG_WIDTH + HALF_LONG_WIDTH) +: HALF_LONG_WIDTH]);
                        temp2_long = $signed (rs1[(i * LONG_WIDTH) +: LONG_WIDTH]) + $signed (temp1_long);
                        // Check for overflow
                        if (temp1_long[LONG_WIDTH-1] == 1'b0 && rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b0 && temp2_long[LONG_WIDTH-1] == 1'b1) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_POS_LONG;
                        end // Check for underflow
                        else if (temp1_long[LONG_WIDTH-1] == 1'b1 && rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b1 && temp2_long[LONG_WIDTH-1] == 1'b0) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_NEG_LONG;
                        end 
                        else begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = temp2_long;
                        end
                    end
                end
                // Multiple and long/sub/low
                3'b110: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 2; i++) begin
                        temp1_long = $signed (rs3[(i * LONG_WIDTH) +: HALF_LONG_WIDTH]) * $signed (rs2[(i * LONG_WIDTH) +: HALF_LONG_WIDTH]);
                        temp2_long = $signed (rs1[(i * LONG_WIDTH) +: LONG_WIDTH]) -  $signed (temp1_long);
                        // Check for overflow
                        if (rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b0 && temp1_long[LONG_WIDTH-1] == 1'b1 && temp2_long[LONG_WIDTH-1] == 1'b1) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_POS_LONG;
                        end // Check for underflow
                        else if (rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b1 && temp1_long[LONG_WIDTH-1] == 1'b0 && temp2_long[LONG_WIDTH-1] == 1'b0) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_NEG_LONG;
                        end 
                        else begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = temp2_long;
                        end
                    end
                end
                // Multiple and long/sub/high
                3'b111: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 2; i++) begin
                        temp1_long = $signed (rs3[(i * LONG_WIDTH + HALF_LONG_WIDTH) +: HALF_LONG_WIDTH]) * $signed (rs2[(i * LONG_WIDTH + HALF_LONG_WIDTH) +: HALF_LONG_WIDTH]);
                        temp2_long = $signed (rs1[(i * LONG_WIDTH) +: LONG_WIDTH]) -  $signed (temp1_long);
                        // Check for overflow
                        if (rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b0 && temp1_long[LONG_WIDTH-1] == 1'b1 && temp2_long[LONG_WIDTH-1] == 1'b1) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_POS_LONG;
                        end // Check for underflow
                        else if (rs1[(i * LONG_WIDTH) + LONG_WIDTH-1] == 1'b1 && temp1_long[LONG_WIDTH-1] == 1'b0 && temp2_long[LONG_WIDTH-1] == 1'b0) begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = MAX_NEG_LONG;
                        end 
                        else begin
                            rd[(i * LONG_WIDTH) +: LONG_WIDTH] = temp2_long;
                        end
                    end
                end
                default: wr_en = 1'b0;
            endcase
        
        end // R3 instructions
        else if (instruction[24:23] == 2'b11) begin
            unique case (instruction[22:15]) inside
                // NOP
                8'b????0000: begin
                    wr_en = 1'b0;
                end
                // ABSDB
                8'b????0001: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 16; i++) begin
                        if (rs1[(i * BYTE_WIDTH) +: BYTE_WIDTH] > rs2[(i * BYTE_WIDTH) +: BYTE_WIDTH]) begin
                            rd[(i * BYTE_WIDTH) +: BYTE_WIDTH] = rs1[(i * BYTE_WIDTH) +: BYTE_WIDTH] - rs2[(i * BYTE_WIDTH) +: BYTE_WIDTH];
                        end
                        else begin
                            rd[(i * BYTE_WIDTH) +: BYTE_WIDTH] = rs2[(i * BYTE_WIDTH) +: BYTE_WIDTH] - rs1[(i * BYTE_WIDTH) +: BYTE_WIDTH];
                        end
                    end
                end
                // AU
                8'b????0010: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = rs1[(i * INT_WIDTH) +: INT_WIDTH] + rs2[(i * INT_WIDTH) +: INT_WIDTH];
                    end
                end
                // CNT1W
                8'b????0011: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        for (int j = 0; j < INT_WIDTH; j++) begin
                            rd[(i * INT_WIDTH) +: INT_WIDTH] += rs1[(i * INT_WIDTH) + j];
                        end
                    end
                end
                // AHS
                8'b????0100: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 8; i++) begin
                        temp1_half = $signed (rs1[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH]) + $signed (rs2[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH]);
                        // Check for overflow
                        if (rs1[((i + 1) * HALF_INT_WIDTH)-1] == 1'b0 && rs2[((i + 1) * HALF_INT_WIDTH)-1] == 1'b0 && temp1_half[HALF_INT_WIDTH-1] == 1'b1) begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = MAX_POS_HALFINT;
                        end
                        // Check for underflow
                        else if (rs1[((i + 1) * HALF_INT_WIDTH)-1] == 1'b1 && rs2[((i + 1) * HALF_INT_WIDTH)-1] == 1'b1 && temp1_half[HALF_INT_WIDTH-1] == 1'b0) begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = MAX_NEG_HALFINT;
                        end
                        else begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = temp1_half;
                        end
                    end
                end
                // AND
                8'b????0101: begin
                    wr_en = 1'b1;
                    rd = rs1 & rs2;
                end
                // BCW
                8'b????0110: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = rs1[INT_WIDTH-1:0];
                    end
                end
                // MAXWS
                8'b????0111: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = ($signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]) > $signed (rs2[(i * INT_WIDTH) +: INT_WIDTH])) ? rs1[(i * INT_WIDTH) +: INT_WIDTH] : rs2[(i * INT_WIDTH) +: INT_WIDTH];
                    end
                end
                //MINWS
                8'b????1000: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = ($signed (rs1[(i * INT_WIDTH) +: INT_WIDTH]) > $signed (rs2[(i * INT_WIDTH) +: INT_WIDTH])) ? rs2[(i * INT_WIDTH) +: INT_WIDTH] : rs1[(i * INT_WIDTH) +: INT_WIDTH];
                    end
                end
                //MLHU
                8'b????1001: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = rs1[(i * INT_WIDTH) +: HALF_INT_WIDTH] * rs2[(i * INT_WIDTH) +: HALF_INT_WIDTH];
                    end
                end
                // MLHCU
                8'b????1010: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = rs1[(i * INT_WIDTH) +: HALF_INT_WIDTH] * instruction[14:10];
                    end
                end
                // OR
                8'b????1011: begin
                    wr_en = 1'b1;
                    rd = rs1 | rs2;
                end
                // CNTLZ
                8'b????1100: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        logic[5:0] count;
                        count = 6'd0;
                        for (int j = 0; j < INT_WIDTH; j++) begin
                            if (rs1[(i * INT_WIDTH) + (INT_WIDTH-j-1)] == 1'b1) begin
                                break;
                            end
                            count++;
                        end
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = count;
                    end
                end
                // ROTW
                8'b????1101: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        temp1 = rs1[(i * INT_WIDTH) +: INT_WIDTH];
                        shamt = rs2[(i * INT_WIDTH) +: 5];
                        // Verilog automatically truncates to the lower 32 bits
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = {temp1, temp1} >> shamt;
                    end
                end
                // SFWU
                8'b????1110: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 4; i++) begin
                        rd[(i * INT_WIDTH) +: INT_WIDTH] = rs2[(i * INT_WIDTH) +: INT_WIDTH] - rs1[(i * INT_WIDTH) +: INT_WIDTH];
                    end
                end
                // SFHS
                8'b????1111: begin
                    wr_en = 1'b1;
                    for (int i = 0; i < 8; i++) begin
                        temp1_half = $signed (rs2[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH]) - $signed (rs1[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH]);
                        // Check for overflow
                        if (rs2[((i + 1) * HALF_INT_WIDTH)-1] == 1'b0 && rs1[((i + 1) * HALF_INT_WIDTH)-1] == 1'b1 && temp1_half[HALF_INT_WIDTH-1] == 1'b1) begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = MAX_POS_HALFINT;
                        end
                        // Check for underflow
                        else if (rs2[((i + 1) * HALF_INT_WIDTH)-1] == 1'b1 && rs1[((i + 1) * HALF_INT_WIDTH)-1] == 1'b0 && temp1_half[HALF_INT_WIDTH-1] == 1'b0) begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = MAX_NEG_HALFINT;
                        end
                        else begin
                            rd[(i * HALF_INT_WIDTH) +: HALF_INT_WIDTH] = temp1_half;
                        end
                    end
                end
            endcase
        end // Invalid instructions
        else begin
            wr_en = 1'b0;
        end
        
    
    end
endmodule