#ifndef FUNCDEF_H
#define FUNCDEF_H

#include <stdio.h>
#include <stdint.h>
#include <inttypes.h>

extern unsigned _BitInt(128) registerFile[32];

// 4.1 instructions
void LoadImm (unsigned _BitInt(3) idx, unsigned _BitInt(16) Imm, unsigned _BitInt(5) Rd);

// R4 (4.2) instructions
void MulIntAddLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulIntAddHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulIntSubLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulIntSubHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulLongAddLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulLongAddHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulLongSubLow (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MulLongSubHigh (unsigned _BitInt(5) R3, unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);

// R3 (4.3) instructions
void ABSDB (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void AU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void CNT1W (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void AHS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void AND (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void BCW (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MAXWS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MINWS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MLHU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void MLHCU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void OR (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void CNTLZ (unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void ROTW  (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void SFWU (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);
void SFHS (unsigned _BitInt(5) R2, unsigned _BitInt(5) R1, unsigned _BitInt(5) Rd);

#endif