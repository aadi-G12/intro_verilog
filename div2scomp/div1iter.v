module div1iter (
  input nextDividendBit,
  input [3:0] rem, div,
  output [3:0] nextRem,
  output qbit
);

  wire [3:0] sub;
  assign sub = rem - div;
  assign qbit = ~sub[3];
  
  assign nextRem = sub[3] ? {rem[2:0], nextDividendBit} : {sub[2:0], nextDividendBit};

endmodule
