/*
 * Copyright (c) 2024 Gong
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_buffer_gong (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

fifo_sync u_fifo_sync (
    .i_clk      (clk),        // 125 MHz system clock
    .i_rstn     (rst_n),      // Active-low synchronous reset
    .i_write    (i_write),    // Write enable
    .iw_data    (iw_data),    // Write data bus [7:0]
    .i_read     (i_read),     // Read enable
    .ow_data    (or_data),    // Read data bus [7:0]
    .or_timetag (or_timetag), // Read timestamp [3:0]
    .ow_empty   (or_empty),   // FIFO empty flag
    .ow_full    (ow_full)     // FIFO full flag
  );

  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 0;

  //Internal Singals

  wire [7:0] iw_data   = ui_in[7:0];   // Write data bus    
  wire       i_write   = uio_in[0];    // Write enable      
  wire       i_read    = uio_in[1];    // Read enable         
 
  wire [7:0] or_data;                  // Read data bus      
  wire       ow_full;                  // FIFO full flag     
  wire       or_empty;                 // FIFO empty flag      
  wire [3:0] or_timetag;               // Read timestamp    

  //Output Signals

  assign uo_out[7:0]  = or_data[7:0];            // Read data bus -> uo_out[7:0]
  assign uo_out[7:4]  = or_timetag[3:0];         // Read timestamp (3-bit counter)
  assign uo_out[3]    =  or_empty;               // FIFO empty flag
  assign uo_out[2]    = ow_full;                 // FIFO full flag
  assign uo_out[1:0]  = 2'b00                    // unused, driven low

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
