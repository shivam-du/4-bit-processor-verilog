`timescale 1ns/1ps
module processor_4bit_tb;
    reg clk = 0;
    reg reset = 1;
    wire [3:0] pc, rd_data;
    wire halted;
    processor_4bit DUT(.clk(clk), .reset(reset), .pc(pc),
                       .rd_data(rd_data), .halted(halted));
    always #5 clk = ~clk;
    initial #500 $fatal(1, "Processor timeout");

    task check_state;
        input [3:0] expected_pc, expected_r0;
        input expected_halt;
        begin
            @(negedge clk);
            if ({pc,rd_data,halted} !== {expected_pc,expected_r0,expected_halt})
                $fatal(1, "Expected PC=%d R0=%d halt=%b, got %d %d %b",
                       expected_pc,expected_r0,expected_halt,pc,rd_data,halted);
        end
    endtask

    initial begin
        check_state(0,0,0);
        reset = 0;
        // All instructions in this ROM select R0 as destination.
        DUT.RF.registers[0] = 5;
        DUT.RF.registers[1] = 2;
        DUT.RF.registers[2] = 3;
        DUT.RF.registers[3] = 1;
        check_state(1,2,0);
        check_state(2,5,0);
        check_state(3,4,0);
        repeat (4) check_state(4,5,1);
        if ({DUT.RF.registers[1],DUT.RF.registers[2],DUT.RF.registers[3]} !== 12'h231)
            $fatal(1, "Source register modified");
        reset = 1;
        check_state(0,0,0);
        reset = 0;
        repeat (3) @(negedge clk);
        check_state(4,1,1);
        $display("PASS: program trace, halt stability, reset and cold start");
        $finish;
    end
endmodule
