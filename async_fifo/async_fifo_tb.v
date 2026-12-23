`timescale 1ns/1ps

module async_fifo_tb #(
  parameter WIDTH = 8,
  parameter real rperiod = 7,
  parameter real wperiod = 11
) ();

  reg wclk, wen, ren, rclk, rrst, wrst;
  reg [WIDTH-1:0] data_in;
  wire [WIDTH-1:0] data_out;
  wire full, empty;

  async_fifo dutt (.wclk(wclk), .rclk(rclk), .wrst(wrst), .rrst(rrst), .ren(ren), .wen(wen), 
    .full(full), .empty(empty), .data_in(data_in), .data_out(data_out));

    initial begin
      wclk = 0;
      rclk = 0;
      wen = 0;
      ren = 0;
      data_in = {WIDTH{1'b0}};
      $dumpfile("async_fifo.vcd");
      $dumpvars;
      wrst = 1;
      rrst = 1;
      #2
      wrst = 0;
      rrst = 0;
    end

    //drive clocks
    always begin
      #(rperiod / 2.0) rclk = ~rclk;
    end

    always begin
      #(wperiod / 2.0) wclk = ~wclk;
    end

    //drive enable
    reg [31:0] readrand, writerand;

    always @ (negedge rclk) begin
      readrand = $random;
      ren = readrand[0];
    end

    always @ (negedge wclk) begin
      writerand = $random;
      wen = writerand[0];
      data_in = writerand[8:1];
    end

    //tesitng
    integer writetestnum;
    integer readtestnum;
    integer readerrors;
    integer writerrors;
    reg [WIDTH-1:0] q [7:0];
    reg [3:0] writepointer, readpointer;
    wire [3:0] occ;
    assign occ = writepointer - readpointer;

    initial begin
      writetestnum = 0;
      readtestnum = 0;
      writerrors = 0;
      readerrors = 0;
      writepointer = 0;
      readpointer = 0;
    end

    always @ (posedge rclk) begin
      if (~rrst) begin

        if (ren & ~empty) begin

          if (occ == 0) begin
            $display ("READerror incorrect empty flag");
            readerrors = readerrors + 1;
          end

          if (data_out !== q[readpointer[2:0]]) begin
            $display ("READerror incorrect data_out");
            readerrors = readerrors + 1;
          end

          if (occ != 0) begin
            q[readpointer[2:0]] <= {WIDTH{1'b0}};
            readpointer <= readpointer + 1;
            readtestnum = readtestnum + 1;
          end

        end

      end

      if (readtestnum == 10000) begin
        $display ("%d reads completed with %d readerrors", readtestnum, readerrors);
        $finish;
      end

    end

    always @ (posedge wclk) begin
      if (~wrst) begin

        if (wen & ~full) begin

          if (occ == 8) begin
            $display ("WRITError incorrect full flag");
            writerrors = writerrors + 1;
          end

          if (occ != 8) begin
            q[writepointer[2:0]] <= data_in;
            writepointer <= writepointer + 1;
            writetestnum = writetestnum + 1;
          end

        end

      end

      if (writetestnum == 10000) begin
        $display ("%d tests completed with %d writerrors and %d readerrors", writetestnum, writerrors, readerrors);
        $finish;
      end

    end

    initial begin
      #10000000; //10ms
      $display("ERROR timed out, %d writes and %d reads completed", writetestnum, readtestnum);
      $finish;
    end


endmodule
