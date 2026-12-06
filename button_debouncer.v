module button_debouncer (
    //What does button_debouncer do
    //It filters out the rapid, mechanical bounces of a physical button so the digital 
    //circuit only sees one clean press instead of multiple accidental clicks.
    input clk,       //100 MHz clock
    input btn_in,    //Bouncy, asynchronous physical button
    output reg btn_clean = 0 //outputs the stable button signal and ensures it starts at 0.
);

    //Two-Stage Synchronizer
    //This catches the raw signal and aligns it safely to the 100MHz clock
    reg sync_0 = 0;
    reg sync_1 = 0;
    //2 sync cause The first register might glitch, so the second gives the signal time to stabilize.

    always @(posedge clk) begin
        sync_0 <= btn_in;
        sync_1 <= sync_0;  // sync_1 is now completely safe to use
    end
    //It passes the raw button signal through two sequential registers to safely 
    //align it with the system clock and prevent unpredictable voltage glitches.

    //Debounce Timer
    reg [19:0] counter = 0;

    always @(posedge clk) begin
        //Compare the safe synchronized signal against our official output
        if (sync_1 == btn_clean) begin //Checks if the input matches the output.
            counter <= 0; //Signal is stable, keep timer at zero
        end else begin
            counter <= counter + 1; // Signal changed, start counting!
            
            //If it stays changed for ~10.4ms
            if (counter == 20'hFFFFF) begin //FFFFF is 1,048,575 but at 100MHz, counting this high takes roughly 10.48 ms.
                btn_clean <= sync_1; //Trust the new state
                counter <= 0; //Reset the timer back to 0 now that the state has been successfully updated.
            end
        end
    end

endmodule