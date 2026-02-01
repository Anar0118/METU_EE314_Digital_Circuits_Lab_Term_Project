module countdown_renderer (
  input        video_on,
  input  [9:0] hcnt, vcnt,
  input  [1:0] cd_value, // 0..3
  //output       cd_on,
  output [3:0] r, g, b
);
  // center it
  localparam CX0 = 280, CX1 = 320, CY = 240-12;
  //wire in_char;
  reg g_select;
  reg [3:0] ten, one;
  wire ten_on, one_on;
  
  always@(*) begin
	case(cd_value)
		2'd0: begin //3
			ten = 4'd0;
			one = 4'd3;
			g_select = 1'd0;
		end
		2'd1: begin //2
			ten = 4'd0;
			one = 4'd2;
			g_select = 1'd0;
		end
		2'd2: begin //1
			ten = 4'd0;
			one = 4'd1;
			g_select = 1'd0;
		end
		2'd3: begin //GO
			ten = 4'd6;
			one = 4'd0;
			g_select = 1'd1;
		end
		default: begin
			ten = 4'd0;
			one = 4'd0;
			g_select = 1'd0;
		end
	endcase
  end
  
  seven_seg_vga first(
    .digit  (ten),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX0),
    .Y0     (CY),
	 .g_select(g_select),
    .seg_on (ten_on)
  );
  
  seven_seg_vga second(
    .digit  (one),
    .hcnt   (hcnt),
    .vcnt   (vcnt),
    .X0     (CX1),
    .Y0     (CY),
	 .g_select(g_select),
    .seg_on (one_on)
  );
  
  wire cd_on;
  assign cd_on = video_on && (ten_on || one_on);


  assign r = cd_on ? 4'hF : 4'hF;
  assign g = cd_on ? 4'hF : 4'h0;
  assign b = cd_on ? 4'hF : 4'hF;
endmodule
