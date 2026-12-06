module led_logic (
    input [2:0] state, //Game state
    input [1:0] hp, //Health
    input [15:0] sw,
    output reg [15:0] led
);
    always @(*) begin
        //Default all LEDs to OFF
        led = 16'h0000;

        //For skin selection, sw[15] has the highest priority while sw[6] has the lowest priority
        //Similar for led, led[15] has the highest priority while led[6] has the lowest priority
        if (sw[15])      led[15] = 1'b1;
        else if (sw[14]) led[14] = 1'b1;
        else if (sw[13]) led[13] = 1'b1;
        else if (sw[12]) led[12] = 1'b1;
        else if (sw[11]) led[11] = 1'b1;
        else if (sw[10]) led[10] = 1'b1;
        else if (sw[9])  led[9]  = 1'b1;
        else if (sw[8])  led[8]  = 1'b1;
        else if (sw[7])  led[7]  = 1'b1;
        else if (sw[6])  led[6]  = 1'b1;

        //For difficulty selection, sw[5] has the highest priority while sw[0] has the lowest priority
        //Similar for led, led[5] has the highest priority while led[0] has the lowest priority
        if (sw[5])      led[5] = 1'b1;
        else if (sw[4]) led[4] = 1'b1;
        else if (sw[3]) led[3] = 1'b1;
        else if (sw[2]) led[2] = 1'b1;
        else if (sw[1]) led[1] = 1'b1;
        else if (sw[0]) led[0] = 1'b1;

        //During game (1) or during game pause (3), overwrite LEDs 1 and 0 for Health
        if (state == 1 || state == 3) begin
            led[1:0] = (hp == 2) ? 2'b11 : (hp == 1) ? 2'b01 : 2'b00;
            //Two rightmost LEDs, is the hp 2?, yes, set both LED to ON, if not is hp 1?
            //yes, only the rightmost LED, led[0] is ON, else both OFF
        end
    end
endmodule