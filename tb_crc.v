//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Testbench 1 : tb_crc  (main test, CRC-8)
// Sends good frames and bad frames and checks the answer itself.
//--------------------------------------------------------------
`timescale 1ns/1ns

module tb_crc;

  reg         clk, rst, start;
  reg  [7:0]  data_in;
  reg  [15:0] error_mask;
  wire [15:0] tx_frame, rx_frame;
  wire [7:0]  new_crc;
  wire        crc_ok, crc_error, done;

  integer test_num, pass, fail;

  crc_top #(.DATA_W(8), .CRC_W(8), .POLY(8'h07)) dut (
    .clk(clk), .rst(rst), .start(start), .data_in(data_in),
    .error_mask(error_mask), .tx_frame(tx_frame), .rx_frame(rx_frame),
    .new_crc(new_crc), .crc_ok(crc_ok), .crc_error(crc_error), .done(done)
  );

  always #5 clk = ~clk;                   // 10 ns clock

  // send one frame and check the result
  task run_test;
    input [7:0]  d;                       // data to send
    input [15:0] mask;                    // bits to flip
    input        expect_error;            // what the checker should say
    begin
      @(negedge clk);
      data_in    = d;
      error_mask = mask;
      start      = 1;
      @(negedge clk);
      start      = 0;
      wait (done);
      @(negedge clk);
      test_num = test_num + 1;
      if (crc_error === expect_error && crc_ok === ~expect_error) begin
        pass = pass + 1;
        $write("PASS ");
      end
      else begin
        fail = fail + 1;
        $write("FAIL ");
      end
      $display("test %0d: data=%h sent=%h mask=%h received=%h ok=%b error=%b",
               test_num, d, tx_frame, mask, rx_frame, crc_ok, crc_error);
    end
  endtask

  initial begin
    $dumpfile("crc.vcd");
    $dumpvars(0, tb_crc);

    clk = 0; rst = 1; start = 0; data_in = 0; error_mask = 0;
    test_num = 0; pass = 0; fail = 0;
    repeat (2) @(negedge clk);
    rst = 0;

    //       data   mask       expect error?
    run_test(8'hA5, 16'h0000, 0);         // good frame
    run_test(8'hA5, 16'h1000, 1);         // 1 data bit flipped
    run_test(8'h3C, 16'h0000, 0);         // good frame, new data
    run_test(8'h3C, 16'h0004, 1);         // 1 CRC bit flipped
    run_test(8'hFF, 16'h8001, 1);         // 2 bits flipped, far apart
    run_test(8'h5A, 16'h0780, 1);         // 4 bits in a row flipped
    run_test(8'h00, 16'h0000, 0);         // all zeros, good frame
    run_test(8'hA5, 16'h0107, 0);         // special error CRC-8 can NOT see

    $display("CRC-8 main test: %0d passed, %0d failed", pass, fail);
    $finish;
  end

endmodule
