`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.03.2026 15:48:51
// Design Name: 
// Module Name: button_logic
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module button_logic(
    //combine button_edge_detector and button_debouncer together and give logic to the buttons
    //button debouncer first then button_edge_detector
    //know exactly when a button is being held down (clean)
    //one-cycle trigger for when it was just clicked (pulse)
    input clk,
    input btnC, btnU, btnD, btnL, btnR,
    output cleanC, cleanU, cleanD, cleanL, cleanR,//Steady signal while the button is held.
    output pulseC, pulseU, pulseD, pulseL, pulseR //A one-cycle pulse the exact moment it is pressed.
);
    // Debouncers
    button_debouncer dbC (.clk(clk), .btn_in(btnC), .btn_clean(cleanC));
    //Creates a debouncer (dbC) to convert the raw center button into a clean signal.
    //clean signal - a stable, reliable digital input (a solid 0 or 1) that has all the
    //mechanical bouncing filtered out.
    button_debouncer dbU (.clk(clk), .btn_in(btnU), .btn_clean(cleanU));
    button_debouncer dbD (.clk(clk), .btn_in(btnD), .btn_clean(cleanD));
    button_debouncer dbL (.clk(clk), .btn_in(btnL), .btn_clean(cleanL));
    button_debouncer dbR (.clk(clk), .btn_in(btnR), .btn_clean(cleanR));

    // Edge Detectors
    button_edge_detector edC (.clk(clk), .btn_clean(cleanC), .pulse_out(pulseC));
    //It takes the steady cleanC signal and converts it into a one-clock-cycle pulseC.
    button_edge_detector edU (.clk(clk), .btn_clean(cleanU), .pulse_out(pulseU));
    button_edge_detector edD (.clk(clk), .btn_clean(cleanD), .pulse_out(pulseD));
    button_edge_detector edL (.clk(clk), .btn_clean(cleanL), .pulse_out(pulseL));
    button_edge_detector edR (.clk(clk), .btn_clean(cleanR), .pulse_out(pulseR));
endmodule
