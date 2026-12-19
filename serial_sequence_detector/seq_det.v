module seq_det (
  input clk, reset, nextbit,
  output smile
);

  //state variables and reg
  parameter [4:0] start = 5'd1, o = 5'd2, oo = 5'd4, ooo = 5'd8, ooz = 5'd16;
  reg [4:0] state, nextstate;

  //nextstate combo block
  always @ (*) begin
    case (state)
      start : nextstate = nextbit ? o : start;
      o : nextstate = nextbit ? oo : start;
      oo : nextstate = nextbit ? ooo : ooz;
      ooo : nextstate = nextbit ? ooo : ooz;
      ooz : nextstate = nextbit ? o : start;
      default : nextstate = start;
    endcase
  end

  //state reg
  always @ (posedge clk) begin
    if (reset) begin
      state <= start;
    end else begin
      state <= nextstate;
    end
  end

  //output cl block
  assign smile = (state[3] & ~nextbit) | (state[4] & nextbit);

endmodule
