// Example module: free-running counter with enable and synchronous reset.
// Tested by tests/test_counter.py. Replace or delete once you have real modules.
`default_nettype none

module counter #(
    parameter WIDTH = 8
) (
    input  logic             clk_i,
    input  logic             rst_i,
    input  logic             en_i,
    output logic [WIDTH-1:0] count_o
);

  always_ff @(posedge clk_i) begin
    if (rst_i) begin
      count_o <= '0;
    end else if (en_i) begin
      count_o <= count_o + 1'b1;
    end
  end

endmodule
