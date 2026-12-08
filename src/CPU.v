`timescale 1ns / 1ps

module CPU (
    input  wire       clk,
    input  wire       rst,
    input  wire       IncomingBit,
    output wire [7:0] result,
    output wire [7:0] mem_out
);
    wire [11:0] instruction;
    wire        inst_ready;

    wire [3:0] opcode   = instruction[11:8];
    wire [3:0] operand1 = instruction[7:4];
    wire [3:0] operand2 = instruction[3:0];
    wire [7:0] mem_addr = instruction[7:0];

    wire [7:0] r0_to_mem;
    wire [7:0] mem_to_rf;

    // Active-low memory control signals decoded from opcode
    wire is_load  = inst_ready && (opcode == 4'b1010);
    wire is_store = inst_ready && (opcode == 4'b1011);

    wire ce_n = ~(is_load || is_store);
    wire oe_n = ~is_load;
    wire we_n = ~is_store;

    SerToPar ser_to_par (
        .clk          (clk),
        .rst          (rst),
        .IncomingBit  (IncomingBit),
        .parallel_out (instruction),
        .inst_ready   (inst_ready)
    );

    ALU alu_instance (
        .clk         (clk),
        .rst         (rst),
        .enable      (inst_ready),
        .opcode      (opcode),
        .operand1    (operand1),
        .operand2    (operand2),
        .mem_data_in (mem_to_rf),
        .r0_out      (r0_to_mem),
        .result      (result)
    );

    Memory memory_instance (
        .clk      (clk),
        .rst      (rst),
        .address  (mem_addr),
        .data_in  (r0_to_mem),
        .ce_n     (ce_n),
        .oe_n     (oe_n),
        .we_n     (we_n),
        .data_out (mem_to_rf)
    );

    assign mem_out = mem_to_rf;
endmodule
