// =============================================================
// Top: wires only, no logic. Connects IF -> ID -> EX -> MEM -> WB
// =============================================================
module riscv_top (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] pc,          // debug
    output logic [31:0] instr,       // debug
    output logic [31:0] alu_out      // debug
);
    // IF outputs
    logic [31:0] pc_plus4;
    // ID outputs
    logic [31:0] rd1, rd2, imm;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic        RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch;
    logic [1:0]  ALUOp;
    // EX outputs
    logic [31:0] alu_result, branch_target;
    logic        zero, pc_src;
    // MEM outputs
    logic [31:0] mem_data;
    // WB outputs
    logic [31:0] wb_data;

    if_stage u_if (
        .clk(clk), .rst(rst),
        .pc_src(pc_src), .branch_target(branch_target),          // from EX (backward)
        .pc(pc), .pc_plus4(pc_plus4), .instr(instr)
    );

    id_stage u_id (
        .clk(clk), .rst(rst),
        .instr(instr), .wb_data(wb_data),                        // from WB (backward)
        .rd1(rd1), .rd2(rd2), .imm(imm),
        .funct3(funct3), .funct7(funct7),
        .RegWrite(RegWrite), .ALUSrc(ALUSrc), .MemRead(MemRead),
        .MemWrite(MemWrite), .MemtoReg(MemtoReg), .Branch(Branch), .ALUOp(ALUOp)
    );

    ex_stage u_ex (
        .pc(pc), .rd1(rd1), .rd2(rd2), .imm(imm),
        .funct3(funct3), .funct7(funct7),
        .ALUSrc(ALUSrc), .ALUOp(ALUOp), .Branch(Branch),
        .alu_result(alu_result), .zero(zero),
        .branch_target(branch_target), .pc_src(pc_src)
    );

    mem_stage u_mem (
        .clk(clk),
        .address(alu_result), .write_data(rd2),
        .MemRead(MemRead), .MemWrite(MemWrite),
        .mem_data(mem_data)
    );

    wb_stage u_wb (
        .alu_result(alu_result), .mem_data(mem_data),
        .MemtoReg(MemtoReg), .wb_data(wb_data)
    );

    assign alu_out = alu_result;
endmodule
