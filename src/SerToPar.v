`timescale 1ns / 1ps

module SerToPar (
    input  wire        clk,
    input  wire        rst,
    input  wire        IncomingBit,
    output reg  [11:0] parallel_out,
    output reg         inst_ready
);
    reg [11:0] shift_reg;
    reg [3:0]  bit_cnt;

    wire [11:0] next_shift = {shift_reg[10:0], IncomingBit};

    always @(posedge clk) begin
        if (rst) begin
            shift_reg    <= 12'd0;
            parallel_out <= 12'd0;
            bit_cnt      <= 4'd0;
            inst_ready   <= 1'b0;
        end else begin
            shift_reg <= next_shift;
            if (bit_cnt == 4'd11) begin
                parallel_out <= next_shift;
                bit_cnt      <= 4'd0;
                inst_ready   <= 1'b1;
            end else begin
                bit_cnt      <= bit_cnt + 4'd1;
                inst_ready   <= 1'b0;
            end
        end
    end
endmodule
