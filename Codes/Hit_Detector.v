module Hit_Detector(
	input       clk,
	input       reset,
	input [3:0] state_1,
	input [3:0] state_2,
	input [9:0] p1_x,
	input [9:0] p2_x,
	input 		attacking1,
	input 		dir_attacking1,
	input 		attacking2,
	input 		dir_attacking2,
	output reg hit1_flag,  // player1 hitted player2
	output reg hit2_flag,  // player1 hitted player2
	output reg block1_flag, // player1 stunned
	output reg block2_flag, // player2 stunned
	output reg hitted1,     // player1 is hitted
	output reg hitted2,     // player1 is hitted
	output reg [1:0] lives1,
	output reg [1:0] lives2,
	output reg [1:0] blocks1,
	output reg [1:0] blocks2
);

localparam [3:0] S_MOVE_BWD   = 4'd2;
localparam [3:0] S_ATTACK_ACT = 4'd6;
localparam [3:0] S_ATTACK_REC = 4'd7;

reg [9:0] HIT_WIDTH1;
reg [9:0] HIT_WIDTH2;

initial begin
lives1 <= 2'd3;
lives2 <= 2'd3;
blocks1 <= 2'd3;
blocks2 <= 2'd3;
end

always@(*) begin
	HIT_WIDTH1  = 10'd0;
	HIT_WIDTH2  = 10'd0;
	
	if (dir_attacking1) begin
		HIT_WIDTH1  = 10'd20;
	end
	else if (attacking1) begin
		HIT_WIDTH1  = 10'd32;
	end
	
	if (dir_attacking2) begin
		HIT_WIDTH2  = 10'd20;
	end
	else if (attacking2) begin
		HIT_WIDTH2  = 10'd32;
	end
	
	
end



//reg attack1;
//reg attack2;


// Attack Active
wire attack1  = (state_1 == S_ATTACK_ACT);
wire attack2  = (state_2 == S_ATTACK_ACT);

// Block detection (moving backward)
wire p1_blocking = (state_1 == S_MOVE_BWD);
wire p2_blocking = (state_2 == S_MOVE_BWD);

// Vulnerable State
wire p1_vulnerable = (state_1 == S_ATTACK_REC);
wire p2_vulnerable = (state_2 == S_ATTACK_REC);



always@(posedge clk or posedge reset) begin
	if (reset) begin
		hit1_flag  <= 1'd0;
		hit2_flag  <= 1'd0;
		hitted1 <= 1'd0;
		hitted2 <= 1'd0;
		block1_flag <= 1'd0;
		block2_flag <= 1'd0;
		lives1 <= 2'd3;
		lives2 <= 2'd3;
		blocks1 <= 2'd3;
		blocks2 <= 2'd3;
	end
	
	else begin
	
		//attack1 <= (state_1 == S_ATTACK_ACT);
		//attack2 <= (state_2 == S_ATTACK_ACT);
		
		// Clear hit flags when attacks are finished
		if (~attack1) begin
			hit1_flag <= 1'd0;
			hitted2 <= 1'd0;
			block2_flag <= 1'd0;
		end
		
		if (~attack2) begin
			hit2_flag <= 1'd0;
			hitted1 <= 1'd0;
			block1_flag <= 1'd0;
			
		end
	
		if (attack1 && (~attack2) && (~hit1_flag)) begin
			if (p1_x + 10'd64 + HIT_WIDTH1 > p2_x - HIT_WIDTH2 * (10'd1 && p2_vulnerable)) begin
				hit1_flag <= 1'd1;
				if(~p2_blocking || (blocks2 == 0)) begin
					lives2 <= lives2 - 2'd1;
					hitted2 <= 1'd1;
					block2_flag <= 1'd0;
				end
				else if ((blocks2 != 0) && p2_blocking) begin
					lives2 <= lives2;
					blocks2 <= blocks2 -2'd1;
					hitted2 <= 1'd0;
					block2_flag <= 1'd1;
				end
			end
		end
		
		
		if ((~attack1) && attack2 && (~hit2_flag)) begin
			if (p2_x - HIT_WIDTH2 < p1_x + 10'd64 + HIT_WIDTH1 * (10'd1 && p1_vulnerable)) begin
				hit2_flag <= 1'd1;
				if(~p1_blocking || (blocks1 == 0)) begin
					lives1 <= lives1 - 2'd1;
					hitted1 <= 1'd1;
					block1_flag <= 1'd0;
				end
				else if ((blocks1 != 0) && p1_blocking) begin
					lives1 <= lives1;
					blocks1 <= blocks1 -2'd1;
					hitted1 <= 1'd0;
					block1_flag <= 1'd1;
				end
			end
		end
		
		if (attack1 && attack2 && (~hit1_flag) && (~hit2_flag)) begin
			if (p1_x + 10'd64 + HIT_WIDTH1 > p2_x) begin
				hit1_flag <= 1'd1;
				if(~p2_blocking || (blocks2 == 0)) begin
					lives2 <= lives2 - 2'd1;
					hitted2 <= 1'd1;
					block2_flag <= 1'd0;
				end
				else if ((blocks2 != 0) && p2_blocking) begin
					lives2 <= lives2;
					blocks2 <= blocks2 -2'd1;
					hitted2 <= 1'd0;
					block2_flag <= 1'd1;
				end
			end
			
			if (p2_x - HIT_WIDTH2 < p1_x + 10'd64) begin
				hit2_flag <= 1'd1;
				if(~p1_blocking || (blocks1 == 0)) begin
					lives1 <= lives1 - 2'd1;
					hitted1 <= 1'd1;
					block1_flag <= 1'd0;
				end
				else if ((blocks1 != 0) && p1_blocking) begin
					lives1 <= lives1;
					blocks1 <= blocks1 -2'd1;
					hitted1 <= 1'd0;
					block1_flag <= 1'd1;
				end
			end
		end
	end
end

endmodule