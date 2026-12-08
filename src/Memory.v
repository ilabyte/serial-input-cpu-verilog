`timescale 1ns / 1ps

module Memory (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] address,
    input  wire [7:0] data_in,
    input  wire       ce_n,      // Active-low Chip Enable
    input  wire       oe_n,      // Active-low Output Enable
    input  wire       we_n,      // Active-low Write Enable
    output wire [7:0] data_out
);
    // 256-byte 2D memory matrix (16 rows x 16 columns)
    reg [7:0] mem [0:15][0:15];
    integer r, c;

    wire [3:0] row = address[7:4];
    wire [3:0] col = address[3:0];

    // Asynchronous read when CE and OE are active (low)
    assign data_out = (!ce_n && !oe_n && we_n) ? mem[row][col] : 8'bz;

    // Synchronous write when CE and WE are active (low)
    always @(posedge clk) begin
        if (rst) begin
            for (r = 0; r < 16; r = r + 1)
                for (c = 0; c < 16; c = c + 1)
                    mem[r][c] <= 8'd0;
        end else if (!ce_n && !we_n) begin
            mem[row][col] <= data_in;
        end
    end
endmodule
