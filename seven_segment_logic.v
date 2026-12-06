module seven_segment_logic (
    input clk,
    input [2:0] state, //Game state
    input signed [9:0] score,
    input signed [9:0] high_score,
    output reg [7:0] score_seg,
    output reg [3:0] score_an
);

    //All these are timers and multiplexing
    //Multiplexing rapidly cycles through each display digit one by one so fast that your eyes see them all as being on at once.
    reg [25:0] flash_counter = 0;
    always @(posedge clk) flash_counter <= flash_counter + 1;
    reg [16:0] an_count = 0;
    //A 17-bit timer just slows the 100?MHz clock down to human-visible speed so the display updates smoothly instead of blurring.
    always @(posedge clk) an_count <= an_count + 1;
    //Used to cycle through the 4 anodes very fast.
    wire [1:0] digit_sel = an_count[16:15]; 
    //Uses the top bits of the timer to choose which anode to show
    
    //All these are score selction logic
    wire signed [9:0] target_score = (state == 0) ? high_score : //Menu
    //In menu mode, show the highscore
    (state == 2 && flash_counter[25]) ? high_score : // Gameover
    //In gameover mode, toggle the high score on and off to make it flash
    (state == 4) ? high_score : // Gamewin
    //In gamewin mode, show high score if won
    score;
    //Else show the current game score
    wire [9:0] abs_score = (target_score < 0) ? -target_score : target_score;
    //Gets the positive (absolute) value of the score for easier math.
    
    //All these are digit extraction
    wire [3:0] ones = abs_score % 10;
    wire [3:0] tens = (abs_score / 10) % 10;
    wire [3:0] huns = (abs_score / 100) % 10;
    //Number in the hundreds place
    reg [3:0] current_digit;

    //All these are anode selection
    always @(*) begin
        case(digit_sel)
        //Checks which anode the fast timer is currently selecting.
            2'b00: begin score_an = 4'b1110; current_digit = ones; end
            //For the ones place, the rightmost anode (an0) is ON
            2'b01: begin 
            //For the tens place
                score_an = 4'b1101; 
                //an1 is ON
                if (target_score < 0 && abs_score < 10) current_digit = 4'hA; 
                //If the score is negative and lower than 10, the tens place is a negative sign
                else current_digit = tens; 
                //If the score is positive, display the tens value
            end
            2'b10: begin 
            //For the hundreds place
                score_an = 4'b1011; 
                //an2 is ON
                if (target_score < 0 && abs_score >= 10 && abs_score < 100) current_digit = 4'hA; 
                //If the score is negative, bigger than 10 but less than 100, the hundreds place is
                //a negative sign
                else current_digit = huns; 
                //If the score is positive, display the hundreds value
            end
            2'b11: begin 
            //For the fourth anode, when the score is hundred but negative
                score_an = 4'b0111; 
                //an3 is ON
                if (target_score < 0 && abs_score >= 100) current_digit = 4'hA; 
                //If the score is negative and bigger than 100, an3 will display a negative sign
                else current_digit = 4'hF; 
                //Else, an3 is blank
            end 
        endcase
        if (an_count[14:11] == 0) begin
        //[14:11] is the blanking zone
        //Checking bits [14:11] ensures the display stays off for exactly 2,048 ticks, ending when bit?11 flips
            score_an = 4'b1111; 
            //Set all anodes to OFF
        end
    end
 
    //All these are segment decoding
    //Converts the numbers or minus sign to signals to light up the anodes
    always @(*) begin
        if (current_digit == 4'hF) score_seg = 8'b11111111;
        //If the current digit is blank, all segments are off
        else if (current_digit == 4'hA) score_seg = 8'b10111111;
        //Else if the current digit is minus sign,segments display a minus sign
        else if (digit_sel == 2'b10 && huns == 0) score_seg = 8'b11111111;
        //Else if we are at hundreds digit and it is zero, turn the hundreds place off
        else if (digit_sel == 2'b01 && huns == 0 && tens == 0) score_seg = 8'b11111111;
        //If both hundreds and tens are zero, turn both of them off
        else begin
            case (current_digit)
            //If its not minus sign, check which number it is and the segment will light up for the
            //respective number
                4'd0: score_seg = 8'b11000000; 4'd1: score_seg = 8'b11111001;
                4'd2: score_seg = 8'b10100100; 4'd3: score_seg = 8'b10110000;
                4'd4: score_seg = 8'b10011001; 4'd5: score_seg = 8'b10010010;
                4'd6: score_seg = 8'b10000010; 4'd7: score_seg = 8'b11111000;
                4'd8: score_seg = 8'b10000000; 4'd9: score_seg = 8'b10010000;
                default: score_seg = 8'b11111111;
                //Everything is off
            endcase
        end
        if (an_count[14:11] == 0) begin
        //[14:11] is the blanking zone
        //Checking bits [14:11] ensures the display stays off for exactly 2,048 ticks, ending when bit?11 flips
            score_seg = 8'b11111111;
            //
        end
    end
endmodule
