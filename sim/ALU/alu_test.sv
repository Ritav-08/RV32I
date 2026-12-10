`timescale 1ns / 1ps

//============================================================
//alu_base_test
//============================================================
`ifndef ALU_TEST_SV
`define ALU_TEST_SV

`include "alu_env.sv"

class alu_base_test;
//-------------------------------------------------------
//virtual interfaces
//-------------------------------------------------------
    virtual alu_if.DRV drv_vif;
    virtual alu_if.MON mon_vif;
    
//-------------------------------------------------------
//environment instantiation
//-------------------------------------------------------
    alu_env env;

//-------------------------------------------------------
//statistics array
//-------------------------------------------------------
    logic [6:0] empty_addrs[];
    logic [7:0] empty_datas[];

//-------------------------------------------------------
//constructor
//-------------------------------------------------------
    function new(virtual alu_if.DRV drv_vif,
                 virtual alu_if.MON mon_vif);
        this.drv_vif = drv_vif;
        this.mon_vif = mon_vif;
        empty_addrs  = new[0];
        empty_datas  = new[0];
    endfunction : new

//-------------------------------------------------------
//environment build task
//-------------------------------------------------------
    virtual function void build_env();
        env = new(mon_vif, drv_vif);
        env.build();
    endfunction

//-------------------------------------------------------
//body task
//-------------------------------------------------------
    virtual task body();
        $fatal(1, "[TEST] base body() called directly - override in child");
    endtask

//-------------------------------------------------------
//drain task
//-------------------------------------------------------
    task drain(input int unsigned cycles = 30);
        repeat (cycles) begin 
           #5; 
        end
        env.report();
    endtask

//-------------------------------------------------------
//run task
//-------------------------------------------------------
    task run();
        build_env();
        env.start();
        body();
        drain();
    endtask

//-------------------------------------------------------
//functional tasks to be used in the body
//-------------------------------------------------------
    task stimulus(
        input int unsigned rand_num, 
        input [3:0]        alu_ctrl[], 
        input [31:0]       a[], 
        input [31:0]       b[], 
        input int unsigned n = rand_num 
    );
        env.run(rand_num, alu_ctrl, a, b, n);
    endtask

endclass : alu_base_test

`endif //ALU_TEST_SV
