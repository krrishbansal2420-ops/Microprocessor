`timescale 1ns / 1ps
`include "MIPS_32.v"

// ADD THREE NUMBERS 15,35 AND 70 STORED IN PROCESSOR REGISTERS
// * Assembly program *            * Machine code *
//  ADDI R1,R0,15    :    001010 00000 00001 0000000000001111
//  ADDI R2,R0,35    :    001010 00000 00010 0000000000100011
//  ADDI R3,R0,70    :    001010 00000 00011 0000000001000110
//  ADD  R4,R1,R2    :    000000 00001 00010 00100 00000 000000
//  ADD  R5,R4,R3    :    000000 00100 00011 00101 00000 000000
//  HLT              :    111111 00000 00000 00000 00000 000000
module test1_PROCESSOR;

reg clk1, clk2;
integer k;

MIPS_32 DUT (clk1, clk2);

initial 
  begin
    clk1 = 0;
    clk2 = 0;
    repeat (20)                   // Generating two - phase clock
      begin 
        #5 clk1 = 1; #5 clk2 = 0;
        #5 clk1 = 0; #5 clk2 = 1;
      end
  end
  
initial
  begin
    for (k=0; k<31; k=k+1)
      DUT.Reg[k] = k;
      
    DUT.Mem[0] = 32'h2801000f;    //  ADDI R1,R0,15
    DUT.Mem[1] = 32'h28020023;    //  ADDI R2,R0,35
    DUT.Mem[2] = 32'h28030046;    //  ADDI R3,R0,70
    DUT.Mem[3] = 32'h0ce77800;    //  OR   R7,R7,R7   ----> DUMMY instruction
    DUT.Mem[4] = 32'h0ce77800;    //  OR   R7,R7,R7   ----> DUMMY instruction
    DUT.Mem[5] = 32'h00222000;    //  ADD  R4,R1,R2
    DUT.Mem[6] = 32'h0ce77800;    //  OR   R7,R7,R7   ----> DUMMY instruction
    DUT.Mem[7] = 32'h00832800;    //  ADD  R5,R4,R3
    DUT.Mem[8] = 32'hfc000000;    //  HLT
    
    DUT.HALTED = 0;
    DUT.PC = 0;
    DUT.TAKEN_BRANCH = 0;
    
    #280
    for (k=0; k<6; k=k+1)
      $display ("R%1d - %2d", k, DUT.Reg[k]);
   end
   
initial 
  begin
    $dumpfile ("DUT.vcd");
    $dumpvars (0, test1_PROCESSOR);
    #300 $finish;
  end
  
endmodule
