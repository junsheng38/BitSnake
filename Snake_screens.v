`timescale 1ns / 1ps

module Snake_screens (
    input clk,  
    input [12:0] pixel_index,
    input [2:0] state,
    input [3:0] skin_id,
    input fence_mode, poison_mode, gameover_hover, pause_hover,
    input [23:0] move_counter,
    input [7:0] hp_loss_flicker,
    input [1:0] current_direction,
    input [6:0] head_x, head_y, food_x, food_y, poison_x, poison_y,
    input [1791:0] flat_body_x, 
    input [1791:0] flat_body_y, 
    input [6:0] safe_length,
    input [9:0] score,       
    input [9:0] high_score,  
    output reg [15:0] pixel_data   
);

    // Game states
    localparam MENU     = 3'd0;
    localparam GAME     = 3'd1;
    localparam GAMEOVER = 3'd2;
    localparam PAUSE    = 3'd3;
    localparam GAMEWIN  = 3'd4;

    // Colours for skins and screens
    localparam BLACK     = 16'h0000;
    localparam WHITE     = 16'hFFFF;
    localparam RED       = 16'hF800;
    localparam GREEN     = 16'h07E0;
    localparam DARK_GRN  = 16'h05E0;
    localparam BLUE      = 16'h001F;
    localparam YELLOW    = 16'hFFE0;
    localparam CYAN      = 16'h07FF;
    localparam MAGENTA   = 16'hF81F;
    localparam DARK_GREY = 16'h2104; 
    localparam DIM_GREY  = 16'h8410; 
    localparam DEAD_BODY = 16'h051D; 
    localparam FENCE     = 16'h03FF; 

    // Use modulo and division to get x and y axis
    wire [6:0] x = pixel_index % 96;
    wire [5:0] y = pixel_index / 96;
    
    reg [6:0] body_x [0:255]; 
    reg [6:0] body_y [0:255];
        
    integer k;
    always @(*) begin
        for (k = 0; k < 256; k = k + 1) begin
            body_x[k] = flat_body_x[k*7 +: 7];
            body_y[k] = flat_body_y[k*7 +: 7];
        end
    end

    // Animation timers
    reg [23:0] timer = 0;
    always @(posedge clk) timer <= timer + 1;
    wire flash_fast = timer[20]; 
    wire flash_med  = timer[21]; 
    wire flash_slow = timer[22];

    // Skins
    reg [15:0] color_head, color_alt;
    always @(*) begin
        case(skin_id)
            15: begin color_head = RED;     color_alt = 16'hFC00;    end 
            14: begin color_head = MAGENTA; color_alt = 16'hFC00;    end 
            13: begin color_head = CYAN;    color_alt = GREEN;       end 
            12: begin color_head = 16'h780F;color_alt = MAGENTA;     end 
            11: begin color_head = YELLOW;  color_alt = RED;         end 
            10: begin color_head = 16'h551F;color_alt = 16'h0011;    end 
            9:  begin color_head = 16'hFC00;color_alt = 16'h8000;    end 
            8:  begin color_head = WHITE;   color_alt = BLUE;        end 
            7:  begin color_head = 16'hFF60;color_alt = 16'hBA20;    end 
            6:  begin color_head = CYAN;    color_alt = MAGENTA;     end 
            5:  begin color_head = WHITE;   color_alt = 16'hA514;    end 
            4:  begin color_head = 16'hF810;color_alt = 16'h8000;    end 
            3:  begin color_head = move_counter[22] ? CYAN : MAGENTA; 
                      color_alt = move_counter[22] ? MAGENTA : CYAN; end 
            2:  begin color_head = 16'h7BEF;color_alt = 16'h3186;    end 
            1:  begin color_head = 16'hFBE0;color_alt = BLACK;       end 
            0:  begin color_head = GREEN;   color_alt = 16'h0208;    end
            default: begin color_head = GREEN; color_alt = 16'h0208; end
        endcase
    end

    // BITSNAKE logo
    wire [60:0] logo_row [0:6];
    assign logo_row[0] = 61'b111110_00_00111100_00_11111_00_01111_00_110011_00_001100_00_110011_00_11111;
    assign logo_row[1] = 61'b110011_00_01101100_00_01110_00_11000_00_111011_00_011110_00_110110_00_11000;
    assign logo_row[2] = 61'b110011_00_00111111_00_01110_00_11000_00_111011_00_110011_00_111100_00_11000;
    assign logo_row[3] = 61'b111110_00_00001100_00_01110_00_01110_00_110111_00_111111_00_111000_00_11110;
    assign logo_row[4] = 61'b110011_00_00011000_00_01110_00_00011_00_110111_00_110011_00_111100_00_11000;
    assign logo_row[5] = 61'b110011_00_00110000_00_01110_00_00011_00_110011_00_110011_00_110110_00_11000;
    assign logo_row[6] = 61'b111110_00_00111100_00_01110_00_11110_00_110011_00_110011_00_110011_00_11111;

    // Drawing of snake
    reg head; reg eye;
    always @(*) begin
        head = 0; eye = 0;
        if ((state == GAME || state == PAUSE) && x >= head_x && x < head_x + 5 && y >= head_y && y < head_y + 5) begin
            if (current_direction == 0) begin // Facing up
                if (y == head_y && x == head_x + 2) head = 1; // Nose of snake head
                else if (y == head_y + 1 && x >= head_x + 1 && x <= head_x + 3) head = 1; // Mid of snake head
                else if (y >= head_y + 2) begin head = 1; if (y == head_y + 2 && (x == head_x + 1 || x == head_x + 3)) eye = 1; end //Bottom of snake head
            end else if (current_direction == 1) begin // Facing Down
                if (y == head_y + 4 && x == head_x + 2) head = 1;
                else if (y == head_y + 3 && x >= head_x + 1 && x <= head_x + 3) head = 1;
                else if (y <= head_y + 2) begin head = 1; if (y == head_y + 2 && (x == head_x + 1 || x == head_x + 3)) eye = 1; end
            end else if (current_direction == 2) begin // Facing Left
                if (x == head_x && y == head_y + 2) head = 1;
                else if (x == head_x + 1 && y >= head_y + 1 && y <= head_y + 3) head = 1;
                else if (x >= head_x + 2) begin head = 1; if (x == head_x + 2 && (y == head_y + 1 || y == head_y + 3)) eye = 1; end
            end else if (current_direction == 3) begin // Facing Right
                if (x == head_x + 4 && y == head_y + 2) head = 1;
                else if (x == head_x + 3 && y >= head_y + 1 && y <= head_y + 3) head = 1;
                else if (x <= head_x + 2) begin head = 1; if (x == head_x + 2 && (y == head_y + 1 || y == head_y + 3)) eye = 1; end
            end // Same logic for all 4 directions
        end
    end

    wire in_food = (state == GAME) && (x >= food_x && x < food_x + 5 && y >= food_y && y < food_y + 5);
    wire food_leaf = in_food && (y == food_y && x == food_x + 2); // Drawing of leaf
    wire food_body = in_food && !food_leaf && !((x==food_x || x==food_x+4) && (y==food_y || y==food_y+4)); // The 5x5 square except the 4 corners and the leaf part
    
    wire in_poison = (state == GAME) && (x >= poison_x && x < poison_x + 5 && y >= poison_y && y < poison_y + 5); 
    wire poison_body = in_poison && !((x==poison_x || x==poison_x+4) && (y==poison_y || y==poison_y+4)); // The 5x5 square except the corners
    wire poison_skull = in_poison && (y == poison_y + 2 && (x == poison_x + 1 || x == poison_x + 3)); // Eyes of the poison apple

    wire fence_wall = (x >= 9 && x <= 10) || (x >= 85 && x <= 86) || (y >= 9 && y <= 10) || (y >= 53 && y <= 54); // Draw 4 rectangles as electric fence
    wire [2:0] stripe_sum = x[2:0] + y[2:0] + timer[20:18]; // This and next line make the diagonal line across the rectangle on the fence
    wire electric_stripe = (stripe_sum < 3);

    reg snake_body, body_center;
    reg [1:0] body_stripe; 
    
    // Snake body loop
    integer j;
    always @(*) begin
        snake_body = 0; body_center = 0; body_stripe = 0;
        if (state == GAME || state == PAUSE) begin
            for (j = 1; j < 40; j = j + 1) begin // Max length
                if (j < safe_length) begin
                    if (x >= body_x[j*5] + 1 && x < body_x[j*5] + 4 && y >= body_y[j*5] + 1 && y < body_y[j*5] + 4) begin 
                        snake_body = 1; body_stripe = j[1:0]; 
                        if (x == body_x[j*5] + 2 && y == body_y[j*5] + 2) body_center = 1; // Swap colours of snake body
                    end
                end
            end
        end
    end
    
    wire [15:0] center_color = (body_stripe[0] ? color_head : color_alt);

    reg [17:0] menu_timer = 0; reg [8:0] menu_snake_x = 0; 
    always @(posedge clk) begin
        menu_timer <= menu_timer + 1;
        if (state == MENU && menu_timer == 0) menu_snake_x <= (menu_snake_x > 140) ? 0 : menu_snake_x + 1;
    end
    wire menu_snake_head = (x == menu_snake_x + 3 && y == 38) || (x == menu_snake_x + 2 && y >= 37 && y <= 39) || (x == menu_snake_x + 1 && y >= 36 && y <= 40) || (x == menu_snake_x && y >= 35 && y <= 41);
    wire menu_snake_eye = (x == menu_snake_x + 1 && (y == 37 || y == 39));
    wire [8:0] menu_snake_dist = (menu_snake_x > x) ? (menu_snake_x - x) : 0;
    wire menu_snake_body = (y >= 37 && y <= 39) && (menu_snake_dist > 0 && menu_snake_dist <= 35);
    wire [15:0] menu_snake_color = ((menu_snake_dist/6) % 2 == 0) ? color_alt : color_head;

    // Dead snake for Game Over screen
    wire [6:0] dead_snake_x = flash_fast ? (x + 1) : x; 
    wire dead_head   = (y >= 20 && y <= 32) && (dead_snake_x >= 38 && dead_snake_x <= 58) && !((y<22 && dead_snake_x<41) || (y<22 && dead_snake_x>55) || (y>30 && dead_snake_x<41) || (y>30 && dead_snake_x>55)); 
    wire left_x      = ((dead_snake_x==43 || dead_snake_x==45) && (y==24 || y==26)) || (dead_snake_x==44 && y==25);
    wire right_x     = ((dead_snake_x==51 || dead_snake_x==53) && (y==24 || y==26)) || (dead_snake_x==52 && y==25);
    wire dead_mouth  = (y == 29) && (dead_snake_x >= 45 && dead_snake_x <= 51);
    wire dead_tongue_base  = (dead_snake_x == 48 && y >= 30 && y <= 32);
    wire dead_tongue_left  = timer[19] && ((dead_snake_x == 47 && y == 33) || (dead_snake_x == 46 && y == 34));
    wire dead_tongue_right = !timer[19] && ((dead_snake_x == 49 && y == 33) || (dead_snake_x == 50 && y == 34));
    wire dead_body   = (y >= 33 && y <= 38) && (dead_snake_x >= 35 && dead_snake_x <= 61); 

    // Happy snake for You Win screen
    wire [5:0] happy_snake_y = flash_slow ? (y + 1) : y; 
    wire happy_head_base = (happy_snake_y >= 22 && happy_snake_y <= 30 && x >= 40 && x <= 56);
    wire happy_head_top  = (happy_snake_y >= 20 && happy_snake_y <= 21 && x >= 42 && x <= 54);
    wire happy_head_bottom  = (happy_snake_y >= 31 && happy_snake_y <= 32 && x >= 42 && x <= 54);
    wire happy_head      = happy_head_base || happy_head_top || happy_head_bottom;
    wire happy_eye       = (happy_snake_y == 24 || happy_snake_y == 25) && (x == 44 || x == 45 || x == 51 || x == 52); 
    wire happy_blush     = (happy_snake_y == 27 || happy_snake_y == 28) && (x == 41 || x == 42 || x == 54 || x == 55); 
    wire happy_smile     = (happy_snake_y == 28 && x >= 46 && x <= 50) || (happy_snake_y == 27 && (x == 45 || x == 51));
    wire happy_body      = (happy_snake_y >= 33 && happy_snake_y <= 38) && (x >= 35 && x <= 61); 

    // Game Over & You Win screen side animation
    wire is_warning_tape = (x <= 5 || x >= 90) && (((x + y + timer[20:18]) % 8) < 4);
    wire is_confetti = (x <= 6 || x >= 89) && (((y + timer[20:18] + x[2:0]*3) % 16) < 4);
    wire [15:0] confetti_color = x[2] ? MAGENTA : CYAN; 

    // On screen button on pause/gameover screens
    localparam BTN_Y_MIN       = 44; 
    localparam BTN_Y_MAX       = 59;
    localparam BTN_Y_INNER_MIN = 46; 
    localparam BTN_Y_INNER_MAX = 57;
    
    localparam L_BTN_X_MIN = 10;
    localparam L_BTN_X_MAX = 44;
    localparam C_BTN_X_MIN = 31;
    localparam C_BTN_X_MAX = 65;
    localparam R_BTN_X_MIN = 52;
    localparam R_BTN_X_MAX = 86;
    
    // HOME Button (Left - Pause and GameOver Screen)
    wire in_home_btn = (x >= L_BTN_X_MIN && x <= L_BTN_X_MAX && y >= BTN_Y_MIN && y <= BTN_Y_MAX);
    wire home_btn_border = in_home_btn && (x < L_BTN_X_MIN + 2 || x > L_BTN_X_MAX - 2 || y < BTN_Y_INNER_MIN || y > BTN_Y_INNER_MAX);
    wire home_icon_left = in_home_btn && ((y == 48 && x == 27) || (y == 49 && x >= 26 && x <= 28) || (y == 50 && x >= 25 && x <= 29) || 
                                          (y == 51 && x >= 24 && x <= 30) || (y == 52 && x >= 23 && x <= 31) || 
                                          (y >= 53 && y <= 56 && x >= 24 && x <= 30 && !(y >= 54 && x >= 26 && x <= 28)));
    
    // HOME Button (Center - Win Screen)
    wire in_center_home_btn = (x >= C_BTN_X_MIN && x <= C_BTN_X_MAX && y >= BTN_Y_MIN && y <= BTN_Y_MAX);
    wire center_home_btn_border = in_center_home_btn && (x < C_BTN_X_MIN + 2 || x > C_BTN_X_MAX - 2 || y < BTN_Y_INNER_MIN || y > BTN_Y_INNER_MAX);
    wire home_icon_center = in_center_home_btn && ((y == 48 && x == 48) || (y == 49 && x >= 47 && x <= 49) || (y == 50 && x >= 46 && x <= 50) || 
                                                   (y == 51 && x >= 45 && x <= 51) || (y == 52 && x >= 44 && x <= 52) || 
                                                   (y >= 53 && y <= 56 && x >= 45 && x <= 51 && !(y >= 54 && x >= 47 && x <= 49)));
    
    // PLAY Button (Right - Pause and GameOver Screen)
    wire in_play_btn = (x >= R_BTN_X_MIN && x <= R_BTN_X_MAX && y >= BTN_Y_MIN && y <= BTN_Y_MAX);
    wire play_btn_border = in_play_btn && (x < R_BTN_X_MIN + 2 || x > R_BTN_X_MAX - 2 || y < BTN_Y_INNER_MIN || y > BTN_Y_INNER_MAX);
    wire play_icon_right = in_play_btn && ((x >= 65 && x <= 66 && y >= 47 && y <= 55) || (x >= 67 && x <= 68 && y >= 48 && y <= 54) || 
                                           (x >= 69 && x <= 70 && y >= 49 && y <= 53) || (x >= 71 && x <= 72 && y >= 50 && y <= 52) || (x == 73 && y == 51));
    wire pause_icon = (y >= 24 && y <= 36) && ((x >= 42 && x <= 44) || (x >= 52 && x <= 54)); // Pause icon in the middle

    //Writing of texts using JB font rom 
    wire [6:0] text_shift_x = (y >= 23 && y <= 30 && x >= 3) ? x - 3 : x;
    wire [3:0] letter_index = text_shift_x / 6; 
    wire [2:0] pixel_in_letter = text_shift_x % 6;
    reg [6:0] letter_hex; reg [3:0] letter_row; 
    wire [15:0] font_pixels; 
    JB_font_rom Font (.char_code(letter_hex), .row(letter_row), .rom_data(font_pixels));

    always @(*) begin
        letter_hex = 7'h20; letter_row = 0;
        if (state == MENU) begin 
            // "HIGH SCORE"
            if (y >= 14 && y <= 21 && letter_index >= 3 && letter_index <= 12) begin
                letter_row = y - 14;
                case(letter_index) 3:letter_hex=7'h48; 4:letter_hex=7'h49; 5:letter_hex=7'h47; 6:letter_hex=7'h48; 8:letter_hex=7'h53; 9:letter_hex=7'h43; 10:letter_hex=7'h4F; 11:letter_hex=7'h52; 12:letter_hex=7'h45; default:letter_hex=7'h20; endcase
            end else if (y >= 23 && y <= 30 && letter_index >= 6 && letter_index <= 8) begin
                letter_row = y - 23;
                case(letter_index) 6: letter_hex = 7'h30 + ((high_score/100)%10); 7: letter_hex = 7'h30 + ((high_score/10)%10); 8: letter_hex = 7'h30 + (high_score%10); default:letter_hex=7'h20; endcase
            // "> START GAME"
            end else if (y >= 51 && y <= 58 && letter_index >= 2 && letter_index <= 13) begin
                letter_row = y - 51;
                case(letter_index) 2:letter_hex=7'h3E; 4:letter_hex=7'h53; 5:letter_hex=7'h54; 6:letter_hex=7'h41; 7:letter_hex=7'h52; 8:letter_hex=7'h54; 10:letter_hex=7'h47; 11:letter_hex=7'h41; 12:letter_hex=7'h4D; 13:letter_hex=7'h45; default:letter_hex=7'h20; endcase
            end
        end else if (state == GAMEOVER || state == GAMEWIN) begin
            if (y >= 8 && y <= 15) begin 
                letter_row = y - 8;
                // "GAME OVER" or "YOU WIN"
                if (state == GAMEOVER) case(letter_index) 3:letter_hex=7'h47; 4:letter_hex=7'h41; 5:letter_hex=7'h4D; 6:letter_hex=7'h45; 8:letter_hex=7'h4F; 9:letter_hex=7'h56; 10:letter_hex=7'h45; 11:letter_hex=7'h52; default:letter_hex=7'h20; endcase
                else case(letter_index) 4:letter_hex=7'h59; 5:letter_hex=7'h4F; 6:letter_hex=7'h55; 8:letter_hex=7'h57; 9:letter_hex=7'h49; 10:letter_hex=7'h4E; default:letter_hex=7'h20; endcase
            end
        end
    end

    // Final Pixel Renderer
    always @(posedge clk) begin
        pixel_data <= BLACK; // Default Background
        
        if (state == MENU) begin // Main Menu Screen
            if (x == 0 || x == 95 || y == 0 || y == 63 || y == 12) pixel_data <= MAGENTA; // Draw the purple border
            else if ((y == 48 || y == 61) && x >= 9 && x <= 86)    pixel_data <= flash_slow ? WHITE : DIM_GREY; // Draw the flashing Start Game box
            else if ((x == 9 || x == 86) && y >= 48 && y <= 61)    pixel_data <= flash_slow ? WHITE : DIM_GREY; 
            else if (menu_snake_eye)                               pixel_data <= BLACK; //Animated snake in the middle slithering from left to right
            else if (menu_snake_head)                              pixel_data <= color_head; // Skin selection based on 4-bit ID input
            else if (menu_snake_body)                              pixel_data <= menu_snake_color; // Snake body colour change according to sw
            else if (y >= 2 && y <= 8 && x >= 17 && x <= 77 && logo_row[y - 2][77 - x]) pixel_data <= flash_med ? YELLOW : GREEN; // Draw BITSNAKE logo and flash between yollow and green
            else if (font_pixels[5 - pixel_in_letter]) begin // Draw 'High Score' and '>Start Game' 
                if (y >= 14 && y <= 21)      pixel_data <= CYAN;     
                else if (y >= 23 && y <= 30) pixel_data <= YELLOW; 
                else if (y >= 51 && y <= 58) pixel_data <= WHITE; 
            end
        end 
        
        else if (state == GAME || state == PAUSE) begin // Game Screen and Pause Screen
            if (x == 0 || x == 95 || y == 0 || y == 63) pixel_data <= WHITE; // Game border
            
            else if (state == PAUSE && in_home_btn) begin //Pause screen on top for priority
                if (pause_hover == 0 && home_btn_border) pixel_data <= MAGENTA; // Selected button border
                else if (home_icon_left)                 pixel_data <= WHITE; // Icon colours
                else                                     pixel_data <= DARK_GREY; // Button background
            end 
            else if (state == PAUSE && in_play_btn) begin
                if (pause_hover == 1 && play_btn_border) pixel_data <= MAGENTA; // Same as above 
                else if (play_icon_right)                 pixel_data <= GREEN; // DIfference in icon colour 
                else                                      pixel_data <= DARK_GREY; 
            end
            else if (state == PAUSE && pause_icon)        pixel_data <= 16'hA11F; // Purple pause icon in the middle
            else if (state == PAUSE && (x[0] ^ y[0]))     pixel_data <= BLACK; // Checkerboard and dimming for paused screen
            // Colouring of everything
            else if (fence_mode && fence_wall)            pixel_data <= electric_stripe ? FENCE : WHITE;
            else if (eye)                                 pixel_data <= BLACK; 
            else if (head)                                pixel_data <= color_head; 
            else if (snake_body)                          pixel_data <= body_center ? center_color : color_alt;
            else if (food_leaf)                           pixel_data <= GREEN; 
            else if (food_body)                           pixel_data <= RED; 
            else if (poison_mode && poison_skull)         pixel_data <= GREEN; 
            else if (poison_mode && poison_body)          pixel_data <= MAGENTA; 
        end 
        
        else if (state == GAMEOVER) begin 
            // Red Game Over Border
            if (x == 0 || x == 95 || y == 0 || y == 63) pixel_data <= RED; 
                    
            // Buttons overlay on top of the game
            else if (in_home_btn) begin 
                if (gameover_hover == 0 && home_btn_border) pixel_data <= MAGENTA; 
                else if (home_icon_left)                    pixel_data <= WHITE; 
                else                                        pixel_data <= DARK_GREY; 
            end 
            else if (in_play_btn) begin 
                if (gameover_hover == 1 && play_btn_border) pixel_data <= MAGENTA; 
                else if (play_icon_right)                   pixel_data <= GREEN;  
                else                                        pixel_data <= DARK_GREY; 
            end
                    
            // Text and animations overlay on top of the game
            else if (font_pixels[5 - pixel_in_letter] && y >= 8 && y <= 15)       pixel_data <= RED; 
            else if (is_warning_tape && y > 15 && y < 44)                         pixel_data <= RED; 
           
            // Animated snake
            else if (left_x || right_x || dead_mouth)                             pixel_data <= BLACK; 
            else if (dead_tongue_base || dead_tongue_left || dead_tongue_right)   pixel_data <= RED; 
            else if (dead_head)                                                   pixel_data <= GREEN; 
            else if (dead_body)                                                   pixel_data <= DEAD_BODY;
            
            // Ensure any food/poison left on the board still renders behind the text
            else if (food_leaf)                           pixel_data <= GREEN; 
            else if (food_body)                           pixel_data <= RED; 
            else if (poison_mode && poison_skull)         pixel_data <= GREEN; 
            else if (poison_mode && poison_body)          pixel_data <= MAGENTA; 
        end
        
        else if (state == GAMEWIN) begin 
            if (x == 0 || x == 95 || y == 0 || y == 63) pixel_data <= flash_slow ? MAGENTA : GREEN; // Flashing Border
            
            else if (in_center_home_btn) begin // Button to go back to Main screen
                if (center_home_btn_border) pixel_data <= flash_med ? MAGENTA : CYAN; 
                else if (home_icon_center)  pixel_data <= WHITE; 
                else                        pixel_data <= DARK_GREY; 
            end
            
            // Colouring of everything on You Win Screen
            else if (happy_eye || happy_smile) pixel_data <= BLACK; 
            else if (happy_blush)              pixel_data <= RED; 
            else if (happy_head)               pixel_data <= GREEN; 
            else if (happy_body)               pixel_data <= DARK_GRN; 
            else if (is_confetti && y > 15 && y < 44)                                 pixel_data <= confetti_color; 
            else if (font_pixels[5 - pixel_in_letter] && y >= 8 && y <= 15) pixel_data <= flash_med ? WHITE : YELLOW; 
        end
    end
endmodule
