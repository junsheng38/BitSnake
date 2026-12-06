module button_edge_detector (
    //Converts a sustained button press into a single, one-clock-cycle pulse 
    //so that the button registers the input exactly once.
    input clk,
    input btn_clean,
    output pulse_out
);
    reg last_state = 0;
    
    always @(posedge clk) begin
        last_state <= btn_clean;
        //On the clock tick, it saves the current btn_clean state into last_state for the next cycle.
        //<= is a non-blocking assignment.
    end
    
    assign pulse_out = btn_clean && ~last_state;
    //Drives pulse_out high (1) only when the button is currently pressed (btn_clean), 
    //but wasn't pressed during the previous clock cycle (~last_state).
    
endmodule
