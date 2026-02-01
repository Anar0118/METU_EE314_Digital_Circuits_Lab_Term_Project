module bot_controller (
    input clk,
    input reset,
    input play_active,
    input [3:0] rnd,            // From LFSR
    output reg btn_left,
    output reg btn_right,
    output reg btn_attack
);

    // Frame delay to reduce bot action frequency
    reg [5:0] frame_count;      // up to 63
    reg [1:0] bot_action;

    wire [1:0] rnd_reduced;
    assign rnd_reduced = rnd[1:0];

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            frame_count <= 6'd0;
            bot_action  <= 2'd0;
        end else if (play_active) begin
            if (frame_count == 6'd30) begin
                frame_count <= 6'd0;
                bot_action  <= rnd_reduced;  // choose new action every 30 frames
            end else begin
                frame_count <= frame_count + 6'd1;
            end
        end else begin
            frame_count <= 6'd0;
        end
    end

    // Map action: 0 = idle, 1 = move left, 2 = move right, 3 (remapped) = attack
    always @(*) begin
        btn_left   = 0;
        btn_right  = 0;
        btn_attack = 0;

        case (bot_action)
            2'd0: ;                 // Do nothing (IDLE)
            2'd1: btn_left   = 1;   // Move left
            2'd2: btn_right  = 1;   // Move right
            default: btn_attack = 1; // Attack
        endcase
    end

endmodule
