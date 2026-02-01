// ===================================================================
// Module: timer_renderer
//   Instantiates two seven_seg_vga’s to draw the tens & ones digits.
//   Outputs a single RGB overlay for the timer.
// ===================================================================
module timer_renderer #(
  parameter [9:0] TENS_X = 280,  // top‐left X of the tens digit
  parameter [9:0] ONES_X = 320,  // top‐left X of the ones digit
  parameter [9:0] Y0     = 10    // top‐left Y for both digits
)(
  //input         pixel_clk,     // 25 MHz VGA clock
  input         video_on,      // from vga_background
  input  [9:0]  hcnt, vcnt,    // VGA pixel counters
  input  [3:0]  tens, ones,    // BCD digits from timer_counter
  input         game_over,
  output [3:0]  r, g, b,        // 4-bit RGB for overlay
  output        timer_on,
  output        tens_on, ones_on
 
);
  //wire tens_on_int, ones_on;

  // Seven‐segment for the tens digit
  seven_seg_vga seg_t(
    .digit  (tens),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (TENS_X),
    .Y0     (Y0),
	 .g_select(0),
    .seg_on (tens_on)
  );

  // Seven‐segment for the ones digit
  seven_seg_vga seg_o(
    .digit  (ones),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (ONES_X),
    .Y0     (Y0),
	 .g_select(0),
    .seg_on (ones_on)
  );

  // draw in solid red whenever either digit is on
  assign timer_on = video_on && (tens_on || ones_on);

  assign r = (timer_on || (game_over && (tens_on || ones_on))) ? 4'hF : 4'h0;
  assign g = (timer_on || (game_over && (tens_on || ones_on))) ? 4'h0 : 4'h0;
  assign b = (timer_on || (game_over && (tens_on || ones_on))) ? 4'h0 : 4'h0;
endmodule
