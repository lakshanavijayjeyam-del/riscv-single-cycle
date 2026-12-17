// =============================================================
// IF stage: PC register + PC+4 adder + PC mux + instruction memory
// =============================================================
module if_stage (
    input  logic        clk,
    input  logic        rst,
    input  logic        pc_src,          // from EX: Branch AND zero
    input  logic [31:0] branch_target,   // from EX: pc + imm
    output logic [31:0] pc,
    output logic [31:0] pc_plus4,
    output logic [31:0] instr
);
    logic [31:0] next_pc;                // internal signal
    logic [31:0] imem [0:255];           // 256 instructions

    // fill with NOPs (addi x0,x0,0), then load the program on top
    initial begin
        for (int i = 0; i < 256; i++) imem[i] = 32'h00000013;
        $readmemh("program.hex", imem);
    end

    // PC register: the only clocked block in IF
    always_ff @(posedge clk or posedge rst) begin
        if (rst) pc <= 32'b0;
        else     pc <= next_pc;
    end

    // Adder: next sequential instruction
    assign pc_plus4 = pc + 32'd4;

    // Mux: 0 -> pc+4, 1 -> branch target
    assign next_pc  = pc_src ? branch_target : pc_plus4;

    // Instruction memory: byte address -> word index
    assign instr    = imem[pc[9:2]];
endmodule
