module switch_logic (
    input [15:0] sw,
    output reg c_speed, c_poison, c_fence, c_invert, c_hardcore,
    //These correspond to increase speed, poison apples, electric fence, inverted controls 
    //and hardcore mode whihc makes the user have one health
    output [3:0] skin_id
);
    //Difficulty Encoder
    always @(*) begin
        if (sw[5])      begin c_speed = 1; c_poison = 1; c_fence = 1; c_invert = 1; c_hardcore = 1; end 
        else if (sw[4]) begin c_speed = 1; c_poison = 0; c_fence = 0; c_invert = 1; c_hardcore = 0; end 
        else if (sw[3]) begin c_speed = 1; c_poison = 1; c_fence = 1; c_invert = 0; c_hardcore = 0; end 
        else if (sw[2]) begin c_speed = 1; c_poison = 0; c_fence = 1; c_invert = 0; c_hardcore = 0; end 
        else if (sw[1]) begin c_speed = 1; c_poison = 1; c_fence = 0; c_invert = 0; c_hardcore = 0; end 
        else if (sw[0]) begin c_speed = 1; c_poison = 0; c_fence = 0; c_invert = 0; c_hardcore = 0; end 
        else            begin c_speed = 0; c_poison = 0; c_fence = 0; c_invert = 0; c_hardcore = 0; end 
    end
    //sw[5] has the highest priority
    //sw[5] has higher speed, poison apples, electric fence, inverted controls 
    //and hardcore mode which makes the user have one health
    //sw[4] has second priority, where there will be increased speed and inverted cointrols
    //sw[3] has increased speed, poision apples and electric fence
    //sw[2] has increased speed and electric fence
    //sw[1] has increased speed and poison apples
    //sw[0] has increased  speed
    

    //Skin ID Encoder
    assign skin_id = sw[15] ? 10 : sw[14] ? 9 : sw[13] ? 8 : sw[12] ? 7 :
                     sw[11] ? 6 : sw[10] ? 5 : sw[9]  ? 4 : sw[8]  ? 3 :
                     sw[7]  ? 2 : sw[6]  ? 1 : 0;
    //The siwtch that is ON will correspond to the skin_id in graphics.v which will change the color of the snake head
    
endmodule