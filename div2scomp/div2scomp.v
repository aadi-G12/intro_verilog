module div2scomp (
  input [3:0] divd, divr,
  output [3:0] q, r,
  output div0, oor
);

  wire [3:0] divdIn, divrIn;
  assign divdIn = divd[3] ? ~divd + 4'b1 : divd;
  assign divrIn = divr[3] ? ~divr + 4'b1 : divr;

  wire [3:0] qtemp, rtemp;

  divu udiv (divdIn, divrIn, qtemp, rtemp);

  assign q = divd[3] ^ divr[3] ? ~qtemp + 4'b1 : qtemp;
  assign r = divd[3] ? ~rtemp + 4'b1 : rtemp;
  
  assign div0 = (divr == 4'b0);
  assign oor = ~(divd[3] ^ divr[3]) & q[3]; 

endmodule
