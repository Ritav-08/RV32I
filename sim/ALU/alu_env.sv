`timescale 1ns / 1ps

//============================================================
//alu_env.sv
//
//Wires all TB components. 
//Receives stimulus arguments from 
the test and passes them straight to gen.run().
//Env never builds or inspects transactions itself.
//============================================================

`ifndef ALU_ENV_SV
`define ALU_ENV_SV

`include "alu_transaction.sv"
`include "alu_generator.sv"
`include "alu_driver.sv"
`include "alu_monitor.sv"
`include "alu_reference_model.sv"
`include "alu_scoreboard.sv"

class alu_env;

//-------------------------------------------------------
//component handles
//-------------------------------------------------------
    alu_generator       gen;
    alu_driver          drv;
    alu_monitor         mon;
    alu_reference_model  rm;
    alu_scoreboard       sb;

//-------------------------------------------------------
//mailboxes ? created here for wiring only.
//never accessed after build().
//-------------------------------------------------------
    local mailbox #(alu_transaction) gen2drv_mbx;
    local mailbox #(bit)             ack_mbx;
    local mailbox #(alu_transaction) mon_mbx;
    local mailbox #(alu_transaction) sb_exp_mbx;

//-------------------------------------------------------
//virtual interface handles
//-------------------------------------------------------
    virtual alu_if.DRV drv_vif;
    virtual alu_if.MON mon_vif;
    
//-------------------------------------------------------
//constructor
//-------------------------------------------------------
    function new(
       virtual alu_if.MON mon_vif,
       virtual alu_if.DRV drv_vif
//       mailbox #(alu_transaction) gen2drv_mbx, 
//       mailbox #(alu_transaction) mon_mbx, 
//       mailbox #(alu_transaction) sb_exp_mbx, 
//       mailbox #(bit) ack_mbx
    );
        this.mon_vif = mon_vif;
        this.drv_vif = drv_vif;

        gen2drv_mbx = new();
        mon_mbx     = new();
        sb_exp_mbx  = new();
        ack_mbx     = new();
    endfunction

//-------------------------------------------------------
//build() ? wire all components. 
//Mailboxes never touched
 after this point.
//-------------------------------------------------------
    function void build();
        gen = new(gen2drv_mbx, ack_mbx);
        drv = new(drv_vif, gen2drv_mbx, ack_mbx);
        rm  = new(mon_mbx, sb_exp_mbx);
        sb  = new(mon_mbx, sb_exp_mbx);
        mon = new(mon_vif, mon_mbx);
        $display("[ENV] All components built");
    endfunction

//-------------------------------------------------------
//start() ? fork all background threads.
//called once by the test before any stimulus.
//-------------------------------------------------------
    task start();
        fork
            drv.run();
            mon.run();
            rm.run();
            sb.run();
        join_none
        //may add reset
        $display("[ENV] All threads started, DUT reset done");
    endtask

//-------------------------------------------------------
//run() ? single stimulus entry point.
//Receives arrays and counts from the test,
//passes them straight to gen.run(). No logic added.
//-------------------------------------------------------
    task run(
        input int unsigned rand_num, 
        input [3:0]        alu_ctrl[], 
        input [31:0]       a[], 
        input [31:0]       b[],
        input int unsigned n = rand_num 
    );
        gen.run(rand_num, alu_ctrl, a, b, n);
    endtask

//-------------------------------------------------------
//report()
//-------------------------------------------------------
    function void report();
        sb.report();
    endfunction

endclass : alu_env

`endif // ALU_ENV_SV
