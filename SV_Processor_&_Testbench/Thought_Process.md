# Thought Process #
The multimedia processor is implemented using a 4 stage pipeline. This means that all instructions take 4 cycles to complete but allows us to have a CPI of 1. While many pipelined processors cannot have an ideal CPI of 1 due to hazards that can only be solved through stalling, the instruction set lacks the branch and memory instructions and allows us to solve all hazards through forwarding. The processor begins with the instruction fetch stage.

## IF Stage ##
The processor begins by fetching the new instruction that it must execute. All instruction are stored in the instruction buffer. The instruction address of the new instruction is dictated by the program counter. Every clock cycle, a new instruction is fetched from the buffer and the program counter is incremented. Stopping logic is also included to stop PC at the end of the instruction buffer (PC == 63) and push nop through the pipeline. The fetched instruction is fed through to the instruction decode stage.

## ID Stage ##
This stage takes in the instruction and decodes it. Depending on the instruction type (4.1, 4.2, or 4.3), it will take specific slices from the instruction as register addresses and read from the register file. It also determines which source registers are used inputs by the ALU in the execute stage. This stage also has part of the forwarding logic which compares all of the source register that it is reading to the write register that it is about to write to and forwards the value if necessary. The instruction, the source register addresses and their values, and which source register values are read are passed to the execute stage.

## EX Stage ##
This stage takes in the instruction and the source register values and passes them to the ALU to compute the value that will be written back to the register file. Before that, more forwarding logic is included that compares all of the source registers to the value in the write back stage and forwards the value from write back if necessary. The output value, the destination register address, and the write enable signal is passed to the write back stage.

## WB Stage ##
This stage is very simple as it takes the values from the execute stage and passes them back to the execute stage and the decode stage. There is no logic here as the forwarding logic is implemented in the decode and execute stages.

## Forwarding ##
In a pipelined processor, register values computed by an instruction are not yet committed to the register file when subsequent instructions enter the decode stage. To resolve these read-after-write data hazards without stalling, the result in the EX/WB pipeline register is forwarded back to replace stale register-file reads. In this 4-stage pipeline, forwarding is required in both the **decode** and **execute** stages.

### Decode Stage ###
Although forwarding is most commonly associated with the execute stage, a 2-cycle hazard distance requires bypass logic in the decode stage. Suppose Instruction 1 writes to **R5**, Instruction 2 is a NOP, and Instruction 3 reads **R5**. During the cycle that Instruction 3 is in ID, Instruction 1 is in WB. Without decode-stage forwarding, Instruction 3 would read the stale value of **R5** from the register file, and by the time Instruction 3 reaches EX on the next cycle, Instruction 1 will have already left EX/WB and can no longer be forwarded.

One standard approach to this write-then-read hazard is writing to the register file on the falling clock edge so that updated values settle before being read in the second half of the cycle. To keep the register file purely rising-edge synchronous, this design instead implements internal write-through bypass logic: when **EX_WB_Wr_En** is asserted, the register file compares the incoming write address (**EX_WB_Write_Reg**) against each active read address (rs1, rs2, rs3). On a match, the write-back data (**EX_WB_Write_Data**) bypasses the register array directly into ID/EX.

### Execute Stage ###
Execute-stage forwarding handles back-to-back (1-cycle) RAW hazards, where an instruction in EX consumes a register produced by the immediately preceding instruction now in WB. The forwarding unit compares **EX_WB_Write_Reg** against the ID/EX source addresses (rs1, rs2, rs3) and muxes **EX_WB_Write_Data** onto the corresponding ALU operand inputs whenever **EX_WB_Wr_En** is high and the source operand is valid.

This two-stage scheme also handles double-hazard priority automatically. If two consecutive instructions write to the same register and a third instruction reads it, the decode stage captures the older instruction's result via write-through bypass, and on the following cycle the execute-stage forwarding mux overrides that value with the newer instruction's result from EX/WB.

### Preventing Excessive Forwarding ###
To prevent forwarding of values on source inputs that aren't used, a **ID_EX_RS_DATA_Valid** signal is used to determine which source register inputs correspond to actual register inputs and helps in the determination of whether they need to be checked for forwarding.
