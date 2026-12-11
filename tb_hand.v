//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Testbench 4 : tb_hand
// Checks my hand calculation: data 100100, divisor 1101.
// The top 1 of the divisor is not stored, so POLY = 101.
// By hand the remainder is 001.
//--------------------------------------------------------------
`timescale 1ns/1ns

module tb_hand;

  reg        clk, rst, start;
  wire [2:0] crc;
  wire       done;

  crc_generator #(.DATA_W(6), .CRC_W(3), .POLY(3'b101)) g3 (
    .clk(clk), .rst(rst), .start(start), .data(6'b100100),
    .crc(crc), .done(done));

  always #5 clk = ~clk;

  initial begin
    clk = 0; rst = 1; start = 0;
    repeat (2) @(negedge clk);
    rst = 0; start = 1;
    @(negedge clk);
    start = 0;
    wait (done);
    @(negedge clk);
    $display("data=100100 divisor=1101 crc=%b (by hand 001)", crc);
    if (crc === 3'b001) $display("Hand check: PASS");
    else                $display("Hand check: FAIL");
    $finish;
  end

endmodule
