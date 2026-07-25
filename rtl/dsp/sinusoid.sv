// Generates 12-bit signed sine samples by reading a ROM initialized from sinusoid.hex
// Address walks through the table and wraps automatically.

`ifndef HEXPATH
`define HEXPATH "/workspaces/lab-3-behavioral-verilog-anguy490/part4/sinusoid/"
`endif

module sinusoid
  #(parameter int width_p = 12,
    parameter int depth_p = 256,          // number of samples in the wavetable
    parameter int stride_p = 1)           // address step per clock (for pitch control)
  (input  logic [0:0] clk_i,
   input  logic [0:0] reset_i,
   output logic signed [width_p-1:0] sine_o);

  // Address into ROM
  logic [$clog2(depth_p)-1:0] addr_r;

  // ROM read data
  logic signed [width_p-1:0] rd_data;

  // Instantiate read-only ROM using your async 1r1w RAM
  ram_1r1w_async #(
    .width_p    (width_p),
    .depth_p    (depth_p),
    .init_p     (1'b1),
    .filename_p ("sinusoid.hex") // will be prefixed by `HEXPATH` inside the RAM
  ) u_rom (
    .clk_i       (clk_i),
    .reset_i     (reset_i),
    .wr_valid_i  (1'b0),
    .wr_data_i   ('0),
    .wr_addr_i   ('0),
    .rd_addr_i   (addr_r),
    .rd_data_o   (rd_data)
  );

  // Simple address generator with wrap
  always_ff @(posedge clk_i) begin
    if (reset_i) begin
      addr_r <= '0;
    end else begin
      addr_r <= addr_r + stride_p[$clog2(depth_p)-1:0];
    end
  end

  assign sine_o = rd_data;

endmodule
