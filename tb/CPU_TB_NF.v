`timescale 1ns / 1ps

module CPU_TB_NF;
    reg        clk;
    reg        rst;
    reg        IncomingBit;
    wire [7:0] result;
    wire [7:0] mem_out;

    reg [11:0] Insts [0:5];
    reg [11:0] Command;
    integer i, j;

    always #10 clk = ~clk;

    CPU uut (
        .clk         (clk),
        .rst         (rst),
        .IncomingBit (IncomingBit),
        .result      (result),
        .mem_out     (mem_out)
    );

    initial begin
        $dumpfile("cpu_sim.vcd");
        $dumpvars(0, CPU_TB_NF);

        Insts[0] = 12'b0111_1111_1001; // R[15] = 9
        Insts[1] = 12'b0110_0000_1111; // R[0]  = R[15]
        Insts[2] = 12'b0010_0000_1111; // MUL R[0], R[15]
        Insts[3] = 12'b1011_1101_1100; // Mem[220] = R[0]
        Insts[4] = 12'b0011_0000_0010; // R[0] = R[0] & R[2]
        Insts[5] = 12'b1010_1101_1100; // R[0] = Mem[220]

        clk         = 1'b0;
        rst         = 1'b1;
        IncomingBit = 1'b0;

        @(negedge clk);
        rst = 1'b0;

        for (i = 0; i < 6; i = i + 1) begin
            Command = Insts[i];
            for (j = 11; j >= 0; j = j - 1) begin
                IncomingBit = Command[j];
                @(negedge clk);
            end
        end

        repeat (3) @(negedge clk);
        $finish;
    end
endmodule
