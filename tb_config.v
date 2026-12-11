//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Testbench 2 : tb_config  (is it really configurable?)
// Same generator code, three settings: CRC-4, CRC-8, CRC-16.
// Part 1: one byte, A5.
// Part 2: the text "123456789". This is the common test message for
//         CRC. Known answers: CRC-8 = F4, CRC-16 (XMODEM) = 31C3.
//--------------------------------------------------------------
`timescale 1ns/1ns

module tb_config;

  reg         clk, rst, start;
  reg  [7:0]  byte_in;
  reg  [71:0] text_in;                    // 9 letters x 8 bits
  wire [3:0]  crc4;
  wire [7:0]  crc8,  text8;
  wire [15:0] crc16, text16;
  wire        d4, d8, d16, dt8, dt16;
  integer     fail;

  crc_generator #(.DATA_W(8),  .CRC_W(4),  .POLY(4'h3))
    g4   (clk, rst, start, byte_in, crc4,  d4);
  crc_generator #(.DATA_W(8),  .CRC_W(8),  .POLY(8'h07))
    g8   (clk, rst, start, byte_in, crc8,  d8);
  crc_generator #(.DATA_W(8),  .CRC_W(16), .POLY(16'h1021))
    g16  (clk, rst, start, byte_in, crc16, d16);
  crc_generator #(.DATA_W(72), .CRC_W(8),  .POLY(8'h07))
    gt8  (clk, rst, start, text_in, text8, dt8);
  crc_generator #(.DATA_W(72), .CRC_W(16), .POLY(16'h1021))
    gt16 (clk, rst, start, text_in, text16, dt16);

  always #5 clk = ~clk;

  initial begin
    clk = 0; rst = 1; start = 0; fail = 0;
    byte_in = 8'hA5;
    text_in = "123456789";
    repeat (2) @(negedge clk);
    rst = 0; start = 1;
    @(negedge clk);
    start = 0;
    wait (dt16);
    @(negedge clk);

    $display("data A5      : CRC-4 = %h   CRC-8 = %h   CRC-16 = %h", crc4, crc8, crc16);
    $display("\"123456789\"  : CRC-8 = %h (should be f4)   CRC-16 = %h (should be 31c3)",
             text8, text16);
    if (text8  !== 8'hF4)    fail = fail + 1;
    if (text16 !== 16'h31C3) fail = fail + 1;
    if (fail == 0) $display("Config test: PASS");
    else           $display("Config test: FAIL");
    $finish;
  end

endmodule
