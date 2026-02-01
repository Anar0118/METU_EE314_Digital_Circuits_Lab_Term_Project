module game_over_renderer #(
  parameter [9:0] SCREEN_W  = 640,
  parameter [9:0] SCREEN_H  = 480,
  parameter [9:0] FONT_W    = 16,   // doubled from 8
  parameter [9:0] FONT_H    = 32,   // doubled from 16
  // Characters needed: G,A,M,E, ,O,V,E,R, ,P,1,2,W,I,N,S,T,E = 19 total
  parameter CHARS     = 17 
)(
  input              video_on,
  input       [9:0]  hcnt, vcnt,
  input              game_over,
  input       [1:0]  winner,
  output             game_over_on,
  output reg  [3:0]  r, g, b
);

  // ROM with larger font (16×32)
  localparam DEPTH = CHARS * FONT_H;
  //reg [FONT_W-1:0] font_rom [0:DEPTH-1];
  reg [15:0] font_rom [0:16383];  // 544 = 17 × 32
  initial $readmemb("game_over_font3.mem", font_rom);

  // Text dimensions
  localparam [9:0] LINE1_CH = 9;  // "GAME OVER "
  localparam [9:0] LINE2_CH = 7;  // "P1 WINS" or "P2 WINS" or "TIE"
  localparam [9:0] LINE1_W  = LINE1_CH * FONT_W;
  localparam [9:0] LINE2_W  = LINE2_CH * FONT_W;

  // Centered positions (adjusted for larger font)
  localparam [9:0] X1 = (SCREEN_W - LINE1_W)/(10'd2);
  localparam [9:0] Y1 = (SCREEN_H/(10'd2) - FONT_H);
  localparam [9:0] X2 = (SCREEN_W - LINE2_W)/(10'd2);
  localparam [9:0] Y2 = (SCREEN_H/(10'd2) + 10'd16);  // Added some spacing

  // Pixel within text area
  wire in1 = (hcnt>=X1 && hcnt< X1+LINE1_W && vcnt>=Y1 && vcnt<Y1+FONT_H);
  wire in2 = (hcnt>=X2 && hcnt< X2+LINE2_W && vcnt>=Y2 && vcnt<Y2+FONT_H);

  // Character and row indices
  wire [9:0] cx1 = (hcnt - X1) / FONT_W;
  wire [9:0] cx2 = (hcnt - X2) / FONT_W;
  wire [9:0] cy1 = vcnt - Y1;
  wire [9:0] cy2 = vcnt - Y2;

  // ROM address calculation
  reg [9:0] addr;
  always @* begin
    if (in1) begin
      // First line: "GAME OVER " (9 characters)
      case (cx1)
        0: addr = 0 * FONT_H + cy1;   // 'G'
        1: addr = 1 * FONT_H + cy1;    // 'A'
        2: addr = 2 * FONT_H + cy1;    // 'M'
        3: addr = 3 * FONT_H + cy1;    // 'E'
        4: addr = 4 * FONT_H + cy1;    // ' '
        5: addr = 5 * FONT_H + cy1;    // 'O'
        6: addr = 6 * FONT_H + cy1;    // 'V'
        7: addr = 7 * FONT_H + cy1;    // 'E'
        8: addr = 8 * FONT_H + cy1;    // 'R'
        default: addr = 0;
      endcase
    end
    else if (in2) begin
      // Second line: depends on winner
      case (winner)
        2'd1: begin // "P1 WINS"
          case (cx2)
            0: addr = 9  * FONT_H + cy2;  // 'P'
            1: addr = 10 * FONT_H + cy2;  // '1'
            2: addr = 4  * FONT_H + cy2;  // ' '
            3: addr = 12 * FONT_H + cy2;  // 'W'
            4: addr = 13 * FONT_H + cy2;  // 'I'
            5: addr = 14 * FONT_H + cy2;  // 'N'
            6: addr = 15 * FONT_H + cy2;  // 'S'
            default: addr = 0;
          endcase
        end
        2'd2: begin // "P2 WINS"
          case (cx2)
            0: addr = 9  * FONT_H + cy2;  // 'P'
            1: addr = 11 * FONT_H + cy2;  // '2'
            2: addr = 4  * FONT_H + cy2;  // ' '
            3: addr = 12 * FONT_H + cy2;  // 'W'
            4: addr = 13 * FONT_H + cy2;  // 'I'
            5: addr = 14 * FONT_H + cy2;  // 'N'
            6: addr = 15 * FONT_H + cy2;  // 'S'
            default: addr = 0;
          endcase
        end
        2'd3: begin // "TIE   "
          case (cx2)
				0: addr = 4  * FONT_H + cy2;  // ' '
            1: addr = 4  * FONT_H + cy2;  // ' '
            2: addr = 16 * FONT_H + cy2;  // 'T'
            3: addr = 13 * FONT_H + cy2;  // 'I'
            4: addr = 3  * FONT_H + cy2;  // 'E'
            default: addr = 4 * FONT_H + cy2; // ' ' for remaining positions
          endcase
        end
        default: addr = 0;
      endcase
    end else
      addr = 0;
  end

  // Bit index within the font word
  wire [9:0] bit_idx = (hcnt - (in1 ? X1 : X2)) % FONT_W;
  wire BIT = font_rom[addr][bit_idx];

  // RGB output
  always @* begin
    if (video_on) begin
      if (game_over && BIT && (in1 || in2)) begin
        // Text pixel - white
        r = 4'h0; 
        g = 4'h0; 
        b = 4'h0;
      end else if (game_over && (in1 || in2)) begin
        // Background of text area - black
        r = 4'hF;
        g = 4'hF;
        b = 4'hF;
      end else begin
        // Rest of screen - keep original
        r = 4'h0;  
        g = 4'h0;  
        b = 4'h0;
      end
    end else begin
      // Blanking area
      r = 4'h0;  
      g = 4'h0;  
      b = 4'h0;
    end
  end

  assign game_over_on = (in1 || in2);

endmodule