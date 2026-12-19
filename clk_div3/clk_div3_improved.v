module clk_div3 (
  input clk, reset,
  output clk3
);

  reg [1:0] count3;
  reg negflop;
  reg posflop;

  always @ (posedge clk) begin
    if (reset | count3 == 2'd2)
      count3 <= 0;
    else
      count3 <= count3 + 1; 
  end

  always @ (posedge clk) begin
    if (reset | count3 == 2'd2)
      posflop <= 1;
    else
      posflop <= 0;
  end

  always @ (negedge clk) begin
    negflop <= posflop;
  end

  assign clk3 = posflop | negflop;

endmodule
