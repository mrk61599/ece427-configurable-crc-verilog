//--------------------------------------------------------------
// ECE 427 Project #21 : CRC Generator and Checker
// Module : crc_generator
// What it does : Takes in DATA_W bits of data and makes a CRC code.
//                It works on 1 bit every clock, left bit (MSB) first.
// Settings : DATA_W = number of data bits
//            CRC_W  = number of CRC bits
//            POLY   = polynomial (without the top 1)
//--------------------------------------------------------------
`timescale 1ns/1ns

module crc_generator (clk, rst, start, data, crc, done);

  parameter DATA_W = 8;
  parameter CRC_W  = 8;
  parameter [CRC_W-1:0] POLY = 8'h07;     // x^8 + x^2 + x + 1

  input                   clk, rst, start;
  input      [DATA_W-1:0] data;
  output reg [CRC_W-1:0]  crc;
  output reg              done;           // high for 1 clock when finished

  reg [DATA_W-1:0] shift;                 // data waiting to go in
  reg [7:0]        count;                 // bits left (DATA_W up to 255)
  reg              busy;

  // top bit of the CRC XOR the next data bit
  wire feedback;
  assign feedback = crc[CRC_W-1] ^ shift[DATA_W-1];

  always @(posedge clk) begin
    if (rst) begin
      crc   <= 0;
      shift <= 0;
      count <= 0;
      busy  <= 0;
      done  <= 0;
    end
    else if (start) begin                 // load new data
      crc   <= 0;
      shift <= data;
      count <= DATA_W;
      busy  <= 1;
      done  <= 0;
    end
    else if (busy) begin                  // do one bit
      if (feedback)
        crc <= (crc << 1) ^ POLY;
      else
        crc <= (crc << 1);

      shift <= shift << 1;
      count <= count - 1;

      if (count == 1) begin               // that was the last bit
        busy <= 0;
        done <= 1;
      end
    end
    else
      done <= 0;
  end

endmodule
