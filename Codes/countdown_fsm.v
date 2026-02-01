module countdown_fsm (
  input        clk,      // 60 Hz
  input        reset,
  input        start,    // pulse when menu ends
  output reg [5:0] temp,
  output reg [1:0] cd_value, // 0="3",1="2",2="1",3="GO"
  output       active
);
  // duration of each stage in frames (60 frames = 1 sec)
  localparam DUR = 60;

  reg [5:0] timer;    // needs to count up to DUR
  reg       running;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        running  <= 1'b0;
        timer    <= 0;
        cd_value <= 2'd0;
        temp     <= 0;
    end 
    else begin
        if (start && !running) begin
            // Start the countdown
            running  <= 1'b1;
            timer    <= 0;
            cd_value <= 2'd0;
            temp     <= 0;
        end
        else if (running) begin
            if (timer == DUR-1) begin
                // Current countdown value completed
                timer <= 0;
                if (cd_value == 2'd3) begin
                    // "GO" phase completed
                    running <= 1'b0;
                    temp <= 0;  // Reset temp when done
                end 
                else begin
                    // Move to next countdown value (3->2->1->GO)
                    cd_value <= cd_value + 2'd1;
                end
            end 
            else begin
                // Counting frames for current value
                timer <= timer + 6'd1;
                
                // Count temp only during "GO" phase
                if (cd_value == 2'd3 && temp < DUR-1) begin
                    temp <= temp + 6'd1;
                end
            end
        end
    end
end

assign active = running;
  
endmodule