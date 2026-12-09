module divu (
  input [3:0] divd, divr,
  output [3:0] q, r
);

  wire [3:0]  prems [0:2];

  genvar i;
  generate
    for (i = 0; i < 3; i = i+1) begin : gendivs
      div1iter divstep (
        .nextDividendBit(divd[3-i-1]),
        .rem( (i==0) ? {3'b0, divd[3]} : prems[i-1] ),
        .div(divr),
        .nextRem(prems[i]),
        .qbit(q[3-i])
      );
    end
  endgenerate

  //last stage, no shifting
  wire [3:0] sub;
  assign sub = prems[2] - divr;
  assign q[0] = ~sub[3];
  assign r = sub[3] ? prems[2] : sub;

endmodule
