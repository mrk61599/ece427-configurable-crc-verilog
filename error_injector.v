//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Module : error_injector
// What it does : Acts like a noisy wire. Every 1 in error_mask
//                flips that bit of the frame. Mask = 0 means no error.
//--------------------------------------------------------------
`timescale 1ns/1ns

module error_injector (frame_in, error_mask, frame_out);

  parameter FRAME_W = 16;

  input  [FRAME_W-1:0] frame_in;
  input  [FRAME_W-1:0] error_mask;
  output [FRAME_W-1:0] frame_out;

  assign frame_out = frame_in ^ error_mask;

endmodule
