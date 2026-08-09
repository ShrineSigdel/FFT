module fft_8point_dit #(
    parameter DATA_WIDTH = 16  
)(
    // Control Signals
    input  wire                            clk,       
    input  wire                            rst,       
    input  wire                            load,  

    // Packed 1D vectors for 8 complex inputs 
    input  wire signed [8*DATA_WIDTH-1:0]  x_re,
    input  wire signed [8*DATA_WIDTH-1:0]  x_im,

    // Status Signal
    output reg                             done,      

    // 8 Complex Outputs: X[0] through X[7]
    output reg signed [DATA_WIDTH-1:0]     X0_re, X0_im,
    output reg signed [DATA_WIDTH-1:0]     X1_re, X1_im,
    output reg signed [DATA_WIDTH-1:0]     X2_re, X2_im,
    output reg signed [DATA_WIDTH-1:0]     X3_re, X3_im,
    output reg signed [DATA_WIDTH-1:0]     X4_re, X4_im,
    output reg signed [DATA_WIDTH-1:0]     X5_re, X5_im,
    output reg signed [DATA_WIDTH-1:0]     X6_re, X6_im,
    output reg signed [DATA_WIDTH-1:0]     X7_re, X7_im
);

    reg signed [DATA_WIDTH-1:0] data_re[0:7], data_im[0:7];

    reg [2:0] state;
    localparam IDLE   = 3'b000, 
               LOAD   = 3'b001, 
               STAGE1 = 3'b010, 
               STAGE2 = 3'b011, 
               STAGE3 = 3'b100, 
               DONE   = 3'b101;

    reg signed [DATA_WIDTH-1:0] stage1_re[0:7], stage1_im[0:7];
    reg signed [DATA_WIDTH-1:0] stage2_re[0:7], stage2_im[0:7];
    reg signed [DATA_WIDTH-1:0] stage3_re[0:7], stage3_im[0:7];

    reg [3:0] idx;

    // Twiddle factor constant for 0.7071 in Q15 format (0.70710678 * 32768 ≈ 23170)
    localparam signed [15:0] W1_8 = 16'sd23170;

    // 3-bit bit-reversal function
    function [2:0] bit_rev3(input [2:0] index);
        bit_rev3 = {index[0], index[1], index[2]}; 
    endfunction

    integer i; 

    // Temporary storage for Stage 3 complex multiplication results
    reg signed [DATA_WIDTH-1:0] t1_re, t1_im;
    reg signed [DATA_WIDTH-1:0] t3_re, t3_im;

    always @(posedge clk or posedge rst) begin : fft_process
        if (rst) begin
            state <= IDLE;
            done  <= 0;
            idx   <= 0;
            
            X0_re <= 0; X0_im <= 0; X1_re <= 0; X1_im <= 0;
            X2_re <= 0; X2_im <= 0; X3_re <= 0; X3_im <= 0;
            X4_re <= 0; X4_im <= 0; X5_re <= 0; X5_im <= 0;
            X6_re <= 0; X6_im <= 0; X7_re <= 0; X7_im <= 0;
        end else begin
            case (state)

                IDLE: begin
                    done <= 0;
                    idx  <= 0;
                    if (load) state <= LOAD;
                end

                LOAD: begin
                    // Extract sliced elements from flattened 1D input bus
                    data_re[bit_rev3(idx[2:0])] <= x_re[idx[2:0]*DATA_WIDTH +: DATA_WIDTH];
                    data_im[bit_rev3(idx[2:0])] <= x_im[idx[2:0]*DATA_WIDTH +: DATA_WIDTH];

                    if (idx == 7) begin
                        idx   <= 0;
                        state <= STAGE1;
                    end else begin
                        idx   <= idx + 1;
                    end
                end

                STAGE1: begin
                    for (i = 0; i < 8; i = i + 2) begin
                        stage1_re[i]   <= data_re[i] + data_re[i+1];
                        stage1_im[i]   <= data_im[i] + data_im[i+1];
                        stage1_re[i+1] <= data_re[i] - data_re[i+1];
                        stage1_im[i+1] <= data_im[i] - data_im[i+1];
                    end  

                    state <= STAGE2;
                end

                STAGE2: begin
                    for (i = 0; i < 8; i = i + 4) begin
                        stage2_re[i]     <= stage1_re[i] + stage1_re[i+2];
                        stage2_im[i]     <= stage1_im[i] + stage1_im[i+2];
                        stage2_re[i + 2] <= stage1_re[i] - stage1_re[i+2];
                        stage2_im[i + 2] <= stage1_im[i] - stage1_im[i+2];

                        stage2_re[i + 1] <= stage1_re[i + 1] + stage1_im[i + 3];
                        stage2_im[i + 1] <= stage1_im[i + 1] - stage1_re[i + 3];
                        stage2_re[i + 3] <= stage1_re[i + 1] - stage1_im[i + 3];
                        stage2_im[i + 3] <= stage1_im[i + 1] + stage1_re[i + 3];
                    end 

                    state <= STAGE3;
                end

                STAGE3: begin
                    stage3_re[0] <= stage2_re[0] + stage2_re[4];
                    stage3_im[0] <= stage2_im[0] + stage2_im[4];
                    stage3_re[4] <= stage2_re[0] - stage2_re[4];
                    stage3_im[4] <= stage2_im[0] - stage2_im[4];

                    t1_re = $signed((stage2_re[5] + stage2_im[5]) * W1_8) >>> 15;
                    t1_im = $signed((stage2_im[5] - stage2_re[5]) * W1_8) >>> 15;

                    stage3_re[1] <= stage2_re[1] + t1_re;
                    stage3_im[1] <= stage2_im[1] + t1_im;
                    stage3_re[5] <= stage2_re[1] - t1_re;
                    stage3_im[5] <= stage2_im[1] - t1_im;

                    stage3_re[2] <= stage2_re[2] + stage2_im[6];
                    stage3_im[2] <= stage2_im[2] - stage2_re[6];
                    stage3_re[6] <= stage2_re[2] - stage2_im[6];
                    stage3_im[6] <= stage2_im[2] + stage2_re[6];

                    t3_re = $signed((stage2_im[7] - stage2_re[7]) * W1_8) >>> 15;
                    t3_im = $signed((-stage2_re[7] - stage2_im[7]) * W1_8) >>> 15;

                    stage3_re[3] <= stage2_re[3] + t3_re;
                    stage3_im[3] <= stage2_im[3] + t3_im;
                    stage3_re[7] <= stage2_re[3] - t3_re;
                    stage3_im[7] <= stage2_im[3] - t3_im;

                    state <= DONE;
                end

                DONE: begin
                    done <= 1;

                    X0_re <= stage3_re[0]; X0_im <= stage3_im[0];
                    X1_re <= stage3_re[1]; X1_im <= stage3_im[1];
                    X2_re <= stage3_re[2]; X2_im <= stage3_im[2];
                    X3_re <= stage3_re[3]; X3_im <= stage3_im[3];
                    X4_re <= stage3_re[4]; X4_im <= stage3_im[4];
                    X5_re <= stage3_re[5]; X5_im <= stage3_im[5];
                    X6_re <= stage3_re[6]; X6_im <= stage3_im[6];
                    X7_re <= stage3_re[7]; X7_im <= stage3_im[7];

                    if (!load) state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule