module menu(
  input        clk,        // 60 Hz
  input        reset,
  input        select,
  input        btn_confirm,// P1 presses to select mode or start
  input        btn_reset,
  input  [5:0] temp,
  input        game_over,
  output [1:0] game_mode,  // 1 = 1P ; 2 = 2P
  output       menu_active,
  output       countdown_active,
  output       play_active
);
  // state encoding
  localparam S_MENU      = 2'd0,
             S_COUNTDOWN = 2'd1,
             S_PLAY      = 2'd2,
				 S_GAME_OVER = 2'd3;

  reg [1:0] state, nxt_state;
  reg [1:0] mode;

  // default next
  always@(*) begin
    nxt_state = state;
    // menu: toggle mode on each confirm press (edge-detect externally)
    case (state)
      S_MENU:      if (btn_confirm) nxt_state = S_COUNTDOWN;
      S_COUNTDOWN: if (temp == 6'd59) nxt_state = S_PLAY; // when countdown_fsm done it deasserts start
      S_PLAY:      if (game_over) nxt_state = S_GAME_OVER;
		S_GAME_OVER: if (btn_reset) nxt_state = S_MENU;
    endcase
  end

  // on each confirm in MENU, flip between 1 and 2
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      state <= S_MENU;
      mode  <= 2'd1;  // default: 1P
    end else begin
      state <= nxt_state;
      //if (state == S_MENU && btn_confirm) mode <= (mode == 2'd1 ? 2'd2 : 2'd1);
		if (state == S_MENU) begin
			if (select == 1'd0) mode <= 2'd1;
			else if (select == 1'd1) mode <= 2'd2;
		end
    end
  end

  assign game_mode       = mode;
  assign menu_active     = (state == S_MENU);
  assign countdown_active= (state == S_COUNTDOWN);
  assign play_active     = (state == S_PLAY);
  

endmodule
