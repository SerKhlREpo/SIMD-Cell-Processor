#include <stdio.h>
#include <stdlib.h>
#include "FuncDef.h"

unsigned _BitInt(128) registerFile[32] = {0,0,0,0,0,0,0,0,
                                          0,0,0,0,0,0,0,0,
                                          0,0,0,0,0,0,0,0,
                                          0,0,0,0,0,0,0,0};

int main ()
{
    // Open file with machine code to be simulated
    FILE* input = fopen ("MachineCode.txt", "r");
    FILE* output = fopen ("RegisterFile.txt", "w");
    char instrStr[26];
    unsigned _BitInt(5) R1, R2, R3, Rd;
    unsigned _BitInt(25) instrNum;
    unsigned _BitInt(4) type;
    if (input == NULL)
    {
        printf ("Error: Could not open MachineCode.txt");
        exit (1);
    }
    if (output == NULL)
    {
        printf ("Error: Could not open Register.txt");
        exit (1);
    }

    // Loop through the machine instructions and decode each instruction individually and call
    // appropriate function to act upon
    while (fscanf (input, "%s", instrStr) == 1)
    {
        // Seperate into different instruction types
        if (instrStr[0] == '0')              // 4.1 instruction
        {
            unsigned _BitInt(16) Imm;
            instrNum = (unsigned _BitInt(25))strtol (instrStr, NULL, 2);
            Rd = instrNum & (unsigned _BitInt(5))0b11111;
            Imm = (unsigned _BitInt(16))((instrNum & (65535 << 5)) >> 5);
            type = (unsigned _BitInt(3))((instrNum & (0b111 << 21)) >> 21);
            LoadImm (type, Imm, Rd);
        } else if (instrStr[1] == '0')       // 4.2 instructions
        {
            instrNum = (unsigned _BitInt(25))strtol (instrStr, NULL, 2);
            Rd = instrNum & (unsigned _BitInt(5))0b11111;
            R1 = (unsigned _BitInt(5))((instrNum & (31 << 5)) >> 5);
            R2 = (unsigned _BitInt(5))((instrNum & (31 << 10)) >> 10);
            R3 = (unsigned _BitInt(5))((instrNum & (31 << 15)) >> 15);
            type = (unsigned _BitInt(3))((instrNum & (7 << 20)) >> 20);
            switch (type)
            {
                case 0:
                    MulIntAddLow (R3, R2, R1, Rd);
                break;
                case 1:
                    MulIntAddHigh (R3, R2, R1, Rd);
                break;
                case 2:
                    MulIntSubLow (R3, R2, R1, Rd);
                break;
                case 3:
                    MulIntSubHigh (R3, R2, R1, Rd);
                break;
                case 4:
                    MulLongAddLow (R3, R2, R1, Rd);
                break;
                case 5:
                    MulLongAddHigh (R3, R2, R1, Rd);
                break;
                case 6:
                    MulLongSubLow (R3, R2, R1, Rd);
                break;
                case 7:
                    MulLongSubHigh (R3, R2, R1, Rd);
                break;
            }
            
        } else                                  // 4.3 instructions
        {
            for (int i = 2; i < 6; i++)
                instrStr[i] = '1';
            instrNum = (unsigned _BitInt(25))strtol (instrStr, NULL, 2);
            Rd = instrNum & (unsigned _BitInt(5))0b11111;
            R1 = (unsigned _BitInt(5))((instrNum & (31 << 5)) >> 5);
            R2 = (unsigned _BitInt(5))((instrNum & (31 << 10)) >> 10);
            type = (unsigned _BitInt(4))((instrNum & (15 << 15)) >> 15);
            switch (type)
            {
                case 0:
                    continue;                   // Do nothing for nop
                break;
                case 1:
                    ABSDB (R2, R1, Rd);
                break;
                case 2:
                    AU (R2, R1, Rd);
                break;
                case 3:
                    CNT1W (R1, Rd);
                break;
                case 4:
                    AHS (R2, R1, Rd);
                break;
                case 5:
                    AND (R2, R1, Rd);
                break;
                case 6:
                    BCW (R1, Rd);
                break;
                case 7:
                    MAXWS (R2, R1, Rd);
                break;
                case 8:
                    MINWS (R2, R1, Rd);
                break;
                case 9:
                    MLHU (R2, R1, Rd);
                break;
                case 10:
                    MLHCU (R2, R1, Rd);
                break;
                case 11:
                    OR (R2, R1, Rd);
                break;
                case 12:
                    CNTLZ (R1, Rd);
                break;
                case 13:
                    ROTW (R2, R1, Rd);
                break;
                case 14:
                    SFWU (R2, R1, Rd);
                break;
                case 15:
                    SFHS (R2, R1, Rd);
                break;
            }
        }
    }

    // Print register file as results to terminal
    for (int i = 0; i < 32; i++)
    {
        fprintf (output, "R%d: %08x%08x%08x%08x\n", i, 
            (uint32_t)(registerFile[i] >> 96), (uint32_t)(registerFile[i] >> 64), (uint32_t)(registerFile[i] >> 32), (uint32_t)registerFile[i]);
    }

    // Close the file pointers
    fclose (output);
    fclose (input);
    return 0;
}


