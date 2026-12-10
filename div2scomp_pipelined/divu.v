/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off GENUNNAMED */

module divu (
  input clk, reset,
  input [3:0] divdin, divrin,
  output [3:0] qtemp, rtemp, divrin_passnext
);

  reg [3:0] divrin_regs [0:4];
  reg [3:0] divq_regs [0:4];
  reg [3:0] prem_regs [1:4];
  wire [3:0] prems [0:3];
  wire [3:0] q;

  genvar i;
  generate
    for (i = 0; i < 4; i = i+1) begin : gendivs

      wire [3:0] prem_in;
      if (i==0) begin
        assign prem_in = 4'b0;
      end else begin
        assign prem_in = prem_regs[i];
      end

      div1iter_improved divstep (
        .prem(prem_in),
        .divrin(divrin_regs[i]),
        .divdbit(divq_regs[i][3]),
        .nextPrem(prems[i]),
        .qbit(q[3-i])
      );
    end

    for (i = 0; i < 5; i = i+1) begin : gendivrin_regs

      wire [3:0] divrin_i;
      if (i==0) begin
        assign divrin_i = divrin;
      end else begin
        assign divrin_i = divrin_regs[i-1];
      end

      always @ (posedge clk) begin
        if (reset) begin
          divrin_regs[i] <= 4'b0;
        end else begin
          divrin_regs[i] <= divrin_i;
        end
      end
    end

    for (i = 1; i < 5; i = i+1) begin : genprem_regs
      always @ (posedge clk) begin
        if (reset) begin
          prem_regs[i] <= 4'b0;
        end else begin
          prem_regs[i] <= prems[i-1];
        end
      end
    end

    for (i = 0; i < 5; i = i+1) begin : gendivq_regs

      wire [3:0] divq_regs_i;
      if (i==0) begin
        assign divq_regs_i = divdin;
      end else begin
        assign divq_regs_i = {divq_regs[i-1][2:0], q[4-i]};
      end

      always @ (posedge clk) begin
        if (reset) begin
          divq_regs[i] <= 4'b0;
        end else begin
          divq_regs[i] <= divq_regs_i;
        end
      end

    end

  endgenerate

  assign divrin_passnext = divrin_regs[4];
  assign rtemp = prem_regs[4];
  assign qtemp = divq_regs[4];

endmodule

