// =============================================================
// WB stage: MemtoReg mux
// =============================================================
module wb_stage (
    input  logic [31:0] alu_result,
    input  logic [31:0] mem_data,
    input  logic        MemtoReg,
    output logic [31:0] wb_data       // back to ID (register file)
);
    // 0 -> ALU result, 1 -> memory data
    assign wb_data = MemtoReg ? mem_data : alu_result;
endmodule
