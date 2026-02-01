// ===================================================================
// Module: status_renderer
//   Draws 3 hearts + 3 shields for P1 at top‐left, and same for P2
//   at top‐right.  Each icon is a 16×16 block spaced by 4 px.
// ===================================================================
module status_renderer (
    input         video_on,      // VGA visible region
    input  [9:0]  hcnt, vcnt,    // pixel counters
    input  [1:0]  p1_lives,      // 0–3 hearts to draw
    input  [1:0]  p1_blocks,     // 0–3 shields to draw
    input  [1:0]  p2_lives,      // same for player 2
    input  [1:0]  p2_blocks,
    output        status_heart_on,     // high any icon pixel
	 output        status_block_on,
    output [3:0]  r, g, b        // icon color or 0
);

  // icon geometry
  localparam ICON_W   = 16;
  localparam ICON_H   = 16;
  localparam SPACING  = 4;
  localparam P1_X0    = 10;    // top-left corner for P1 icons
  localparam P1_YH    = 10;    // hearts row
  localparam P1_YB    = P1_YH + ICON_H + SPACING; // shields row
  localparam P2_X0    = 640 - 10 - ICON_W; // start from right edge
  localparam P2_YH    = P1_YH;
  localparam P2_YB    = P1_YB;

  // ------------------------------------------------------------------
  // generate one icon for a given index, position, and enable count
  // ------------------------------------------------------------------
  function icon_on;
    input [9:0] x, y;          // icon top-left
    input [1:0] count;         // how many icons to draw (0–3)
    input [1:0] idx;           // this icon’s index (0,1,2)
    begin
      // only draw if idx < count
      if (idx < count &&
          hcnt >= x + idx*(ICON_W+SPACING) && hcnt <  x + idx*(ICON_W+SPACING) + ICON_W &&
          vcnt >= y                    && vcnt <  y + ICON_H)
        icon_on = 1'b1;
      else
        icon_on = 1'b0;
    end
  endfunction

  // ------------------------------------------------------------------
  // collect heart & shield masks
  // ------------------------------------------------------------------
  wire [2:0] p1_heart, p1_shield, p2_heart, p2_shield;
  genvar i;
  generate
    for (i = 0; i < 3; i = i + 1) begin: draw
      assign p1_heart[i]  = icon_on(P1_X0,       P1_YH, p1_lives, i);
      assign p1_shield[i] = icon_on(P1_X0,       P1_YB, p1_blocks, i);
      assign p2_heart[i]  = icon_on(P2_X0-(ICON_W+SPACING)*2, P2_YH, p2_lives, i);
      assign p2_shield[i] = icon_on(P2_X0-(ICON_W+SPACING)*2, P2_YB, p2_blocks, i);
    end
  endgenerate

  // ------------------------------------------------------------------
  // combine masks
  // ------------------------------------------------------------------
  wire heart_on  = (|p1_heart)  | (|p2_heart);
  wire shield_on = (|p1_shield) | (|p2_shield);
  assign status_heart_on = video_on && (heart_on);
  assign status_block_on = video_on && (shield_on);

  // ------------------------------------------------------------------
  // color: hearts=red, shields=blue
  // ------------------------------------------------------------------
    // ------------------------------------------------------------------
  // color: hearts=red, shields=blue
  // ------------------------------------------------------------------
  assign r = (status_heart_on)  ? 4'hF : 4'h0;
  assign g = 4'h0;  // No green component in either case
  assign b = (status_block_on) ? 4'hA : 4'h0;

endmodule
