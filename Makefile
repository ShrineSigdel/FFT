SIM = fft_sim
SRC = fft.v tb_fft.v

all: $(SIM)

$(SIM): $(SRC)
	iverilog -o $(SIM) $(SRC)
	vvp $(SIM)

clean:
	rm -f $(SIM) fft_sim.vcd

.PHONY: all clean
