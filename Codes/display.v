module display(
    input clk,                  // 50MHz clock
    input reset,                // Reset signal
    input menu_active,          // 1=in menu, 0=not in menu
    input play_active,          // 1=in game play, 0=not playing
    input game_over,            // 1=game over, 0=game not over
    input [1:0] game_mode,      // 0=1P, 1=2P
    input [1:0] winner,         // 1=P1, 2=P2, 3=Eq (tie)
    input [3:0] time_tens,      // Tens digit of game time (0-9)
    input [3:0] time_ones,      // Ones digit of game time (0-9)
    output reg [6:0] HEX0,      // Rightmost display
    output reg [6:0] HEX1,
    output reg [6:0] HEX2,
    output reg [6:0] HEX3,
    output reg [6:0] HEX4,
    output reg [6:0] HEX5       // Leftmost display
);

    // 7-segment encodings (active low)
                        //6543210	 
    localparam BLANK = 7'b1111111;
    localparam F     = 7'b0001110;
    localparam I     = 7'b1111001;
    localparam G     = 7'b0000010;
    localparam H     = 7'b0001001;
    localparam T     = 7'b0000111;
    localparam P     = 7'b0001100;
    localparam E     = 7'b0000110;
    localparam Q     = 7'b0011000; // For "Eq" (equal)
    localparam DASH  = 7'b0111111;

    // Digit to 7-segment decoder
    function [6:0] digit_to_7seg;
        input [3:0] digit;
        begin
            case(digit)
                4'h0: digit_to_7seg = 7'b1000000;
                4'h1: digit_to_7seg = 7'b1111001;
                4'h2: digit_to_7seg = 7'b0100100;
                4'h3: digit_to_7seg = 7'b0110000;
                4'h4: digit_to_7seg = 7'b0011001;
                4'h5: digit_to_7seg = 7'b0010010;
                4'h6: digit_to_7seg = 7'b0000010;
                4'h7: digit_to_7seg = 7'b1111000;
                4'h8: digit_to_7seg = 7'b0000000;
                4'h9: digit_to_7seg = 7'b0010000;
                default: digit_to_7seg = BLANK;
            endcase
        end
    endfunction

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            HEX0 <= BLANK;
            HEX1 <= BLANK;
            HEX2 <= BLANK;
            HEX3 <= BLANK;
            HEX4 <= BLANK;
            HEX5 <= BLANK;
        end
        else begin
            if (game_over) begin
                // Game Over state has highest priority
                case(winner)
                    2'd1: begin // P1 wins
                        HEX5 <= P;
                        HEX4 <= digit_to_7seg(4'h1); // '1'
                        HEX3 <= DASH;
                        HEX2 <= digit_to_7seg(time_tens);
                        HEX1 <= digit_to_7seg(time_ones);
                        HEX0 <= DASH;
                    end
                    2'd2: begin // P2 wins
                        HEX5 <= P;
                        HEX4 <= digit_to_7seg(4'h2); // '2'
                        HEX3 <= DASH;
                        HEX2 <= digit_to_7seg(time_tens);
                        HEX1 <= digit_to_7seg(time_ones);
                        HEX0 <= DASH;
                    end
                    default: begin // Tie (Eq)
                        HEX5 <= E;
                        HEX4 <= Q;
                        HEX3 <= DASH;
                        HEX2 <= digit_to_7seg(time_tens);
                        HEX1 <= digit_to_7seg(time_ones);
                        HEX0 <= DASH;
                    end
                endcase
            end
            else if (play_active) begin
                // In-game state (FIGHT display)
                HEX5 <= F;
                HEX4 <= I;
                HEX3 <= G;
                HEX2 <= H;
                HEX1 <= T;
                HEX0 <= BLANK;
            end
            else if (menu_active) begin
                // Menu state (1P or 2P display)
                HEX5 <= BLANK;
                HEX4 <= BLANK;
                HEX3 <= (game_mode == 2'd2) ? digit_to_7seg(4'h2) : digit_to_7seg(4'h1);
                HEX2 <= P;
                HEX1 <= BLANK;
                HEX0 <= BLANK;
            end
            else begin
                // Default/transition state (blank all)
                HEX0 <= BLANK;
                HEX1 <= BLANK;
                HEX2 <= BLANK;
                HEX3 <= BLANK;
                HEX4 <= BLANK;
                HEX5 <= BLANK;
            end
        end
    end
endmodule