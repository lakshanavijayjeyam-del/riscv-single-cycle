// =============================================================
// Testbench: runs program.hex, prints each cycle, checks registers
// =============================================================
module tb_riscv_top;
    logic clk = 0, rst = 1;
    logic [31:0] pc, instr, alu_out;

    riscv_top dut (.clk(clk), .rst(rst), .pc(pc), .instr(instr), .alu_out(alu_out));

    always #5 clk = ~clk;                       // 10 ns clock

    // print every instruction as it executes
    always @(negedge clk) if (!rst)
        $display("pc=%3d  instr=%h  alu_out=%0d", pc, instr, $signed(alu_out));

    task check(input int r, input int exp);
        if (dut.u_id.registers[r] === exp) $display("PASS x%0d = %0d", r, exp);
        else $display("FAIL x%0d = %0d, expected %0d", r, dut.u_id.registers[r], exp);
    endtask

    initial begin
        #12 rst = 0;                            // release reset
        #120;                                   // 12 instructions = 12 cycles
        $display("---- register check ----");
        check(1, 5);   check(2, 10); check(3, 15); check(4, 5);
        check(5, 15);  check(6, 0);  check(7, 7);  check(8, 0);
        check(9, 15);  check(10, 1);
        $display("mem[0] = %0d (expected 15)", dut.u_mem.dmem[0]);
        $finish;
    end
endmodule
