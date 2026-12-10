/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHTRUNC */

module div2scomp_pipelined_tb ();
  reg clk, reset;
  reg [3:0] divd, divr;
  wire [3:0] q, r;
  wire div0, oor; 
  integer errors, i, j;

  div2scomp_pipelined dutt (clk, reset, divd, divr, q, r, div0, oor);

  initial begin
    $dumpfile("div2scomp_pipelined.vcd");
    $dumpvars;
    clk = 0;
  end

  always begin
    #5 clk = ~clk;
  end


  reg [19:0] divdreg;
  reg [19:0] divrreg;


  //storing input history

  always @ (posedge clk) begin

    if (reset) begin
      divdreg <= 20'b0;
      divrreg <= 20'b0;
    end else begin
      divdreg <= {divd, divdreg[19:4]};
      divrreg <= {divr, divrreg[19:4]};
    end

  end

  //checker 

  always @ (posedge clk) begin

    if (!reset) begin

      if (divrreg[3:0] == 0) begin
        if (div0 == 0) begin
          errors = errors + 1;
          $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divdreg[3:0]), $signed(divrreg[3:0]), $signed(divdreg[3:0]) / $signed(divrreg[3:0]), $signed(divdreg[3:0]) % $signed(divrreg[3:0]), q, r, divrreg[3:0]==0, div0,  divdreg[3:0] == 4'b1000 && divrreg[3:0] == 4'b1111, oor); 
        end
      end else if (divdreg[3:0] == 4'b1000 && divrreg[3:0] == 4'b1111) begin
        if (oor == 0) begin
          errors = errors + 1;
          $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divdreg[3:0]), $signed(divrreg[3:0]), $signed(divdreg[3:0]) / $signed(divrreg[3:0]), $signed(divdreg[3:0]) % $signed(divrreg[3:0]), q, r, divrreg[3:0]==0, div0,  divdreg[3:0] == 4'b1000 && divrreg[3:0] == 4'b1111, oor); 
        end
      end else if (($signed(q) != $signed(divdreg[3:0] ) / $signed(divrreg[3:0] ) || $signed(r) != $signed(divdreg[3:0] ) % $signed(divrreg[3:0] )) || div0 == 1 || oor == 1) begin 
        errors = errors + 1;
        $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divdreg[3:0]), $signed(divrreg[3:0]), $signed(divdreg[3:0]) / $signed(divrreg[3:0]), $signed(divdreg[3:0]) % $signed(divrreg[3:0]), q, r, divrreg[3:0]==0, div0,  divdreg[3:0] == 4'b1000 && divrreg[3:0] == 4'b1111, oor); 
      end

    end

  end


  initial begin

    reset = 1; errors = 0; divd = 0; divr = 0;
    #10;
    reset = 0;

    for (i = 0; i < 16; i = i + 1) begin
      divd = i;
      for (j = 0; j < 16; j = j + 1) begin
        divr = j;
        #10;
      end //j
    end //i

    #50;

    $display ("Tests completed with %d errors", errors);
    $finish;
  end

endmodule 
