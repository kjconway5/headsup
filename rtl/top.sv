// FPGA top level. Port names must match constraints/icebreaker.pcf.
// For now it just blinks the on-board LEDs (about 0.7 Hz from the 12 MHz clock)
// to prove the build-and-flash flow works. Replace with the HUD top later.
`default_nettype none

module top (
    input  logic CLK,     // 12 MHz oscillator
    input  logic BTN_N,   // user button, active low (used as reset)
    output logic LEDR_N,  // red LED, active low
    output logic LEDG_N   // green LED, active low
);

  /* verilator lint_off UNUSEDSIGNAL */
  logic [23:0] count;
  /* verilator lint_on UNUSEDSIGNAL */

  counter #(
      .WIDTH(24)
  ) u_counter (
      .clk_i  (CLK),
      .rst_i  (~BTN_N),
      .en_i   (1'b1),
      .count_o(count)
  );

  assign LEDR_N = count[23];
  assign LEDG_N = ~count[23];

endmodule
