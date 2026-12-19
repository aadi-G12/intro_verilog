module seq_det_tb ();
  reg nextbit_input;
  reg reset;
  reg q_expected;
  wire q;
  reg clk;
  integer vectornum, errors;
  reg [1:0] testvectors [99:0];

  seq_det dutt (.clk(clk), .reset(reset), .nextbit(nextbit_input), .smile(q));

  initial begin
    clk = 0;
    $dumpfile("seq_det.vcd");
    $dumpvars;
    reset = 1;
    #6
    reset = 0;
  end

  always begin
    #5 clk = ~clk;
  end

  initial begin
    $readmemb("seq_det.tv", testvectors);
    vectornum = 0; errors = 0;
  end

  always @ (posedge clk) begin
    {nextbit_input, q_expected} <= testvectors[vectornum];
  end

  always @ (negedge clk) begin
    if (~reset) begin
      if (q !== q_expected) begin
        $display ("Error: inputs = %b", {nextbit_input});
        $display (" outputs  = %b (%b expected)",
          q, q_expected);
        errors = errors + 1;
      end
    end
    vectornum = vectornum + 1;
    if (vectornum == 30) begin
      $display ("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule
