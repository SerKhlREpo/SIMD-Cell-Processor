module processor_tb ();

    // Declare signals needed to interface with processor
    integer         machineCode, results, registerFile, cycle = 0, errors = 0;
    logic[24:0]     Instruction_In;
    logic           clk;
    logic           Wr_En;
    logic           nRST;
    logic           PC_Rst;
    logic[127:0]    Reg_File                [31:0];
    logic           Done;
    logic[5:0]      PC;
    logic[24:0]     IF_Tap_Instr;
    logic[24:0]     IF_ID_Tap_Instr;
    logic[24:0]     ID_EX_Tap_Instr;
    logic[127:0]    ID_EX_Tap_RS_Data       [2:0];
    logic[2:0]      ID_EX_Tap_RS_Data_Valid;
    logic[4:0]      ID_EX_Tap_Reg_Address   [3:0];
    logic[2:0]      ID_Forwarding;
    logic[127:0]    EX_WB_Tap_Write_Data;
    logic[4:0]      EX_WB_Tap_Write_Reg;
    logic           EX_WB_Tap_Wr_En;
    logic[2:0]      EX_Forwarding;
    
    // Create task to help print out information about per cycle processor to output file
    task automatic log_cycle(input int cycle);
        $fwrite (results, "==================== Cycle %0d ====================\n", cycle);
        $fwrite (results, "IF     | Next PC: %2d\n", PC);
        $fwrite (results, "       | Instr: %b\n", IF_Tap_Instr);
        $fwrite (results, "IF/ID  | Instr: %b\n", IF_ID_Tap_Instr);
        $fwrite (results, "ID     | Forwarding (rs1, rs2, rs3): %b\n", ID_Forwarding);
        $fwrite (results, "ID/EX  | Instr: %b\n", ID_EX_Tap_Instr);
        $fwrite (results, "       | Addrs    -> rd: R%0d | rs1: R%0d | rs2: R%0d | rs3: R%0d\n",
                ID_EX_Tap_Reg_Address[3], ID_EX_Tap_Reg_Address[2], ID_EX_Tap_Reg_Address[1], ID_EX_Tap_Reg_Address[0]);
        $fwrite (results, "       | Reg Read -> rs1: %s | rs2: %s | rs3: %s \n", 
                ID_EX_Tap_RS_Data_Valid[2] ? "Yes": "No", ID_EX_Tap_RS_Data_Valid[1] ? "Yes": "No",
                ID_EX_Tap_RS_Data_Valid[0] ? "Yes": "No");
        $fwrite (results, "       | Data     -> rs1: %h | rs2: %h | rs3: %h\n",
                ID_EX_Tap_RS_Data[2], ID_EX_Tap_RS_Data[1], ID_EX_Tap_RS_Data[0]);
        $fwrite (results, "EX     | Forwarding (rs1, rs2, rs3): %b\n", EX_Forwarding);
        $fwrite (results, "EX/WB  | WrEn: %b | Dest: R%0d | Data: %h\n\n",
                EX_WB_Tap_Wr_En, EX_WB_Tap_Write_Reg, EX_WB_Tap_Write_Data);
    endtask
    
    

    
    // instantiate the processor
    processor processor_inst (
        .clk                        (clk),
        .Instruction_Input          (Instruction_In),
        .Instr_Buf_Wr_En            (Wr_En),
        .nRST                       (nRST),
        .PC_Rst                     (PC_Rst),
        .Register_File              (Reg_File),
        .Done                       (Done),
        .PC_Out                     (PC),
        .IF_Tap_Instr               (IF_Tap_Instr),
        .IF_ID_Tap_Instr            (IF_ID_Tap_Instr),
        .ID_EX_Tap_Instr            (ID_EX_Tap_Instr),
        .ID_EX_Tap_RS_Data          (ID_EX_Tap_RS_Data),
        .ID_EX_Tap_RS_Data_Valid    (ID_EX_Tap_RS_Data_Valid),
        .ID_EX_Tap_Reg_Address      (ID_EX_Tap_Reg_Address),
        .ID_Forwarding              (ID_Forwarding),
        .EX_WB_Tap_Write_Data       (EX_WB_Tap_Write_Data),
        .EX_WB_Tap_Write_Reg        (EX_WB_Tap_Write_Reg),
        .EX_WB_Tap_Wr_En            (EX_WB_Tap_Wr_En),
        .EX_Forwarding              (EX_Forwarding)
    );
        
    initial begin
        // Initalize all signals and put processor into reset
        clk             = 1'b1;
        nRST            = 1'b0;
        Wr_En           = 1'b0;
        PC_Rst          = 1'b0;
        Instruction_In  = 25'h000000;
        
        #5              // Wait 5ns
        
        // loop through the input file to load instructions into the buffer
        machineCode = $fopen ("MachineCode.txt", "r");
        if (machineCode == 0) begin
            $display ("Error: Could not open MachineCode.txt");
            $finish;
         end;
        results = $fopen ("Results.txt", "w");
        if (results == 0) begin
            $display ("Error: Could not open Results.txt");
            $finish;
         end;
         registerFile = $fopen ("RegisterFile.txt", "r");
         if (registerFile == 0) begin
            $display ("Error: Could not open RegisterFile.txt");
            $finish;
         end;
         
        // Write to instruction buffer in processor
        Wr_En           = 1'b1;
        nRST            = 1'b1;
        PC_Rst          = 1'b1;
        
        #5;
    
        while ($fscanf (machineCode, "%b", Instruction_In) == 1) begin
            // Delay by 5ns to create negative edge of clock
            clk = 1'b0;
            #5 
            
            // Delay by another 5ns to create the positive edge
            clk = 1'b1;
            #5;
        end
        
        // start processor and record taps
        // Also reset PC back to 0
        Instruction_In  = 25'h0000000;
        Wr_En           = 1'b0;
        PC_Rst          = 1'b0;
        #5
        PC_Rst          = 1'b1;
        
        // Start reading taps and progressing the clock
        while (Done != 1'b1) begin
            clk = 1'b0;
            #6
            clk = 1'b1;
            #6;
            log_cycle (cycle++);
        end
        
        // Loop three more times to capture the end of program
        for (int i = 0; i < 3; i++) begin
            clk = 1'b0;
            #5
            clk = 1'b1;
            #5
            log_cycle (cycle++);
        end
        
        // Final register dump and verification
        $fwrite(results, "================ Final Register File ================\n");
        for (int r = 0; r < 32; r++) begin
            logic[127:0] expectedValue;
            $fwrite(results, "R%2d: %h\n", r, Reg_File[r]);
            $fscanf (registerFile, "%*s %h", expectedValue);
            if (Reg_File[r] != expectedValue) begin
                $display ("Reg: %2d has the incorrect value\nExpected: %h\nActual:   %h\n", r, expectedValue, Reg_File[r]);
                errors++;
            end
        end
        $display ("There were %0d errors in the register file\n", errors);

        
        $fclose (machineCode);
        $fclose (results);
        $fclose(registerFile);
        $finish;
    end
    

endmodule
