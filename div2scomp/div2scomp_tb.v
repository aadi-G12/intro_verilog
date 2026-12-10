/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHTRUNC */

module div2scomp_tb ();
  reg [3:0] divd, divr;
  wire [3:0] q, r;
  wire div0, oor; 
  integer errors, i, j;

  div2scomp dutt (divd, divr, q, r, div0, oor);

  initial begin
    $dumpfile("div2scomp.vcd");
    $dumpvars;
  end

  initial begin
    errors = 0;
    for (i = 0; i < 16; i = i + 1) begin
      divd = i;
      for (j = 0; j < 16; j = j + 1) begin
        divr = j;

        #5;

        if (divr == 0) begin
          if (div0 == 0) begin
            errors = errors + 1;
            $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divd), $signed(divr), $signed(divd) / $signed(divr), $signed(divd) % $signed(divr), q, r, divr==0, div0,  divd == 4'b1000 && divr == 4'b1111, oor); 
          end
        end else if (divd == 4'b1000 && divr == 4'b1111) begin
          if (oor == 0) begin
            errors = errors + 1;
            $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divd), $signed(divr), $signed(divd) / $signed(divr), $signed(divd) % $signed(divr), q, r, divr==0, div0,  divd == 4'b1000 && divr == 4'b1111, oor); 

          end
        end else if (($signed(q) != $signed(divd) / $signed(divr) || $signed(r) != $signed(divd) % $signed(divr)) || div0 == 1 || oor == 1) begin 
          errors = errors + 1;
          $display ("%d, %d, %d, %d, %d, %d, %b, %b, %b, %b", $signed(divd), $signed(divr), $signed(divd) / $signed(divr), $signed(divd) % $signed(divr), q, r, divr==0, div0,  divd == 4'b1000 && divr == 4'b1111, oor); 

        end

      end
    end

    $display ("Tests completed with %d errors", errors);
    $finish;
  end

endmodule 
