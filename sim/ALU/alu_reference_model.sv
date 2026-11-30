`timescale 1ns/ 1ps

//==================================================
//alu_reference_model.sv
//Reference model for alu of rv32i project
//==================================================

`ifndef ALU_REFERENCE_MODEL_SV
`define ALU_REFERENCE_MODEL_SV

class alu_reference_model;

//-------------------------------------------------------
//mailboxes
//-------------------------------------------------------
   mailbox #(alu_transaction) mon_mbx;
   mailbox #(alu_transaction) sb_exp_mbx; 

//-------------------------------------------------------
//statistics
//-------------------------------------------------------
   int unsigned txn_processed;

//-------------------------------------------------------
//constructor
//-------------------------------------------------------
   function new(mailbox #(alu_transaction) mon_mbx,
                mailbox #(alu_transaction) sb_exp_mbx);
       this.mon_mbx  = mon_mbx;
       this.sb_exp_mbx = sb_exp_mbx;
       txn_processed    = 0;
   endfunction : new

//-------------------------------------------------------
//run task
//-------------------------------------------------------
   task run();
       alu_transaction txn;
       $display("[RM] Started..."); 
       
       forever begin: run_loop
           mon_mbx.get(txn);
           
           //ALU mirror
           case(txn.alu_ctrl) 
              4'b0000 : txn.alu_result = txn.a + txn.b; 
              4'b0001 : txn.alu_result = txn.a - txn.b; 
              4'b0010 : txn.alu_result = txn.a & txn.b; 
              4'b0011 : txn.alu_result = txn.a | txn.b; 
              4'b0100 : txn.alu_result = txn.a ^ txn.b; 
              4'b0101 : txn.alu_result = txn.a << txn.b[4:0]; 
              4'b0110 : txn.alu_result = txn.a >> txn.b[4:0]; 
              4'b0111 : txn.alu_result = $signed(txn.a) >>> txn.b[4:0]; 
              4'b1000 : txn.alu_result = ($signed(txn.a) < $signed(txn.b)) ? 32'd1 : 32'd0; 
              4'b1001 : txn.alu_result = (txn.a < txn.b) ? 32'd1 : 32'd0; 
              default : txn.alu_result = 32'h0000_0000; 
           endcase
           #0;
           txn.zero = (txn.alu_result == 32'd0);
           
           txn_processed++;
           sb_exp_mbx.put(txn);
           $display("[RM] A: %0b, B: %0b, Ctrl: %0b | Result: %0b, Zero: %0b",
                    txn.a, txn.b, txn.alu_ctrl, txn.alu_result, txn.zero);
       end : run_loop
   endtask : run
   
endclass : alu_reference_model

`endif //ALU_REFERENCE_MODEL_SV
