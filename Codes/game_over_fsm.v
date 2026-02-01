// ===================================================================
// Module: game_over_fsm
//   Stops the game when either player hits 0 lives or time == 99.
//   Outputs winner: 1=P1, 2=P2, 3=Tie.
// ===================================================================
module game_over_fsm (
input            clk,          // your 60 Hz frame_tick
input            reset,        // active-high
input      [1:0] p1_lives,     // 0–3
input      [1:0] p2_lives,     // 0–3
input      [3:0] timer_tens,   // from timer_counter
input      [3:0] timer_ones,   // from timer_counter
output reg       game_over,    // high once over
output reg [1:0] winner        // 1=P1, 2=P2, 3=Tie
);

wire time_up = (timer_tens == 4'd9 && timer_ones == 4'd9);

always @(posedge clk or posedge reset) begin
	if (reset) begin
		game_over <= 1'b0;
		winner    <= 2'd0;
	end 
	else if (!game_over) begin
		if (time_up || ((p1_lives == 2'd0) && (p2_lives == 2'd0))) begin
			game_over <= 1'b1;
			winner    <= 2'd3;      // Tie
		end
		else if (p1_lives == 2'd0) begin
			game_over <= 1'b1;
			winner    <= 2'd2;      // P2 wins
		end 
		else if (p2_lives == 2'd0) begin
			game_over <= 1'b1;
			winner    <= 2'd1;      // P1 wins
		end 
	end
end

endmodule
