//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Module : crc_top
// What it does : Connects everything.
//                generator -> frame -> error injector -> checker
//--------------------------------------------------------------
`timescale 1ns/1ns

module crc_top (clk, rst, start, data_in, error_mask,
                tx_frame, rx_frame, new_crc, crc_ok, crc_error, done);

  parameter DATA_W = 8;
  parameter CRC_W  = 8;
  parameter [CRC_W-1:0] POLY = 8'h07;

  input                     clk, rst, start;
  input  [DATA_W-1:0]       data_in;
  input  [DATA_W+CRC_W-1:0] error_mask;
  output [DATA_W+CRC_W-1:0] tx_frame;     // frame that was sent
  output [DATA_W+CRC_W-1:0] rx_frame;     // frame that was received
  output [CRC_W-1:0]        new_crc;
  output                    crc_ok, crc_error, done;

  reg  [DATA_W-1:0] tx_data;              // keep a copy of the data
  wire [CRC_W-1:0]  tx_crc;
  wire              tx_done;

  always @(posedge clk) begin
    if (rst)        tx_data <= 0;
    else if (start) tx_data <= data_in;
  end

  // 1. make the CRC
  crc_generator #(.DATA_W(DATA_W), .CRC_W(CRC_W), .POLY(POLY)) tx_gen (
    .clk(clk), .rst(rst), .start(start), .data(data_in),
    .crc(tx_crc), .done(tx_done)
  );

  // 2. attach the CRC to the data
  assign tx_frame = {tx_data, tx_crc};

  // 3. noisy wire
  error_injector #(.FRAME_W(DATA_W+CRC_W)) noise (
    .frame_in(tx_frame), .error_mask(error_mask), .frame_out(rx_frame)
  );

  // 4. check it. Starts when the generator is done.
  crc_checker #(.DATA_W(DATA_W), .CRC_W(CRC_W), .POLY(POLY)) rx_chk (
    .clk(clk), .rst(rst), .start(tx_done), .frame(rx_frame),
    .new_crc(new_crc), .crc_ok(crc_ok), .crc_error(crc_error), .done(done)
  );

endmodule
