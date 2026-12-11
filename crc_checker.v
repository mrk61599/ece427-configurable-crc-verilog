//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Module : crc_checker
// What it does : Splits the received frame into data and CRC,
//                makes the CRC again from the data, and compares.
//                Same    -> crc_ok    = 1
//                Not same-> crc_error = 1
//--------------------------------------------------------------
`timescale 1ns/1ns

module crc_checker (clk, rst, start, frame, new_crc, crc_ok, crc_error, done);

  parameter DATA_W = 8;
  parameter CRC_W  = 8;
  parameter [CRC_W-1:0] POLY = 8'h07;

  input                     clk, rst, start;
  input  [DATA_W+CRC_W-1:0] frame;        // {data, crc}
  output [CRC_W-1:0]        new_crc;      // CRC made again at the receiver
  output reg                crc_ok, crc_error, done;

  wire             gen_done;
  reg [CRC_W-1:0]  rx_crc;                // CRC that came with the frame

  // use the same generator again
  crc_generator #(.DATA_W(DATA_W), .CRC_W(CRC_W), .POLY(POLY)) rx_gen (
    .clk(clk), .rst(rst), .start(start),
    .data(frame[DATA_W+CRC_W-1:CRC_W]),
    .crc(new_crc), .done(gen_done)
  );

  always @(posedge clk) begin
    if (rst) begin
      rx_crc    <= 0;
      crc_ok    <= 0;
      crc_error <= 0;
      done      <= 0;
    end
    else if (start) begin                 // new frame, clear old answer
      rx_crc    <= frame[CRC_W-1:0];
      crc_ok    <= 0;
      crc_error <= 0;
      done      <= 0;
    end
    else if (gen_done) begin              // compare the two CRCs
      crc_ok    <= (new_crc == rx_crc);
      crc_error <= (new_crc != rx_crc);
      done      <= 1;
    end
    else
      done <= 0;
  end

endmodule
