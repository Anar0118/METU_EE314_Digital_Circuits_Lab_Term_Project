module led_controller(
    input clk,              // 50MHz clock
    input reset,            // Reset signal
    input menu_active,      // 1=in menu, 0=not in menu
    input play_active,      // 1=in game play, 0=not playing
    input game_over,        // 1=game over, 0=game not over
    input [2:0] p1_lives,   // Player 1 lives (0-3)
    input [2:0] p2_lives,   // Player 2 lives (0-3)
    output reg [9:0] LEDR   // 10 LEDs on DE1-SoC
);

    // Blinking control
    reg [24:0] blink_counter;  // About 0.67s blink period at 50MHz
    reg blink_state;
    
    // LED patterns
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            LEDR <= 10'b0000000000;
            blink_counter <= 25'd0;
            blink_state <= 1'b0;
        end
        else begin
            // Update blink counter and state
            blink_counter <= blink_counter + 25'd1;
            if (blink_counter == 25'd33_333_333) begin  // ~0.67s
                blink_counter <= 25'd0;
                blink_state <= ~blink_state;
            end
            
            // LED control logic
            if (game_over) begin
                // All LEDs blink during game over
                LEDR <= (blink_state) ? 10'b1111111111 : 10'b0000000000;
            end
            else if (play_active) begin
                // Show lives during gameplay
                // Leftmost 3 LEDs show P1 lives (LED9-LED7)
                LEDR[9:7] <= (p1_lives >= 3) ? 3'b111 :
                              (p1_lives >= 2) ? 3'b110 :
                              (p1_lives >= 1) ? 3'b100 : 3'b000;
                
                // Rightmost 3 LEDs show P2 lives (LED2-LED0)
                LEDR[2:0] <= (p2_lives >= 3) ? 3'b111 :
                              (p2_lives >= 2) ? 3'b011 :
                              (p2_lives >= 1) ? 3'b001 : 3'b000;
                
                // Middle 4 LEDs off during gameplay
                LEDR[6:3] <= 4'b0000;
            end
            else if (menu_active) begin
                // All LEDs off in menu
                LEDR <= 10'b0000000000;
            end
            else begin
                // Default state (all off)
                LEDR <= 10'b0000000000;
            end
        end
    end

endmodule