// ===================================================================
// Module: menu_renderer
//   Draws two selection boxes and overlays seven-seg digits “1P”/“2P”.
//   The selected box (1 or 2) is full-bright; the other is dimmed.
// ===================================================================
module menu_renderer (
  input        video_on,
  input  [9:0] hcnt, vcnt,
  input  [1:0] selected,  // 1 = P1 highlighted, 2 = P2 highlighted
  output reg  [3:0] r, g, b
);
  // ---- box coords ----
  localparam [9:0] X1 = 10'd260, Y1 = 10'd170, W1 = 10'd100, H1 = 10'd80;
  localparam [9:0] X2 = 10'd260, Y2 = 10'd270, W2 = 10'd100, H2 = 10'd80;

  // ---- seven-segment positions ----
  localparam [9:0] CX10 = 10'd280, CX11 = 10'd320;
  localparam [9:0] CY1  = 10'd190;
  localparam [9:0] CY2  = 10'd290;

  // inside boxes?
  wire in1 = (hcnt >= X1 && hcnt < X1+W1 && vcnt >= Y1 && vcnt < Y1+H1);
  wire in2 = (hcnt >= X2 && hcnt < X2+W2 && vcnt >= Y2 && vcnt < Y2+H2);

  // seven-seg signals
  wire p1_digit, p1_char;
  wire p2_digit, p2_char;

  seven_seg_vga seg1_digit(
    .digit (4'd1),
    .hcnt  (hcnt),
    .vcnt  (vcnt),
    .X0    (CX10),
    .Y0    (CY1),
    .seg_on(p1_digit)
  );
  seven_seg_vga seg1_char(
    .digit (4'd10), // code for “P” in your font
    .hcnt  (hcnt),
    .vcnt  (vcnt),
    .X0    (CX11),
    .Y0    (CY1),
    .seg_on(p1_char)
  );

  seven_seg_vga seg2_digit(
    .digit (4'd2),
    .hcnt  (hcnt),
    .vcnt  (vcnt),
    .X0    (CX10),
    .Y0    (CY2),
    .seg_on(p2_digit)
  );
  seven_seg_vga seg2_char(
    .digit (4'd10), // “P”
    .hcnt  (hcnt),
    .vcnt  (vcnt),
    .X0    (CX11),
    .Y0    (CY2),
    .seg_on(p2_char)
  );

  // ---- coloring ----
  // selected box: white (0xF), unselected: dimmed (0x7)
  localparam [3:0] COL_ACTIVE = 4'hF;
  localparam [3:0] COL_DIM    = 4'h7;

  always @* begin
    if (!video_on) begin
      r = 4'h0; g = 4'h0; b = 4'h0;
    end
    else if (in1) begin
      // box1 area
      if (selected == 2'd1) begin
        // full bright
        if (p1_digit || p1_char)
          {r,g,b} = {4'h0,4'h0,4'h0};  // segments in black
        else
          {r,g,b} = {COL_ACTIVE, COL_ACTIVE, COL_ACTIVE};
      end else begin
        // dimmed
        if (p1_digit || p1_char)
          {r,g,b} = {4'h0,4'h0,4'h0};
        else
          {r,g,b} = {COL_DIM, COL_DIM, COL_DIM};
      end
    end
    else if (in2) begin
      // box2 area
      if (selected == 2'd2) begin
        if (p2_digit || p2_char)
          {r,g,b} = {4'h0,4'h0,4'h0};
        else
          {r,g,b} = {COL_ACTIVE, COL_ACTIVE, COL_ACTIVE};
      end else begin
        if (p2_digit || p2_char)
          {r,g,b} = {4'h0,4'h0,4'h0};
        else
          {r,g,b} = {COL_DIM, COL_DIM, COL_DIM};
      end
    end
    else begin
      // outside boxes
      r = 4'h0; g = 4'h0; b = 4'hF;
    end
  end
endmodule



/*
module menu_renderer (
  input        video_on,
  input  [9:0] hcnt, vcnt,
  //input        select,
  input  [1:0] selected,  // 1 or 2
  output [3:0] r, g, b
);
  // box coords
  localparam [9:0] X1 = 10'd260, Y1 = 10'd180, W1 = 10'd100, H1 =  10'd60; // box for “1P”
  localparam [9:0] X2 = 10'd260, Y2 = 10'd260, W2 = 10'd100, H2 =  10'd60; // box for “2P”
  
  localparam CX00 = 280, CX01 = 320, CY1 = 250;
  localparam CX10 = 280, CX11 = 320, CY2 = 270;

  wire in1 = (hcnt>=X1 && hcnt<X1+W1 && vcnt>=Y1 && vcnt<Y1+H1);
  wire in2 = (hcnt>=X2 && hcnt<X2+W2 && vcnt>=Y2 && vcnt<Y2+H2);
  
  wire p1, num1, p2, num2;
  
  seven_seg_vga p11(
    .digit  (4'd10),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX00),
    .Y0     (CY1),
	 .g_select(g_select),
    .seg_on (p1)
  );
  
  seven_seg_vga p12(
    .digit  (4'd1),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX01),
    .Y0     (CY1),
	 .g_select(g_select),
    .seg_on (num1)
  );
  
  seven_seg_vga p21(
    .digit  (4d'10),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX10),
    .Y0     (CY2),
	 .g_select(0),
    .seg_on (p2)
  );
  
  seven_seg_vga p22(
    .digit  (4'd2),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX11),
    .Y0     (CY2),
	 .g_select(0),
    .seg_on (num2)
  );
  

  // highlight color vs normal
  wire [3:0] col_r = ( (selected==2'd1 && in1) || (selected==2'd2 && in2) ) ? 4'hF : 4'h7;
  wire [3:0] col_g = ( (selected==2'd1 && in1) || (selected==2'd2 && in2) ) ? 4'hF : 4'h7;
  wire [3:0] col_b = ( (selected==2'd1 && in1) || (selected==2'd2 && in2) ) ? 4'hF : 4'h7;

  assign r = video_on && (in1||in2) ? col_r : 4'h0;
  assign g = video_on && (in1||in2) ? col_g : 4'h0;
  assign b = video_on && (in1||in2) ? col_b : 4'h0;
endmodule
*/