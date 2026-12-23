`timescale 1ns/1ps

module async_fifo #(
  parameter WIDTH = 8
) (
  input wen, ren, rclk, wclk, wrst, rrst,
  input [WIDTH-1:0] data_in,
  output full, empty,
  output [WIDTH-1:0] data_out
);

  reg [WIDTH-1:0] memory [7:0];

  //Read side

  reg [3:0] rb; //read pointer binary 
  reg [3:0] rg; //gray (REGISTERED AT BOTTOM OF MODULE)
  wire [3:0] rnext; //next read pointer

  //advance pointer
  assign rnext = rb + {3'b0, ren & ~empty};
  always @ (posedge rclk or posedge rrst) begin
    if (rrst)
      rb <= 4'b0;
    else
      rb <= rnext;
  end

  //assign rg = rb ^ (rb >> 1);

  assign data_out = memory[rb[2:0]];

  //Write side

  reg [3:0] wb; //write pointer binary
  reg [3:0] wg; //gray (REGISTERED AT BOTTOM OF MODULE)
  wire [3:0] wnext; //next write pointer

  //advance pointer

  assign wnext = wb + {3'b0, wen & ~full};
  always @ (posedge wclk or posedge wrst) begin
    if (wrst)
      wb <= 4'b0;
    else begin 
      wb <= wnext;
      if (wen & ~full)
        memory[wb[2:0]] <= data_in;
    end
  end

  // assign wg = wb ^ (wb >> 1);

  //Domain crossing  

  //pointer flops
  reg [3:0] rp [1:0];
  reg [3:0] wp [1:0];

  //read pointer -> write side 
  always @ (posedge wclk or posedge wrst) begin
    if (wrst)
      rp <= {4'b0, 4'b0};
    else begin
      rp[1] <= rp[0];
      rp[0] <= rg;
    end
  end

  //write pointer -> read side
  always @ (posedge rclk or posedge rrst) begin
    if (rrst)
      wp <= {4'b0, 4'b0};
    else begin
      wp[1] <= wp[0];
      wp[0] <= wg;
    end
  end

  //Computing flags
  //and also registering write/read gray bc XOR has combo delay, other clock may sample before settle

  reg fullreg, emptyreg;
  wire [3:0] wnextg, rnextg;
  assign wnextg = wnext ^ (wnext >> 1);
  assign rnextg = rnext ^ (rnext >> 1);

  always @ (posedge rclk or posedge rrst) begin
    if (rrst) begin
      emptyreg <= 1'b1;
      rg <= 4'b0;
    end else begin
      emptyreg <= rnextg == wp[1];
      rg <= rnextg;
    end
  end

  always @ (posedge wclk or posedge wrst) begin
    if (wrst) begin
      fullreg <= 1'b0;
      wg <= 4'b0;
    end else begin
      fullreg <= ((&(rp[1][3:2] ^ wnextg[3:2])) & (rp[1][1:0] == wnextg[1:0]));
      wg <= wnextg;
    end
  end

  assign full = fullreg;
  assign empty = emptyreg;

endmodule
