// Testbench for vending_machine_controller.v -- simulation results viewable from EPWave on EDAPlayground or by running in Xilinx
`timescale 1ns / 1ps
module vending_machine_controller_tb ();
  reg clk, reset;
  reg [2:0] coin;
  reg [3:0] product;
  wire [3:0] LED, dig0, dig1, dig2, dig3;
  
  parameter period = 10;
  initial clk = 0;
  always #(period/2) clk = ~clk;
  
  vending_machine_controller uut(
    .clk(clk),
    .reset(reset),
    .coin(coin),
    .product(product),
    .LED(LED),
    .dig0(dig0),
    .dig1(dig1),
    .dig2(dig2),
    .dig3(dig3)
  );
  

  //test cases: nickel/dime/quarter inserted, prod1 selected
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0,uut);
   
    clk = 0;
    reset = 1;
    coin = 3'b000;
    product = 4'b0000;
    
    @(posedge clk); 
    @(posedge clk);
    reset = 0;
    
    @(posedge clk);
    coin = 3'b001;
    @(posedge clk);
    coin = 3'b000;
    
    @(posedge clk);
    coin = 3'b010;
    @(posedge clk);
    coin = 3'b000;
    
    @(posedge clk);
    product = 4'b0001;
    @(posedge clk);
    product = 4'b0000;
    
    @(posedge clk);
    reset = 1;
    @(posedge clk);
    reset = 0;
    
    $finish;
	end
endmodule