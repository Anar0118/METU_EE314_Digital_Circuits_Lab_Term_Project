module LFSR (
    input clk,
    input reset,
    output reg [3:0] rnd
);
always @(posedge clk or posedge reset) begin
  if (reset)
		rnd <= 4'b1011;  // any non-zero seed
  else
		rnd <= {rnd[2:0], rnd[3] ^ rnd[2]};
end
endmodule