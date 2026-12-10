/* verilator lint_off UNUSEDSIGNAL */

module div1iter_improved (
  input [3:0] prem, divrin,
  input divdbit,
  output [3:0] nextPrem, 
  output qbit
);

  wire [3:0] rem, sub;
  assign rem = {prem[2:0], divdbit};
  assign sub = rem - divrin;
  assign qbit = ~sub[3];
  assign nextPrem = sub[3] ? rem : sub;

endmodule
