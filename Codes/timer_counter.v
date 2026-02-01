// ===================================================================
// Module: timer_counter
//   Input:  60 Hz frame tick
//   Output: two BCD digits (tens, ones) 0–99
// ===================================================================
module timer_counter (
input            clk,      // your 60 Hz frame_tick
input            reset,    // synchronous reset (active high)
input            play_active,
output reg [3:0] tens,  // 0–9
output reg [3:0] ones   // 0–9
);
  reg [5:0] frame_cnt;     // counts 0..59

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      frame_cnt <= 0;
      tens      <= 0;
      ones      <= 0;
    end 
	 else if (play_active) begin
      if (frame_cnt == 59) begin
        frame_cnt <= 0;
        // increment seconds
        if (ones == 9) begin
          ones <= 0;
          if (tens != 9)
            tens <= tens + 4'd1;
        end else begin
          ones <= ones + 4'd1;
        end
      end else begin
        frame_cnt <= frame_cnt + 4'd1;
      end
    end
  end
endmodule
