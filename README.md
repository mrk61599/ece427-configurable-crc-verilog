# Configurable CRC Generator and Checker (Verilog)

**Author:** Meetkumar Kapadiya  
**Course:** ECE 427, Digital Systems Design with Verilog, CSUN, Fall 2026 (Project #21)

A small, parameterized Verilog design that adds a CRC to a block of data, sends it through a "noisy wire" that can flip chosen bits, and checks the frame at the receiver. One set of parameters turns the same code into CRC-4, CRC-8 or CRC-16.

```
data_in ──► crc_generator ──► {data, crc} frame ──► error_injector ──► crc_checker ──► crc_ok / crc_error
              (sender)                              (frame ^ mask)      (receiver)
```

## How it works
- **Generator:** a bit-serial LFSR. Each clock it XORs the top CRC bit with the next data bit (MSB first), shifts left, and XORs with `POLY` when that result is 1. `DATA_W` bits take `DATA_W` clocks.
- **Error injector:** `frame_out = frame_in ^ error_mask`. Every 1 in the mask flips one bit.
- **Checker:** reuses the same `crc_generator` on the received data and compares the result with the CRC that came in the frame. The CRC logic exists in one module only, so sender and receiver can't disagree.

### Parameters
| Parameter | Meaning | Default |
|---|---|---|
| `DATA_W` | data bits | 8 |
| `CRC_W` | CRC bits | 8 |
| `POLY` | polynomial without the top 1 | `8'h07` (x⁸ + x² + x + 1) |

```verilog
crc_top #(.DATA_W(8), .CRC_W(16), .POLY(16'h1021)) dut ( ... );   // CRC-16
```

## Files
| File | What it is |
|---|---|
| `crc_generator.v` | bit-serial CRC generator |
| `error_injector.v` | XOR-mask bit flipper (channel model) |
| `crc_checker.v` | recomputes and compares the CRC |
| `crc_top.v` | connects generator, frame, injector and checker |
| `tb_crc.v` | main CRC-8 test: 8 good/bad frames, self-checking |
| `tb_config.v` | CRC-4 / 8 / 16 from the same code, plus "123456789" known-answer checks |
| `tb_all_errors.v` | tries every possible error pattern on one frame |
| `tb_hand.v` | checks a hand-worked example (100100 ÷ 1101 → 001) |

## Results
| Test | Result |
|---|---|
| `tb_crc` | 8 / 8 PASS (the 8th one is a known undetectable error, mask `0107`, which the testbench expects) |
| `tb_config` | CRC-8("123456789") = `F4`, CRC-16/XMODEM = `31C3`; both match the published check values |
| `tb_all_errors` | CRC-4: 3,840 of 4,095 caught (93.8%). CRC-8: 65,280 of 65,535 caught (99.6%) |
| `tb_hand` | remainder `001`, same as the hand calculation |

CRC-8 catches every 1, 2 and 3-bit error in the 16-bit frame. Each CRC misses exactly 255 patterns: the ones that turn the frame into one of the other 255 valid frames.

## How to run
**Cadence Xcelium (SimVision waveforms):**
```bash
D="crc_generator.v error_injector.v crc_checker.v crc_top.v"
xrun -access +rwc $D tb_crc.v
xrun -access +rwc $D tb_config.v
xrun -access +rwc $D tb_all_errors.v
xrun -access +rwc crc_generator.v tb_hand.v
xrun -access +rwc -gui $D tb_crc.v      # open in SimVision
```

**Icarus Verilog (free):**
```bash
iverilog -g2005 -o sim crc_generator.v error_injector.v crc_checker.v crc_top.v tb_crc.v && vvp sim
```
`tb_crc` also writes `crc.vcd`, which you can open in GTKWave.

## Limitations
- Detects errors but does not correct them.
- One bit per clock, so long data is slow (a byte-wide version would be the next step).
- `POLY` and the widths are set at elaboration time, not changed while running.
- Verified in simulation only, not on an FPGA board.
