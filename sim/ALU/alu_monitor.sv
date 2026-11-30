`timescale 1ns / 1ps

//============================================================
//alu_monitor.sv
//Monitor class for alu of the RV32I
//============================================================
`ifndef ALU_MONITOR_SV
`define ALU_MONITOR_SV
`include "alu_transaction.sv"

class alu_monitor;

//-------------------------------------------------------
//virtual interface handle (monitor modport)
//-------------------------------------------------------
    virtual alu_if.MON vif;

//-------------------------------------------------------
//mailboxes to scoreboard and reference model
//-------------------------------------------------------
    mailbox #(alu_transaction) mon_mbx;

//-------------------------------------------------------
//statistics
//-------------------------------------------------------
    int unsigned observed_count;

//-------------------------------------------------------
//coverage sampling variables
//-------------------------------------------------------
    logic [31:0] cov_a;
    logic [31:0] cov_b;
    logic [3:0] cov_ctrl;

//-------------------------------------------------------
//functional coverage group
//-------------------------------------------------------
    covergroup monitor_cg;

        //-- Input A Coverage --
        //Are all 2**32 values exercised?
        cp_A: coverpoint cov_a {
            bins A_zero        = {32'd0};  //LOW
            bins A_low         = {[1 : 1023]};  //1 ? 1023
            bins A_mid         = {[1024 : (2**32)-1025]};  //1024 ? 4,294,966,271
            bins A_high        = {[(2**32)-1024 : (2**32)-1]};  //4,294,966,272 ? 4,294,967,295
            bins A_max         = {2**32};  //HIGH
        }
        
        //-- Input B Coverage --
        //Are all 2**32 values exercised?
        cp_B: coverpoint cov_b {
            bins B_zero        = {32'd0};   //LOW
            bins B_low         = {[1 : 1023]};  //1 ? 1023
            bins B_mid         = {[1024 : (2**32)-1025]};  //1024 ? 4,294,966,271
            bins B_high        = {[(2**32)-1024 : (2**32)-1]};  //4,294,966,272 ? 4,294,967,295
            bins B_max         = {2**32};  //HIGH
        }

        //-- Control Coverage --
        //All valid alu_ctrl coverage
        cp_Ctrl: coverpoint cov_ctrl {
            bins ctrl_add  = {4'b0000};
            bins ctrl_sub  = {4'b0001};
            bins ctrl_and  = {4'b0010};
            bins ctrl_or   = {4'b0011};
            bins ctrl_xor  = {4'b0100};
            bins ctrl_sll  = {4'b0101};
            bins ctrl_srl  = {4'b0110};
            bins ctrl_sra  = {4'b0111};
            bins ctrl_slt  = {4'b1000};
            bins ctrl_sltu = {4'b1001};
        }


        //-- Control Boundary Coverage --
        //explicit bins for boundary control only
        cp_ctrl_boundary: coverpoint cov_ctrl {
            bins boundary[] = {4'b0000, 4'b1001};
            bins non_boundary = default;
        }

        //-- Cross: Control x Input_A x Input_B --
        //ensures every input value is tested for varied control
        cx_ctrl_x_a_x_b: cross cp_ctrl, cp_a, cp_b;


    endgroup : monitor_cg

//-------------------------------------------------------
//constructor
//-------------------------------------------------------
    function new(virtual alu_if.MON vif,
                 mailbox #(alu_transaction) mon_mbx);
        this.vif            = vif;
        this.mon_mbx      = mon_mbx;
        this.observed_count = 0;
        monitor_cg       = new();   //instantiate covergroup
    endfunction

//-------------------------------------------------------
//run task
//-------------------------------------------------------
    task run();
        alu_transaction txn;
        $display("[WR-MON] Started");
        forever begin
           #5;

           txn.a          = vif.MON.a;
           txn.b          = vif.MON.b;
           txn.alu_ctrl   = vif.MON.alu_ctrl;
           txn.zero       = vif.MON.zero;
           txn.alu_result = vif.MON.alu_result;

           observed_count++;
           txn.print("[MON]");

           //-- Update coverage variables and sample --
           cov_a    = txn.a;
           cov_b    = txn.b;
           cov_ctrl = txn.alu_ctrl;
           monitor_cg.sample();

           //broadcast to scoreboard and reference model
           mon_mbx.put(txn.clone()); 
        end
    endtask

//-------------------------------------------------------
//report coverage at end of simulation
//-------------------------------------------------------
    function void report();
        $display("[MON] Observed Counts : %0d", observed_count);
        $display("[MON] Functional coverage: %.2f%%",
                 monitor_cg.get_coverage());
    endfunction

endclass : alu_monitor

`endif // ALU_MONITOR_SV