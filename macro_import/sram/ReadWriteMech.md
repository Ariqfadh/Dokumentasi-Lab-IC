# SRAM Read and Write Mechanism

## WRITE Operation

1. Wait for the falling edge of the clock.
2. Set the target address (`AA`).
3. Set the input data (`DA`).
4. Set `BWEBA = 0` to enable writing.
5. Set `WEBA = 0` to select WRITE mode.
6. Set `CEBA = 0` to enable the SRAM.
7. At the next rising edge, the SRAM writes the data into the selected address.
8. Set `WEBA` and `CEBA` back to `1`.

## READ Operation

1. Wait for the falling edge of the clock.
2. Set the target address (`AA`).
3. Set `WEBA = 1` to select READ mode.
4. Set `CEBA = 0` to enable the SRAM.
5. At the next rising edge, the SRAM reads data from the selected address.
6. Wait for the output delay (`tcd`).
7. Read the output data from `QA`.
8. Set `CEBA = 1` to disable the SRAM.

## Control Signals

| Signal | READ | WRITE |
|---|---|---|
| `CEBA` | 0 | 0 |
| `WEBA` | 1 | 0 |
| `BWEBA` | Don't care | 0 = Enabled |
| `AA` | Read address | Write address |
| `DA` | Don't care | Input data |
| `QA` | Read data | Previous output |

**Note:** All control signals, address, and write data must satisfy the SRAM setup and hold timing requirements.
