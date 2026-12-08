`timescale 1ns / 1ps

module ALU (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,       // Execute only when a full 12-bit instruction is ready
    input  wire [3:0] opcode,
    input  wire [3:0] operand1,
    input  wire [3:0] operand2,
    input  wire [7:0] mem_data_in,  // Data loaded from Memory into R[0]
    output wire [7:0] r0_out,       // Value of R[0] sent to Memory for STORE
    output reg  [7:0] result
);
    reg [7:0] regfile [0:15];
    integer k;

    wire [15:0] mul_res = regfile[operand1] * regfile[operand2];

    assign r0_out = regfile[0];

    always @(posedge clk) begin
        if (rst) begin
            for (k = 0; k < 16; k = k + 1)
                regfile[k] <= 8'd0;
            result <= 8'd0;
        end else if (enable) begin
            case (opcode)
                4'b0000: begin // ADD
                    regfile[operand1] <= regfile[operand1] + regfile[operand2];
                    result            <= regfile[operand1] + regfile[operand2];
                end
                4'b0001: begin // SUB
                    regfile[operand1] <= regfile[operand1] - regfile[operand2];
                    result            <= regfile[operand1] - regfile[operand2];
                end
                4'b0010: begin // MUL (LSB -> R[1], MSB -> R[2])
                    regfile[1] <= mul_res[7:0];
                    regfile[2] <= mul_res[15:8];
                    result     <= mul_res[7:0];
                end
                4'b0011: begin // AND
                    regfile[operand1] <= regfile[operand1] & regfile[operand2];
                    result            <= regfile[operand1] & regfile[operand2];
                end
                4'b0100: begin // OR
                    regfile[operand1] <= regfile[operand1] | regfile[operand2];
                    result            <= regfile[operand1] | regfile[operand2];
                end
                4'b0101: begin // XOR
                    regfile[operand1] <= regfile[operand1] ^ regfile[operand2];
                    result            <= regfile[operand1] ^ regfile[operand2];
                end
                4'b0110: begin // MOV R[op1] <- R[op2]
                    regfile[operand1] <= regfile[operand2];
                    result            <= regfile[operand2];
                end
                4'b0111: begin // MOVI R[op1] <- immediate (op2)
                    regfile[operand1] <= {4'b0000, operand2};
                    result            <= {4'b0000, operand2};
                end
                4'b1000: begin // SHL
                    regfile[operand1] <= regfile[operand1] << regfile[operand2];
                    result            <= regfile[operand1] << regfile[operand2];
                end
                4'b1001: begin // SHR
                    regfile[operand1] <= regfile[operand1] >> regfile[operand2];
                    result            <= regfile[operand1] >> regfile[operand2];
                end
                4'b1010: begin // LOAD R[0] <- Mem[addr]
                    regfile[0] <= mem_data_in;
                    result     <= mem_data_in;
                end
                4'b1011: begin // STORE Mem[addr] <- R[0]
                    result <= regfile[0];
                end
                default: begin
                    result <= result;
                end
            endcase
        end
    end
endmodule
