#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>


// Convert Binary into string
void hexToStr (_BitInt(25) num, char* output)
{
    for (int i = 0; i < 25; i++)
    {
        output[25-(i+1)] = (num & 0x1) + '0';
        num = num >> 1;
    }
    output[25] = '\0';
    return;
}

// Deal with converting arguments into valid numbers
int convertRegIntoNum (char *Reg)
{
    // Split into cases of decimal, hex, binary
    if (Reg[0] == '0')
    {
        if (Reg[1] == 'b')  // Binary
        {
            Reg += 2;
            return (int)strtol (Reg, NULL, 2);
        } else if (Reg[1] == 'x') // Hex
        {
            return (int)strtol (Reg, NULL, 16);
        } else // Decimal with leading zero
        {
            return (int)strtol (Reg, NULL, 10);
        }
    } else if (Reg[0] == 'R')   // Register value
    {
        Reg++;
        return (int)strtol (Reg, NULL, 10);
    } else  // Decimal
    {
        return (int)strtol (Reg, NULL, 10);
    }
}

// Deal with 4.2 instructions
void instr_4_2 (int type, FILE* input, FILE* output)
{
    uint8_t R3, R2, R1, Rd;
    unsigned _BitInt(25) instrNum = 0;
    char arg1[20], arg2[20], arg3[20], arg4[20], instrStr[26];
    fscanf (input, "%s %s %s %s", arg1, arg2, arg3, arg4);
    R3 = convertRegIntoNum (arg1);
    R2 = convertRegIntoNum (arg2);
    R1 = convertRegIntoNum (arg3);
    Rd = convertRegIntoNum (arg4);
    instrNum = (2 << 23) | (type << 20) | (R3 << 15) | (R2 << 10) | (R1 << 5) | Rd;
    hexToStr (instrNum, instrStr);
    fprintf (output, "%s\n", instrStr);
    return;
}

// Deal with most 4.3 instructions
void instr_4_3 (int type, FILE* input, FILE* output)
{
    uint8_t R2, R1, Rd;
    unsigned _BitInt(25) instrNum = 0;
    char arg1[20], arg2[20], arg3[20], instrStr[26];
    fscanf (input, "%s %s %s", arg1, arg2, arg3);
    R2 = convertRegIntoNum (arg1);
    R1 = convertRegIntoNum (arg2);
    Rd = convertRegIntoNum (arg3);
    instrNum = (3 << 23) | (0b1111 << 19) | (type << 15) | (R2 << 10) | (R1 << 5) | Rd;
    hexToStr (instrNum, instrStr);
    for (int i = 2; i < 6; i++)
        instrStr[i] = '?';
    fprintf (output, "%s\n", instrStr);
    return;
}

int main ()
{
    char opcode[10];
    int instructions = 0;
    FILE* input = fopen ("Assembly.txt", "r");
    if (input == NULL)
    {
        printf ("Error: Could not open Assembly.txt");
        exit (1);
    }
    FILE* output = fopen ("MachineCode.txt", "w");
    if (output == NULL)
    {
        printf ("Error: Could not open MachineCode.txt");
        exit (1);
    }

    // Read Assembly file until EOF
    uint8_t Rd, Idx, R1, R2, R3;
    uint16_t Imm;
    while (fscanf (input, "%s ", opcode) != EOF)
    {
        // 4.1 instructions
        if (!strcmp ("LI", opcode))
        {
            char arg1[20], arg2[20], arg3[20], instrStr[26];
            unsigned _BitInt(25) instrNum = 0;
            fscanf (input, "%s %s %s", arg1, arg2, arg3);
            Rd = convertRegIntoNum (arg1);
            Idx = convertRegIntoNum (arg2);
            Imm = convertRegIntoNum (arg3);
            instrNum = (Idx << 21) | (Imm << 5) | Rd;
            hexToStr (instrNum, instrStr);
            fprintf (output, "%s\n", instrStr);
        }   // 4.2 instructions 
        else if (!strcmp ("MIAL", opcode))
        {
            instr_4_2 (0, input, output);
        } else if (!strcmp ("MIAH", opcode))
        {
            instr_4_2 (1, input, output);
        } else if (!strcmp ("MISL", opcode))
        {
            instr_4_2 (2, input, output);
        } else if (!strcmp ("MISH", opcode))
        {
            instr_4_2 (3, input, output);
        } else if (!strcmp ("MLAL", opcode))
        {
            instr_4_2 (4, input, output);
        } else if (!strcmp ("MLAH", opcode))
        {
           instr_4_2 (5, input, output);
        } else if (!strcmp ("MLSL", opcode))
        {
           instr_4_2 (6, input, output);
        } else if (!strcmp ("MLSH", opcode))
        {
           instr_4_2 (7, input, output);
        } // 4.3 instructions
        else if (!strcmp ("NOP", opcode))
        {
            fprintf (output, "%s\n", "11????0000000000000000000");
        } else if (!strcmp ("ABSDB", opcode))
        {
            instr_4_3 (1, input, output);
        } else if (!strcmp ("AU", opcode))
        {
            instr_4_3 (2, input, output);
        } else if (!strcmp ("CNT1W", opcode))
        {
            char arg1[20], arg2[20], instrStr[26];
            unsigned _BitInt(25) instrNum = 0;
            fscanf (input, "%s %s", arg1, arg2);
            R1 = convertRegIntoNum (arg1);
            Rd = convertRegIntoNum (arg2);
            instrNum = (3 << 23) | (0b1111 << 19) | (3 << 15) | (R1 << 5) | Rd;
            hexToStr (instrNum, instrStr);
            for (int i = 2; i < 6; i++)
                instrStr[i] = '?';
            fprintf (output, "%s\n", instrStr);
        } else if (!strcmp ("AHS", opcode))
        {
            instr_4_3 (4, input, output);
        } else if (!strcmp ("AND", opcode))
        {
            instr_4_3 (5, input, output);
        } else if (!strcmp ("BCW", opcode))
        {
            char arg1[20], arg2[20], instrStr[26];
            unsigned _BitInt(25) instrNum = 0;
            fscanf (input, "%s %s", arg1, arg2);
            R1 = convertRegIntoNum (arg1);
            Rd = convertRegIntoNum (arg2);
            instrNum = (3 << 23) | (0b1111 << 19) | (6 << 15) | (R1 << 5) | Rd;
            hexToStr (instrNum, instrStr);
            for (int i = 2; i < 6; i++)
                instrStr[i] = '?';
            fprintf (output, "%s\n", instrStr);
        } else if (!strcmp ("MAXWS", opcode))
        {
            instr_4_3 (7, input, output);
        } else if (!strcmp ("MINWS", opcode))
        {
            instr_4_3 (8, input, output);
        } else if (!strcmp ("MLHU", opcode))
        {
            instr_4_3 (9, input, output);
        } else if (!strcmp ("MLHCU", opcode))
        {
            char arg1[20], arg2[20], arg3[20], instrStr[26];
            unsigned _BitInt(25) instrNum = 0;
            fscanf (input, "%s %s %s", arg1, arg2, arg3);
            R1 = convertRegIntoNum (arg1);
            Imm = convertRegIntoNum (arg2);
            Rd = convertRegIntoNum (arg3);
            instrNum = (3 << 23) | (0b1111 << 19) | (10 << 15) | (Imm << 10) | (R1 << 5) | Rd;
            hexToStr (instrNum, instrStr);
            for (int i = 2; i < 6; i++)
                instrStr[i] = '?';
            fprintf (output, "%s\n", instrStr);
        } else if (!strcmp ("OR", opcode))
        {
            instr_4_3 (11, input, output);
        } else if (!strcmp ("CNTLZ", opcode))
        {
            char arg1[20], arg2[20], instrStr[26];
            unsigned _BitInt(25) instrNum = 0;
            fscanf (input, "%s %s", arg1, arg2);
            R1 = convertRegIntoNum (arg1);
            Rd = convertRegIntoNum (arg2);
            instrNum = (3 << 23) | (0b1111 << 19) | (12 << 15) | (R1 << 5) | Rd;
            hexToStr (instrNum, instrStr);
            for (int i = 2; i < 6; i++)
                instrStr[i] = '?';
            fprintf (output, "%s\n", instrStr);
        } else if (!strcmp ("ROTW", opcode))
        {
            instr_4_3 (13, input, output);
        } else if (!strcmp ("SFWU", opcode))
        {
            instr_4_3 (14, input, output);
        } else if (!strcmp ("SFHS", opcode))
        {
            instr_4_3 (15, input, output);
        }
        instructions++;
    }
    // Detect whether there were more instruction than can fit in buffer
    if (instructions > 64)
    {
        printf ("Error: More than 64 instructions, cannot fit in buffer\n");
        return 0;
    }
    // Pad the rest of the instruction buffer with nops
    for ( ; instructions < 64; instructions++)
        fprintf (output, "%s\n", "11????0000000000000000000");

    fclose (input);
    fclose (output);
    return 0;
}