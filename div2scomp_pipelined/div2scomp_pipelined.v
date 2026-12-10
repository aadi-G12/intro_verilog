/* verilator lint_off GENUNNAMED */

module div2scomp_pipelined (
  input clk, reset,
  input [3:0] divd, divr,
  output [3:0] q, r,
  output div0, oor
);

  reg divd3reg [0:4];
  reg divr3reg [0:4];


  //input layer

  wire [3:0] divdIn, divrIn;
  assign divdIn = divd[3] ? ~divd + 4'b1 : divd;
  assign divrIn = divr[3] ? ~divr + 4'b1 : divr;

  genvar i;
  generate
    for (i = 0; i < 5; i = i+1) begin : gendiv3regs

      wire divd3reg_i, divr3reg_i;
      if (i==0) begin
        assign divd3reg_i = divd[3];
        assign divr3reg_i = divr[3];
      end else begin
        assign divd3reg_i = divd3reg[i-1];
        assign divr3reg_i = divr3reg[i-1];
      end

      always @ (posedge clk) begin
        if (reset) begin
          divd3reg[i] <= 1'b0;
          divr3reg[i] <= 1'b0;
        end else begin
          divd3reg[i] <= divd3reg_i;
          divr3reg[i] <= divr3reg_i; 
        end
      end
    end
  endgenerate

  //udiv core

  wire [3:0] qtemp, rtemp;
  wire [3:0] divrin_passnext;

  divu udiv (clk, reset, divdIn, divrIn, qtemp, rtemp, divrin_passnext);

  //output layer

  assign q = divd3reg[4] ^ divr3reg[4] ? ~qtemp + 4'b1 : qtemp;
  assign r = divd3reg[4] ? ~rtemp + 4'b1 : rtemp;

  assign div0 = (divrin_passnext == 4'b0);
  assign oor = ~(divd3reg[4] ^ divr3reg[4]) & qtemp[3]; 

endmodule
