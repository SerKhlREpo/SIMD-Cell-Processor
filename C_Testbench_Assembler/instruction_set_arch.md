| instruction | format | Pseudo RTL |
| --- | --- | --- |
| Load Immediate | LI Rd Idx Imm | Rd[Idx] <= Imm |
| Multiple Integer Add Low | MIAL R3 R2 R1 Rd | Rd <= sat (R1 + R3[low] * R2[low]) |
| Multiple Integer Add High | MIAH R3 R2 R1 Rd | Rd <= sat (R1 + R3[high] * R2[high]) |
| Multiple Integer Sub Low | MISL R3 R2 R1 Rd | Rd <= sat (R1 - R3[low] * R2[low]) |
| Multiple Integer Sub High | MISH R3 R2 R1 Rd | Rd <= sat (R1 - R3[high] * R2[high]) |
| Multiple Long Add Low | MLAL R3 R2 R1 Rd | Rd <= sat (R1 + R3[low] * R2[low]) |
| Multiple Long Add High | MLAH R3 R2 R1 Rd | Rd <= sat (R1 + R3[high] * R2[high]) |
| Multiple Long Sub Low | MLSL R3 R2 R1 Rd | Rd <= sat (R1 - R3[low] * R2[low]) |
| Multiple Long Sub High | MLSH R3 R2 R1 Rd | Rd <= sat (R1- R3[high] * R2[high]) |
| Nop | NOP | - |
| Absolute Difference of Bytes | ABSDB R2 R1 Rd | Rd <= \|R2 - R1\| |
| Add Word Unsigned | AU R2 R1 Rd | Rd <= R2 + R1 |
| Count 1s in Word | CNT1W R1 Rd | Rd <= num_of_ones (R1) |
| Add Halfword Saturated | AHS R2 R1 Rd | Rd <= sat (R2 + R1) |
| Logical And | AND R2 R1 Rd | Rd <= R2 & R1 |
| Broadcast Word | BCW R1 Rd | Rd <= copy_to_higher_words (R1[low]) |
| Max Signed Word | MAXWS R2 R1 Rd | Rd <= max (R2, R1) |
| Min Signed Word | MINWS R2 R1 Rd | Rd <= min (R2, R1) |
| Multiple Low Unsigned | MLHU R2 R1 Rd | Rd <= R2[low] * R1[low] |
| Multiple Low by Constant Unsigned | MLHCU R1 Imm Rd | Rd <= R1[low] * Imm |
| Logical Or | OR R2 R1 Rd | Rd <= R2 \| R1 |
| Count Leading 0s in Words | CNTLZ R1 Rd | Rd <= count_leading_zero (R1) |
| Rotate Bits in Word | ROTW R2 R1 Rd | Rd <= R1 << R2 |
| Subtract from Word Unsigned | SFWU R2 R1 Rd | Rd <= R2 - R1 |
| Subtract from Halfword Saturated | SFHS R2 R1 Rd | Rd <= sat (R2 - R1) |
