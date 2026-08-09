`timescale 1ns/1ps

module tb_fft_8point_dit;

    parameter DATA_WIDTH = 16;

    reg clk;
    reg rst;
    reg load;
    reg signed [8*DATA_WIDTH-1:0] x_re;
    reg signed [8*DATA_WIDTH-1:0] x_im;

    wire done;
    wire signed [DATA_WIDTH-1:0] X0_re, X0_im;
    wire signed [DATA_WIDTH-1:0] X1_re, X1_im;
    wire signed [DATA_WIDTH-1:0] X2_re, X2_im;
    wire signed [DATA_WIDTH-1:0] X3_re, X3_im;
    wire signed [DATA_WIDTH-1:0] X4_re, X4_im;
    wire signed [DATA_WIDTH-1:0] X5_re, X5_im;
    wire signed [DATA_WIDTH-1:0] X6_re, X6_im;
    wire signed [DATA_WIDTH-1:0] X7_re, X7_im;

    // Instantiate the FFT module
    fft_8point_dit #(DATA_WIDTH) uut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .x_re(x_re),
        .x_im(x_im),
        .done(done),
        .X0_re(X0_re), .X0_im(X0_im),
        .X1_re(X1_re), .X1_im(X1_im),
        .X2_re(X2_re), .X2_im(X2_im),
        .X3_re(X3_re), .X3_im(X3_im),
        .X4_re(X4_re), .X4_im(X4_im),
        .X5_re(X5_re), .X5_im(X5_im),
        .X6_re(X6_re), .X6_im(X6_im),
        .X7_re(X7_re), .X7_im(X7_im)
    );

    // Clock generator (10ns period)
    always #5 clk = ~clk;

    initial begin
        // Configure VCD waveform generation
        $dumpfile("fft_sim.vcd");
        $dumpvars(0, tb_fft_8point_dit);

        // Initialize signals
        clk = 0;
        rst = 1;
        load = 0;
        x_re = 0;
        x_im = 0;

        #20;
        rst = 0;
        #10;

        // Apply complex input vector x[n] = 100*(n+1) + j*100*(8-n)
        x_re[0*DATA_WIDTH +: DATA_WIDTH] = 16'sd100; x_im[0*DATA_WIDTH +: DATA_WIDTH] = 16'sd800;
        x_re[1*DATA_WIDTH +: DATA_WIDTH] = 16'sd200; x_im[1*DATA_WIDTH +: DATA_WIDTH] = 16'sd700;
        x_re[2*DATA_WIDTH +: DATA_WIDTH] = 16'sd300; x_im[2*DATA_WIDTH +: DATA_WIDTH] = 16'sd600;
        x_re[3*DATA_WIDTH +: DATA_WIDTH] = 16'sd400; x_im[3*DATA_WIDTH +: DATA_WIDTH] = 16'sd500;
        x_re[4*DATA_WIDTH +: DATA_WIDTH] = 16'sd500; x_im[4*DATA_WIDTH +: DATA_WIDTH] = 16'sd400;
        x_re[5*DATA_WIDTH +: DATA_WIDTH] = 16'sd600; x_im[5*DATA_WIDTH +: DATA_WIDTH] = 16'sd300;
        x_re[6*DATA_WIDTH +: DATA_WIDTH] = 16'sd700; x_im[6*DATA_WIDTH +: DATA_WIDTH] = 16'sd200;
        x_re[7*DATA_WIDTH +: DATA_WIDTH] = 16'sd800; x_im[7*DATA_WIDTH +: DATA_WIDTH] = 16'sd100;

        // Start FFT process
        load = 1;
        #10;
        load = 0;

        // Wait for completion signal
        @(posedge done);
        #1; 

        $display("--- FFT Output Spectrum (Complex Input) ---");
        $display("X[0] = %d + j(%d)", X0_re, X0_im);
        $display("X[1] = %d + j(%d)", X1_re, X1_im);
        $display("X[2] = %d + j(%d)", X2_re, X2_im);
        $display("X[3] = %d + j(%d)", X3_re, X3_im);
        $display("X[4] = %d + j(%d)", X4_re, X4_im);
        $display("X[5] = %d + j(%d)", X5_re, X5_im);
        $display("X[6] = %d + j(%d)", X6_re, X6_im);
        $display("X[7] = %d + j(%d)", X7_re, X7_im);

        #20;
        $finish;
    end

endmodule