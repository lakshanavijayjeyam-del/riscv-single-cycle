// =============================================================
// EX stage: ALUSrc mux + ALU control + ALU + branch adder + AND gate
// =============================================================
module ex_stage (
    input  logic [31:0] pc,
    input  logic [31:0] rd1,
    input  logic [31:0] rd2,
    input  logic [31:0] imm,
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    input  logic        ALUSrc,
    input  logic [1:0]  ALUOp,
    input  logic        Branch,
    output logic [31:0] alu_result,
    output logic        zero,
    output logic [31:0] branch_target,
    output logic        pc_src
);
    logic [31:0] alu_operand2;
    logic [3:0]  alu_control;

    // ---- ALUSrc mux: 0 -> rd2, 1 -> imm
    assign alu_operand2 = ALUSrc ? imm : rd2;

    // ---- ALU control: ALUOp + funct3/funct7 -> 4-bit operation
    //      0010 ADD, 0110 SUB, 0000 AND, 0001 OR, 0111 SLT
    always_comb begin
        case (ALUOp)
            2'b00: alu_control = 4'b0010;                 // lw / sw: add
            2'b01: alu_control = 4'b0110;                 // beq: subtract
            2'b10: begin                                  // R-type: check funct3, funct7
                case (funct3)
                    3'b000:  alu_control = (funct7[5]) ? 4'b0110 : 4'b0010; // sub : add
                    3'b111:  alu_control = 4'b0000;       // and
                    3'b110:  alu_control = 4'b0001;       // or
                    3'b010:  alu_control = 4'b0111;       // slt
                    default: alu_control = 4'b0010;
                endcase
            end
            2'b11: begin                                  // I-type: funct3 only (no subi)
                case (funct3)
                    3'b000:  alu_control = 4'b0010;       // addi
                    3'b111:  alu_control = 4'b0000;       // andi
                    3'b110:  alu_control = 4'b0001;       // ori
                    3'b010:  alu_control = 4'b0111;       // slti
                    default: alu_control = 4'b0010;
                endcase
            end
        endcase
    end

    // ---- ALU
    always_comb begin
        case (alu_control)
            4'b0010: alu_result = rd1 + alu_operand2;
            4'b0110: alu_result = rd1 - alu_operand2;
            4'b0000: alu_result = rd1 & alu_operand2;
            4'b0001: alu_result = rd1 | alu_operand2;
            4'b0111: alu_result = ($signed(rd1) < $signed(alu_operand2)) ? 32'd1 : 32'd0;
            default: alu_result = 32'b0;
        endcase
    end
    assign zero = (alu_result == 32'b0);

    // ---- Branch adder + AND gate
    assign branch_target = pc + imm;
    assign pc_src        = Branch & zero;
endmodule
