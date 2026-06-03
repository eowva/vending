// Ver 1 - Module includes vending machine controller specifically. Written on EDAPlayground, and simulation results can be seen in conjunction with test bench.
`timescale 1ns / 1ps
module vending_machine_controller (
  input clk,
  input reset,
  input [2:0] coin,
  input [3:0] product,
  output reg [3:0] LED,
  output reg [3:0] dig0,
  output reg [3:0] dig1,
  output reg [3:0] dig2,
  output reg [3:0] dig3
);
  
  //accepts 5c, 10c, 25c inputs with 4 products available
  //each of these can be adjusted via the switches on the Basys3 board
  parameter nickel = 3'b001;
  parameter quarter = 3'b100;
  parameter dime = 3'b010;
  parameter prod1 = 4'b0001;
  parameter prod2 = 4'b0010;
  parameter prod3 = 4'b0100;
  parameter prod4 = 4'b1000;
  
  //according to spec, controller must have 8 states (0 - 35 cent input)
  reg[3:0] state, next_state;
  parameter curr_0 = 4'b0001;
  parameter curr_5 = 4'b0010;
  parameter curr_10 = 4'b0011;
  parameter curr_15 = 4'b0100;
  parameter curr_20 = 4'b0101;
  parameter curr_25 = 4'b0110;
  parameter curr_30 = 4'b0111;
  parameter curr_35 = 4'b1000;
  //states for change dispensed up to 20c (max input = 30c + 25c)
  parameter c_0 = 4'b1001;
  parameter c_5 = 4'b1010;
  parameter c_10 = 4'b1011;
  parameter c_15 = 4'b1100;
  parameter c_20 = 4'b1101;
  
  //next state logic
  always @(*) begin
    next_state = state;
    case(state)
      curr_0: begin
        if (coin == nickel) next_state = curr_5;
        else if(coin == dime) next_state = curr_10;
        else if (coin == quarter) next_state = curr_25;
      end
      curr_5: begin
        if (coin == nickel) next_state = curr_10;
        else if(coin == dime) next_state = curr_15;
        else if (coin == quarter) next_state = curr_30;
      end
      curr_10: begin
        if (coin == nickel) next_state = curr_15;
        else if(coin == dime) next_state = curr_20;
        else if (coin == quarter) next_state = curr_35;
      end 
      curr_15: begin
        if (coin == nickel) next_state = curr_20;
        else if (coin == dime) next_state = curr_25;
        else if (coin == quarter) next_state = curr_35;
        else if (product == prod1) next_state = c_0;
      end
      curr_20: begin
        if(coin == nickel) next_state = curr_25;
        else if (coin == dime) next_state = curr_30;
        else if (coin == quarter) next_state = curr_35;
        else if (product == prod1) next_state = c_5;
        else if (product == prod2) next_state = c_0;
      end
      curr_25: begin
        if (coin == nickel) next_state = curr_30;
        else if (coin == dime || coin == quarter) next_state = curr_35;
        else if (product == prod1) next_state = c_10;
        else if (product == prod2) next_state = c_5;
        else if (product == prod3) next_state = c_0;
      end
      curr_30: begin
        if (coin == nickel || coin == dime || coin == quarter) next_state = curr_35;
        else if (product == prod1) next_state = c_15;
        else if (product == prod2) next_state = c_10;
        else if (product == prod3) next_state = c_5;
        else if (product == prod4) next_state = c_0;
      end
      curr_35: begin
        if (product == prod1) next_state = c_20;
        else if (product == prod2) next_state = c_15;
        else if (product == prod3) next_state = c_10;
        else if (product == prod4) next_state = c_5;
      end
      	default: next_state = curr_0;
    endcase
  end
  
  //synchronous reset
  always @(posedge clk or posedge reset) begin
    if(reset)
      state <= 0;
    else
      state <= next_state;
  end
 
  //led outputs
  //finish this
  always @(*) begin
    //defaults
    dig0 = 0;
    dig1 = 0;
    dig2 = 0;
    dig3 = 0;
    //the two 7-seg displays on the right (dig1 and dig0) display the total amount entered while the two on the left (dig3 and dig2) display the cost of the selected product
    case(product)
      prod1: begin
        dig3 = 1;
        dig2 = 5;
      end
      prod2: begin
        dig3 = 2;
        dig2 = 0;
      end
      prod3: begin
        dig3 = 2;
        dig2 = 5;
      end
      prod4: begin
        dig3 = 3;
        dig2 = 0;
      end
  endcase

    //displays current amount entered, and lights up an LED on the Basys3 for 
    	// displays current amount entered, and lights up an LED on the Basys3 for selected product
  	case(state)
      curr_0: begin
          dig1 = 0;
          dig0 = 0;
      end
      curr_5: begin
          dig1 = 0;
          dig0 = 5;
      end
      curr_10: begin
          dig1 = 1;
          dig0 = 0;
      end
      curr_15: begin
          dig1 = 1;
          dig0 = 5;
         if (product == prod1) LED = 4'b0001;
      end
      curr_20: begin
          dig1 = 2;
          dig0 = 0;
        if      (product == prod1) LED = 4'b0001;
        else if (product == prod2) LED = 4'b0010;
      end
      curr_25: begin
          dig1 = 2;
          dig0 = 5;
        if      (product == prod1) LED = 4'b0001;
        else if (product == prod2) LED = 4'b0010;
        else if (product == prod3) LED = 4'b0100;
      end
      curr_30: begin
          dig1 = 3;
          dig0 = 0;
        if      (product == prod1) LED = 4'b0001;
        else if (product == prod2) LED = 4'b0010;
        else if (product == prod3) LED = 4'b0100;
        else if (product == prod4) LED = 4'b1000;
      end
      curr_35: begin
          dig1 = 3;
          dig0 = 5;
        if      (product == prod1) LED = 4'b0001;
        else if (product == prod2) LED = 4'b0010;
        else if (product == prod3) LED = 4'b0100;
        else if (product == prod4) LED = 4'b1000;
      end
      c_0: begin
          dig1 = 0;
          dig0 = 0;
          LED = 0;
      end
      c_5: begin
          dig1 = 0;
          dig0 = 5;
          LED = 0;
      end
      c_10: begin
          dig1 = 1;
          dig0 = 0;
          LED = 0;
      end
      c_15: begin
          dig1 = 1;
          dig0 = 5;
          LED = 0;
      end
      c_20: begin
          dig1 = 2;
          dig0 = 0;
          LED = 0;
      end
  endcase
  end 
endmodule
