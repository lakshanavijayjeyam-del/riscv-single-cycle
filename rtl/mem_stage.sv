// =============================================================
// MEM stage: data memory (lw reads, sw writes)
// =============================================================
module mem_stage (
    input  logic        clk,
    input  logic [31:0] address,      // alu_result
    input  logic [31:0] write_data,   // rd2
    input  logic        MemRead,
    input  logic        MemWrite,
    output logic [31:0] mem_data
);
    logic [31:0] dmem [0:255];        // 256 words

    initial for (int i = 0; i < 256; i++) dmem[i] = 32'b0;

    // write: at the clock edge, only for sw
    always_ff @(posedge clk) begin
        if (MemWrite) dmem[address[9:2]] <= write_data;
    end

    // read: combinational, only for lw
    assign mem_data = MemRead ? dmem[address[9:2]] : 32'b0;
endmodule
