`timescale 1ns/ 1ps

//==================================================
//alu_scoreboard.sv
//Scoreboard for alu of rv32i project
//==================================================

`ifndef ALU_SCOREBOARD_SV
`define ALU_SCOREBOARD_SV
`include "alu_transaction.sv"

class alu_scoreboard;

//-------------------------------------------------------
//mailboxes
//-------------------------------------------------------
    mailbox #(alu_transaction) sb_exp_mbx;
    mailbox #(alu_transaction) mon_mbx;
    
//-------------------------------------------------------
//statistics variables
//-------------------------------------------------------
    int unsigned pass_count;
    int unsigned fail_count;
//    int unsigned check_count;

//-------------------------------------------------------
//constructor
//-------------------------------------------------------
    function new(mailbox #(alu_transaction) mon_mbx,
                 mailbox #(alu_transaction) sb_exp_mbx);
        this.mon_mbx  = mon_mbx;
        this.sb_exp_mbx = sb_exp_mbx;
        pass_count = 0;
        fail_count = 0;
//        check_count  = 0;
    endfunction

//-------------------------------------------------------
//run task
//-------------------------------------------------------
    task run();
        alu_transaction actual, expected;
        $display("[SB] Checker task started");
        forever begin
            mon_mbx.get(actual);
            sb_exp_mbx.get(expected);
            check(actual, expected);
//            check_count++;
        end
    endtask

//-------------------------------------------------------
//check task
//-------------------------------------------------------
    function void check(alu_transaction actual, alu_transaction expected);
        bit zero_match  = (actual.zero  === expected.zero);
        bit result_match  = (actual.alu_result === expected.alu_result);

        if (zero_match && result_match) begin
            pass_count++;
            $display("[SB] PASS | ACTUAL Zero=%b, Result: %0b | EXPECTED Zero: %0b, Result: %0b",
                     actual.zero, actual.alu_result, expected.zero, expected.alu_result);
        end 
        else begin
            fail_count++;
            $error("[SB] FAIL | ACTUAL Zero=%b, Result: %0b | EXPECTED Zero: %0b, Result: %0b",
                     actual.zero, actual.alu_result, expected.zero, expected.alu_result);
        end
    endfunction

//-------------------------------------------------------
//report task
//-------------------------------------------------------
    function void report();
        $display("");
        $display("======================================================");
        $display("  SCOREBOARD SUMMARY");
        $display("======================================================");
//        $display("  Checks observed : %0d", check_count);
        $display("  Checks Observed : %0d", pass_count + fail_count);
        $display("  PASS            : %0d", pass_count);
        $display("  FAIL            : %0d", fail_count);
        if (fail_count == 0)
            $display("  RESULT: *** ALL TESTS PASSED ***");
        else
            $display("  RESULT: *** %0d TEST(S) FAILED ***", fail_count);
        $display("======================================================");
        $display("");
    endfunction

endclass : alu_scoreboard

`endif // ALU_SCOREBOARD_SV