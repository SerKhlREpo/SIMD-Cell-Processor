module processor (
    // Declare all inputs/outputs for the entire processor
    input  logic            clk,
    input  logic[24:0]      Instruction_Input,
    input  logic            Instr_Buf_Wr_En,
    input  logic            nRST,
    input  logic            PC_Rst,
    output logic[127:0]     Register_File           [31:0],
    output logic            Done,
    output logic[5:0]       PC_Out,
    // Taps for IF/ID register
    output logic[24:0]      IF_Tap_Instr,
    output logic[24:0]      IF_ID_Tap_Instr,
    // Taps for ID/EX register
    output logic[24:0]      ID_EX_Tap_Instr,
    output logic[127:0]     ID_EX_Tap_RS_Data       [2:0],
    output logic[2:0]       ID_EX_Tap_RS_Data_Valid,
    output logic[4:0]       ID_EX_Tap_Reg_Address   [3:0],
    output logic[2:0]       ID_Forwarding,
    // Taps for EX/WB register
    output logic[127:0]     EX_WB_Tap_Write_Data,
    output logic[4:0]       EX_WB_Tap_Write_Reg,
    output logic            EX_WB_Tap_Wr_En,
    output logic[2:0]       EX_Forwarding
);

    // Declare all signals that are needed for communication between stages
    // IF stage signals
    logic[24:0]             IF_ID_Instr;
    
    // ID stage signals
    logic[24:0]             ID_EX_Instr;
    logic[127:0]            ID_EX_RS_Data       [2:0];      // rs3, rs2, rs1 in that order
    logic[2:0]              ID_EX_RS_Data_Valid;            // rs1, rs2, rs3 in that order (to match rs_data when indexing)
    logic[4:0]              ID_EX_Reg_Address   [3:0];      // rs3, rs2, rs1, rd in that order
    
    // EX stage signals
    logic[127:0]            EX_WB_Write_Data;
    logic[4:0]              EX_WB_Write_Reg;
    logic                   EX_WB_Wr_En;
    
    // WB stage signals
    logic[127:0]            WB_Write_Data;
    logic[4:0]              WB_Write_Reg;
    logic                   WB_Wr_En;
    
    // Instantiate IF stage and its following pipeline register
    IF_stage IF_stage_inst (
        .instruction_input      (Instruction_Input),
        .clk                    (clk),
        .nRST                   (nRST),
        .instr_buf_wr_en        (Instr_Buf_Wr_En),
        .PC_rst                 (PC_Rst),
        .PC_out                 (PC_Out),
        .done                   (Done),
        .IF_ID_Reg_Out          (IF_ID_Instr),
        .IF_instr_out           (IF_Tap_Instr)
    );
    assign IF_ID_Tap_Instr = IF_ID_Instr;
    
    // Instantiate ID stage and its following pipeling register
    ID_stage ID_stage_inst (
        .nRST                   (nRST),
        .clk                    (clk),
        .instr_input            (IF_ID_Instr),
        .reg_wr_en              (WB_Wr_En),
        .write_reg              (WB_Write_Reg),
        .write_data             (WB_Write_Data),
        .instr_output           (ID_EX_Instr),
        .rs_data                (ID_EX_RS_Data),
        .rs_data_valid          (ID_EX_RS_Data_Valid),
        .reg_file               (Register_File),
        .reg_addr               (ID_EX_Reg_Address),
        .ID_forward             (ID_Forwarding)
    );
    assign ID_EX_Tap_Instr          = ID_EX_Instr;
    assign ID_EX_Tap_RS_Data        = ID_EX_RS_Data;
    assign ID_EX_Tap_Reg_Address    = ID_EX_Reg_Address;
    assign ID_EX_Tap_RS_Data_Valid  = ID_EX_RS_Data_Valid;
    
    // Instantiate EX stage and its following pipeline register
    EX_stage EX_stage_inst (
        .clk                    (clk),
        .nRST                   (nRST),
        .rs_data                (ID_EX_RS_Data),
        .rs_data_valid          (ID_EX_RS_Data_Valid),
        .instruction            (ID_EX_Instr),
        .reg_addr               (ID_EX_Reg_Address),
        .WB_write_data          (WB_Write_Data),
        .WB_write_reg           (WB_Write_Reg),
        .WB_wr_en               (WB_Wr_En),
        .write_data             (EX_WB_Write_Data),
        .write_reg              (EX_WB_Write_Reg),
        .wr_en                  (EX_WB_Wr_En),
        .EX_forward             (EX_Forwarding)
    );
    assign EX_WB_Tap_Write_Data     = EX_WB_Write_Data;
    assign EX_WB_Tap_Write_Reg      = EX_WB_Write_Reg;
    assign EX_WB_Tap_Wr_En          = EX_WB_Wr_En;
    
    // Instantiate WB stage (there is no pipeline register for this)
    // This separate assigning could be simplified by improves clarity
    assign WB_Write_Data            = EX_WB_Write_Data;
    assign WB_Write_Reg             = EX_WB_Write_Reg;
    assign WB_Wr_En                 = EX_WB_Wr_En;
    
endmodule
