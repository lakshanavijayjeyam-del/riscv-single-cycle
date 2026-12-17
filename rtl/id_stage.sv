// =============================================================
// ID stage: register file + control unit + immediate generator
// =============================================================
module id_stage (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic [31:0] wb_data,        // from WB
    output logic [31:0] rd1,
    output logic [31:0] rd2,
    output logic [31:0] imm,
    output logic [2:0]  funct3,
    output logic [6:0]  funct7,
    // control signals
    output logic        RegWrite,
    output logic        ALUSrc,
    output logic        MemRead,
    output logic        MemWrite,
    output logic        MemtoReg,
    output logic        Branch,
    output logic [1:0]  ALUOp
);
    // ---- 1. Split the instruction into fields (just wires)
    logic [6:0] opcode;
    logic [4:0] rs1, rs2, rd;
    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    // ---- 2. Register file: 32 x 32-bit, x0 always 0
    logic [31:0] registers [0:31];

    // read: combinational
    assign rd1 = (rs1 == 5'd0) ? 32'b0 : registers[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'b0 : registers[rs2];

    // write: at the clock edge, only if RegWrite and rd != x0
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < 32; i++) registers[i] <= 32'b0;
        end else if (RegWrite && rd != 5'd0) begin
            registers[rd] <= wb_data;
        end
    end

    // ---- 3. Control unit: opcode -> control signals
    always_comb begin
        // defaults = do nothing
        RegWrite = 0; ALUSrc = 0; MemRead = 0; MemWrite = 0;
        MemtoReg = 0; Branch = 0; ALUOp = 2'b00;
        case (opcode)
            7'b0110011: begin               // R-type: add, sub, and, or, slt
                RegWrite = 1; ALUOp = 2'b10;
            end
            7'b0010011: begin               // I-type ALU: addi, andi, ori, slti
                RegWrite = 1; ALUSrc = 1; ALUOp = 2'b11;
            end
            7'b0000011: begin               // lw
                RegWrite = 1; ALUSrc = 1; MemRead = 1; MemtoReg = 1; ALUOp = 2'b00;
            end
            7'b0100011: begin               // sw
                ALUSrc = 1; MemWrite = 1; ALUOp = 2'b00;
            end
            7'b1100011: begin               // beq
                Branch = 1; ALUOp = 2'b01;
            end
            default: ;                      // unknown: all zero
        endcase
    end

    // ---- 4. Immediate generator: rebuild + sign-extend
    always_comb begin
        case (opcode)
            7'b0010011,
            7'b0000011: imm = {{20{instr[31]}}, instr[31:20]};                  // I
            7'b0100011: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};     // S
            7'b1100011: imm = {{19{instr[31]}}, instr[31], instr[7],
                               instr[30:25], instr[11:8], 1'b0};                // B
            default:    imm = 32'b0;
        endcase
    end
endmodule
