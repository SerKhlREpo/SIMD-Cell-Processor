#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>

#include "FuncDef.h"


void LoadImm (unsigned _BitInt(3) idx, unsigned _BitInt(16) Imm, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) Rd_val = registerFile[(int)Rd];
    unsigned _BitInt(128) mask = 0;

    // Calculate the expected result
    mask = (unsigned _BitInt(128))0xFFFF << ((unsigned _BitInt(7))idx << 4);
    mask = ~mask;
    Rd_val &= mask;
    Rd_val |= ((unsigned _BitInt(128))Imm << (idx * 16));
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulIntAddLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;
    // Calculate the expected result
    for (int j = 0; j < 4; j++)
    {
        int16_t val3 = (int16_t)(((rs3 >> (32 * j)) & 0xFFFF));
        int16_t val2 = (int16_t)(((rs2 >> (32 * j)) & 0xFFFF));
        int32_t product = (int32_t)val3 * (int32_t)val2;
        int32_t val1 = (int32_t)(rs1 >> (32 * j));
        int64_t sum = (int64_t)product + (int64_t)val1;
        if (sum > INT32_MAX || sum < INT32_MIN)
        {
            sum = (sum > INT32_MAX) ? INT32_MAX : INT32_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint32_t)sum << j * 32;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulIntAddHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 4; j++)
    {
        int16_t val3 = (int16_t)(((rs3 >> (32 * j)) & 0xFFFF0000) >> 16);
        int16_t val2 = (int16_t)(((rs2 >> (32 * j)) & 0xFFFF0000) >> 16);
        int32_t product = (int32_t)val3 * (int32_t)val2;
        int32_t val1 = (int32_t)(rs1 >> (32 * j));
        int64_t sum = (int64_t)product + (int64_t)val1;
        if (sum > INT32_MAX || sum < INT32_MIN)
        {
            sum = (sum > INT32_MAX) ? INT32_MAX : INT32_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint32_t)sum << j * 32;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulIntSubLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 4; j++)
    {
        int16_t val3 = (int16_t)(((rs3 >> (32 * j)) & 0xFFFF));
        int16_t val2 = (int16_t)(((rs2 >> (32 * j)) & 0xFFFF));
        int32_t product = (int32_t)val3 * (int32_t)val2;
        int32_t val1 = (int32_t)(rs1 >> (32 * j));
        int64_t sum = (int64_t)val1 - (int64_t)product;
        if (sum > INT32_MAX || sum < INT32_MIN)
        {
            sum = (sum > INT32_MAX) ? INT32_MAX : INT32_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint32_t)sum << j * 32;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulIntSubHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 4; j++)
    {
        int16_t val3 = (int16_t)(((rs3 >> (32 * j)) & 0xFFFF0000) >> 16);
        int16_t val2 = (int16_t)(((rs2 >> (32 * j)) & 0xFFFF0000) >> 16);
        int32_t product = (int32_t)val3 * (int32_t)val2;
        int32_t val1 = (int32_t)(rs1 >> (32 * j));
        int64_t sum = (int64_t)val1 - (int64_t)product;
        if (sum > INT32_MAX || sum < INT32_MIN)
        {
            sum = (sum > INT32_MAX) ? INT32_MAX : INT32_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint32_t)sum << j * 32;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulLongAddLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 2; j++)
    {
        int32_t val3 = (int32_t)(((rs3 >> (64 * j)) & 0xFFFFFFFF));
        int32_t val2 = (int32_t)(((rs2 >> (64 * j)) & 0xFFFFFFFF));
        int64_t product = (int64_t)val3 * (int64_t)val2;
        int64_t val1 = (int64_t)(rs1 >> (64 * j));
        _BitInt(128) sum = (_BitInt(128))product + (_BitInt(128))val1;
        if (sum > INT64_MAX || sum < INT64_MIN)
        {
            sum = (sum > INT64_MAX) ? INT64_MAX : INT64_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint64_t)sum << j * 64;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulLongAddHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 2; j++)
    {
        int32_t val3 = (int32_t)(((rs3 >> (64 * j)) & 0xFFFFFFFF00000000) >> 32);
        int32_t val2 = (int32_t)(((rs2 >> (64 * j)) & 0xFFFFFFFF00000000) >> 32);
        int64_t product = (int64_t)val3 * (int64_t)val2;
        int64_t val1 = (int64_t)(rs1 >> (64 * j));
        _BitInt(128) sum = (_BitInt(128))product + (_BitInt(128))val1;
        if (sum > INT64_MAX || sum < INT64_MIN)
        {
            sum = (sum > INT64_MAX) ? INT64_MAX : INT64_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint64_t)sum << j * 64;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulLongSubLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 2; j++)
    {
        int32_t val3 = (int32_t)(((rs3 >> (64 * j)) & 0xFFFFFFFF));
        int32_t val2 = (int32_t)(((rs2 >> (64 * j)) & 0xFFFFFFFF));
        int64_t product = (int64_t)val3 * (int64_t)val2;
        int64_t val1 = (int64_t)(rs1 >> (64 * j));
        _BitInt(128) sum = (_BitInt(128))val1 - (_BitInt(128))product;
        if (sum > INT64_MAX || sum < INT64_MIN)
        {
            sum = (sum > INT64_MAX) ? INT64_MAX : INT64_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint64_t)sum << j * 64;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MulLongSubHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) rs3 = registerFile[(int)R3];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate the expected result
    for (int j = 0; j < 2; j++)
    {
        int32_t val3 = (int32_t)(((rs3 >> (64 * j)) & 0xFFFFFFFF00000000) >> 32);
        int32_t val2 = (int32_t)(((rs2 >> (64 * j)) & 0xFFFFFFFF00000000) >> 32);
        int64_t product = (int64_t)val3 * (int64_t)val2;
        int64_t val1 = (int64_t)(rs1 >> (64 * j));
        _BitInt(128) sum = (_BitInt(128))val1 - (_BitInt(128))product;
        if (sum > INT64_MAX || sum < INT64_MIN)
        {
            sum = (sum > INT64_MAX) ? INT64_MAX : INT64_MIN;
        }
        Rd_val |= (unsigned _BitInt(128))(uint64_t)sum << j * 64;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void ABSDB (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    unsigned char* rs2Byte = (unsigned char*)&rs2;
    unsigned char* rs1Byte = (unsigned char*)&rs1;
    unsigned char diff;
    for (int j = 0; j < 16; j++)
    {
        diff = (*rs2Byte > *rs1Byte) ? *rs2Byte - *rs1Byte : *rs1Byte - *rs2Byte;
        Rd_val = Rd_val | ((_BitInt(128))diff << j * 8); // This is due to the little endianess of the computer I am running this on
        rs2Byte++;
        rs1Byte++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void AU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs2Word = (uint32_t*)&rs2;
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t sum;
    for (int j = 0; j < 4; j++)
    {
        sum = *rs1Word + *rs2Word;
        Rd_val = Rd_val | ((_BitInt(128))sum << j * 32); // This is due to the little endianess of the computer I am running this on
        rs2Word++;
        rs1Word++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void CNT1W (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    for (int j = 0; j < 4; j++)
    {
        unsigned char count = 0;
        uint32_t word = *rs1Word;
        for (int k = 0; k < 32; k++)
        {
            count = (word & 0b1) ? count + 1 : count;
            word = word >> 1;
        }
        Rd_val = Rd_val | ((_BitInt(128))count << j * 32); // This is due to the little endianess of the computer I am running this on
        rs1Word++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void AHS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    int16_t* rs1Word = (int16_t*)&rs1;
    int16_t* rs2Word = (int16_t*)&rs2;
    for (int j = 0; j < 8; j++)
    {
        int32_t sum = *rs1Word + *rs2Word;
        if (sum > INT16_MAX)
            sum = INT16_MAX;
        if (sum < INT16_MIN)
            sum = INT16_MIN;
        Rd_val = Rd_val | (unsigned _BitInt(128))((uint16_t)sum) << (j * 16); // This is due to the little endianess of the computer I am running this on
        rs1Word++;
        rs2Word++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void AND (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];

    // Calculate Result
    registerFile[(int)Rd] = rs1 & rs2;
    return;
}


void BCW (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        *rdWord = *rs1Word;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MAXWS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    int32_t* rs1Word = (int32_t*)&rs1;
    int32_t* rs2Word = (int32_t*)&rs2;
    int32_t* rdWord = (int32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        *rdWord = (*rs1Word > *rs2Word) ? *rs1Word : *rs2Word;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MINWS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    int32_t* rs1Word = (int32_t*)&rs1;
    int32_t* rs2Word = (int32_t*)&rs2;
    int32_t* rdWord = (int32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        *rdWord = (*rs1Word < *rs2Word) ? *rs1Word : *rs2Word;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MLHU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rs2Word = (uint32_t*)&rs2;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        uint16_t val1 = (uint16_t)(*rs1Word & 0xFFFF);
        uint16_t val2 = (uint16_t)(*rs2Word & 0xFFFF);
        uint32_t product = val1 * val2;
        *rdWord = product;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void MLHCU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        uint16_t val1 = (uint16_t)(*rs1Word & 0xFFFF);
        uint16_t val2 = (uint16_t)(R2);
        uint32_t product = val1 * val2;
        *rdWord = product;
        rs1Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void OR (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];

    // Calculate Result
    registerFile[(int)Rd] = rs1 | rs2;
    return;
}


void CNTLZ (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        unsigned char count = 0;
        uint32_t word = *rs1Word;
        for (int k = 0; k < 32; k++)
        {
            if (word == 0)
                break;
            count++;
            word = word >> 1;
        }
        *rdWord = 32 - count;
        rs1Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void ROTW (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[R1];
    unsigned _BitInt(128) rs2 = registerFile[R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rs2Word = (uint32_t*)&rs2;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        uint32_t word = *rs1Word;
        unsigned char shamt = (unsigned char)(*rs2Word & 0x1F);
        for (unsigned char k = 0; k < shamt; k++)
        {
            bool add = false;
            if (word & 0x1 == 1)
                add = true;
            word = word >> 1;
            if (add)
                word |= (1 << 31);
        }
        *rdWord = word;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void SFWU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    uint32_t* rs1Word = (uint32_t*)&rs1;
    uint32_t* rs2Word = (uint32_t*)&rs2;
    uint32_t* rdWord = (uint32_t*)&Rd_val;
    for (int j = 0; j < 4; j++)
    {
        *rdWord = *rs2Word - *rs1Word;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}


void SFHS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd)
{
    // Define all variables
    unsigned _BitInt(128) rs1 = registerFile[(int)R1];
    unsigned _BitInt(128) rs2 = registerFile[(int)R2];
    unsigned _BitInt(128) Rd_val = 0;

    // Calculate Result
    int16_t* rs1Word = (int16_t*)&rs1;
    int16_t* rs2Word = (int16_t*)&rs2;
    int16_t* rdWord = (int16_t*)&Rd_val;
    for (int j = 0; j < 8; j++)
    {
        int32_t diff = *rs2Word - *rs1Word;
        if (diff < INT16_MIN)
            diff = INT16_MIN;
        if (diff > INT16_MAX)
            diff = INT16_MAX;
        *rdWord = (int16_t)diff;
        rs1Word++;
        rs2Word++;
        rdWord++;
    }
    registerFile[(int)Rd] = Rd_val;
    return;
}
