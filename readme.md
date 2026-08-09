
# FFT assignment 

## Shrine Sigdel
### Roll no: 079BCT080



This project contains a Verilog implementation of an 8-point FFT using the Decimation in Time (DIT) algorithm . The design takes 8 complex inputs packed into flattened buses and, under a small state machine (IDLE → LOAD → STAGE1 → STAGE2 → STAGE3 → DONE), applies bit-reversal permutation followed by three radix-2 butterfly stages with twiddle factors to produce the 8-point frequency spectrum X[0]–X[7]. The `done` signal flags when the output is valid.

## Compile and Run 

Compile and run the simulation with Icarus Verilog using the Makefile:
```bash
make
```
Then open the generated `fft_sim.vcd` waveform in GTKWave:
```bash
gtkwave fft_sim.vcd
```

## Simulation Output

Output:
![FFT Simulation](ss/sim.png)