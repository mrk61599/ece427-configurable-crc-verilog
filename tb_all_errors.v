//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Testbench 3 : tb_all_errors
// Tries EVERY possible error on one frame and counts how many the
// checker catches. CRC-4 has a 12-bit frame, CRC-8 has a 16-bit frame.
//--------------------------------------------------------------
`timescale 1ns/1ns

module tb_all_errors;

  reg         clk, rst, start;
  reg  [15:0] mask;
  wire [11:0] tx4, rx4;
  wire [15:0] tx8, rx8;
  wire [3:0]  n4;
  wire [7:0]  n8;
  wire        ok4, err4, done4, ok8, err8, done8;
  integer     i, caught4, missed4, caught8, missed8;

  crc_top #(.DATA_W(8), .CRC_W(4), .POLY(4'h3)) dut4 (
    clk, rst, start, 8'hA5, mask[11:0], tx4, rx4, n4, ok4, err4, done4);
  crc_top #(.DATA_W(8), .CRC_W(8), .POLY(8'h07)) dut8 (
    clk, rst, start, 8'hA5, mask, tx8, rx8, n8, ok8, err8, done8);

  always #5 clk = ~clk;

  initial begin
    clk = 0; rst = 1; start = 0; mask = 0;
    caught4 = 0; missed4 = 0; caught8 = 0; missed8 = 0;
    repeat (2) @(negedge clk);
    rst = 0;

    for (i = 1; i < 65536; i = i + 1) begin
      @(negedge clk);
      mask  = i;
      start = 1;
      @(negedge clk);
      start = 0;
      wait (done8);
      @(negedge clk);
      if (err8) caught8 = caught8 + 1;
      else      missed8 = missed8 + 1;
      if (i < 4096) begin                 // only 12 bits for CRC-4
        if (err4) caught4 = caught4 + 1;
        else      missed4 = missed4 + 1;
      end
    end

    $display("CRC-4: %0d errors tried, %0d caught, %0d missed",
             caught4 + missed4, caught4, missed4);
    $display("CRC-8: %0d errors tried, %0d caught, %0d missed",
             caught8 + missed8, caught8, missed8);
    $finish;
  end

endmodule
