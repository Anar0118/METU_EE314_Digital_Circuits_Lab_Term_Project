module seven_seg_vga(
    input  wire [3:0] digit,        // 0..9
    input  wire [9:0] hcnt,         // 0..639
    input  wire [9:0] vcnt,         // 0..479
    input  wire [9:0] X0,           // top‐left X of this digit box
    input  wire [9:0] Y0,           // top‐left Y of this digit box
	 input  wire       g_select,
    output wire       seg_on        // high if pixel should be colored (segment on)
);
    //–––––––––––––––––––––––––––––––––––––
    // Seven‐segment layout:
    //    –––a–––        each segment has “thickness” T and “length” L.
    //   |      |
    //  f|      |b
    //   |      |
    //    –––g–––
    //   |      |
    //  e|      |c
    //   |      |
    //    –––d–––
    //–––––––––––––––––––––––––––––––––––––

    localparam T = 4;    // segment thickness in pixels
    localparam L = 20;   // segment length in pixels (so total digit box is roughly (L + 2*T) high)

    // Determine whether (hcnt, vcnt) is in segment “a” for this digit:
    wire a_on = (hcnt >= (X0 +   T) && hcnt < (X0 +   T + L)   && 
                 vcnt >= (Y0 +    0) && vcnt < (Y0 +    T));

    wire b_on = (hcnt >= (X0 +   T + L) && hcnt < (X0 + 2*T + L) && 
                 vcnt >= (Y0 +    T)   && vcnt < (Y0 +   T + L));

    wire c_on = (hcnt >= (X0 +   T + L) && hcnt < (X0 + 2*T + L) && 
                 vcnt >= (Y0 +   2*T + L) && vcnt < (Y0 + 2*T + 2*L));

    wire d_on = (hcnt >= (X0 +   T)   && hcnt < (X0 +   T + L) && 
                 vcnt >= (Y0 + 2*T + 2*L) && vcnt < (Y0 + 3*T + 2*L));

    wire e_on = (hcnt >= (X0 +    0) && hcnt < (X0 +   T) && 
                 vcnt >= (Y0 +   2*T + L) && vcnt < (Y0 + 3*T + 2*L));

    wire f_on = (hcnt >= (X0 +    0) && hcnt < (X0 +   T) && 
                 vcnt >= (Y0 +    T)   && vcnt < (Y0 +   T + L));

    wire g_on = (hcnt >= (X0 +   T) && hcnt < (X0 +   T + L) && 
                 vcnt >= (Y0 +   T + L) && vcnt < (Y0 + 2*T + L));
					  
	 wire g_on_for_g = (hcnt >= (X0 +   T + L/(2)) && hcnt < (X0 +   T + L) && 
                 vcnt >= (Y0 +   T + L) && vcnt < (Y0 + 2*T + L));

    // Now, for each digit (0..9), decide which segments are lit:
    reg seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g;
    always @(*) begin
        {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'd0;
        case (digit)
            4'd0: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_1_1_1_1_0;  // “0”
            4'd1: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b0_1_1_0_0_0_0;  // “1”
            4'd2: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_0_1_1_0_1;  // “2”
            4'd3: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_1_1_0_0_1;  // “3”
            4'd4: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b0_1_1_0_0_1_1;  // “4”
            4'd5: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_0_1_1_0_1_1;  // “5”
            4'd6: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_0_1_1_1_1_1;  // “6”
            4'd7: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_1_0_0_0_0;  // “7”
            4'd8: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_1_1_1_1_1;  // “8”
            4'd9: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_1_1_0_1_1;  // “9”
				4'd10: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b1_1_0_0_1_1_1;  // “P”
            default: {seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g} = 7'b0;
        endcase
    end

    assign seg_on = (seg_a & a_on) |
                    (seg_b & b_on) |
                    (seg_c & c_on) |
                    (seg_d & d_on) |
                    (seg_e & e_on) |
                    (seg_f & f_on) |
                    (seg_g & ((~g_select & g_on) | (g_select & g_on_for_g)));
endmodule
