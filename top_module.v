`timescale 1ns / 1ps

module top_module (
    input clk,                 
    input btnC, btnU, btnD, btnL, btnR, 
    input [15:0] sw,                 // sw[5:0] = difficulty, sw[15:6] = snake skin
    output [7:0] seg,                // 7-segment display (7 segments + 1 DP)
    output [3:0] an,                 
    output [15:0] led,               
    output [7:0] JB,                 // OLED Screen 1 (Game)
    output [7:0] JA                  // OLED Screen 2 (HUD)
);

    // 1. Create the slow clock signal from 100Mhz to 6.25Mhz
    reg [3:0] clk_div = 0;
    reg clk_6_25mhz_raw = 0; 
    
    always @(posedge clk) begin
        if (clk_div == 7) begin
            clk_6_25mhz_raw <= ~clk_6_25mhz_raw;   // Flip the slow clock every 8 ticks
            clk_div <= 0;
        end else begin
            clk_div <= clk_div + 1;
        end
    end
    
    // Put the slow clock onto the FPGA's Clock highway using BUFG
    wire clk_6_25mhz;
    BUFG clock_buffer (
        .I(clk_6_25mhz_raw),  // Raw divided clock in 
        .O(clk_6_25mhz)       // Clean global clock out
    );

    // 2. GAME STATE & REGISTERS
    localparam UP = 2'b00, DOWN = 2'b01, LEFT = 2'b10, RIGHT = 2'b11;
    localparam MENU = 0, GAME = 1, GAMEOVER = 2, PAUSE = 3, GAMEWIN = 4;

    reg [2:0] state = MENU;                           // Game starts at main menu upon turning on
    reg signed [9:0] score = 0; 
    reg signed [9:0] high_score = 0; 

    reg [1:0] current_dir = RIGHT;                    // Direction of snake animation
    reg [6:0] head_x = 48, head_y = 32; 
    reg [6:0] body_x [0:255]; 
    reg [6:0] body_y [0:255];
    
    reg [1:0] hp = 2;                                 // Full hitpoints
    reg gameover_sel = 0, pause_sel = 0; 
    reg [7:0] hit_flicker = 0; 

    wire [6:0] food_x, food_y;                        // Apple position
    wire [6:0] poison_x, poison_y;                    // Poison apple position
    reg [6:0] safe_length = 6;

    // Array Flattening for the Renderer
    wire [1791:0] flat_body_x;
    wire [1791:0] flat_body_y;

    genvar g;
    generate
        for (g = 0; g < 256; g = g + 1) begin : flatten
            assign flat_body_x[(g*7)+6 : g*7] = body_x[g];
            assign flat_body_y[(g*7)+6 : g*7] = body_y[g];
        end
    endgenerate

    // 3. LOGIC SUB-MODULES
    // Button logic debounces all 5 buttons
    wire c_clean, u_clean, d_clean, l_clean, r_clean;     
    wire c_pulse, u_pulse, d_pulse, l_pulse, r_pulse;     
    button_logic buttons (
        .clk(clk), .btnC(btnC), .btnU(btnU), .btnD(btnD), .btnL(btnL), .btnR(btnR),
        .cleanC(c_clean), .cleanU(u_clean), .cleanD(d_clean), .cleanL(l_clean), .cleanR(r_clean),
        .pulseC(c_pulse), .pulseU(u_pulse), .pulseD(d_pulse), .pulseL(l_pulse), .pulseR(r_pulse)
    );
    
    // Switch logic
    // sw[15:6] select the snake skin colour
    // sw[5:0] decodes which difficulty modifiers are active
    // Priority order sw[5] > sw[4] > sw[3] > sw[2] > sw[1] > sw[0]
    wire c_speed, c_poison, c_fence, c_invert, c_hardcore;
    wire [3:0] skin_id;
    switch_logic switches (
        .sw(sw), .c_speed(c_speed), .c_poison(c_poison), .c_fence(c_fence), 
        .c_invert(c_invert), .c_hardcore(c_hardcore), .skin_id(skin_id)
    );
    
    // LED logic
    // Only LED0 and LED1 show the remaining health
    led_logic leds(
        .state(state), .hp(hp), .sw(sw), .led(led)
    );
    
    // 7-Segment Display
    // Shows the current score during gameplay and both scores on the game over screen
    wire [6:0] seg_wires;
    assign seg = {1'b1, seg_wires}; // Ties the 8th bit (Decimal Point) to off (1)
    
    seven_segment_logic display (
        .clk(clk), .state(state), .score(score), .high_score(high_score),
        .score_seg(seg_wires), .score_an(an) 
    );

    // 4. OLED RENDERING ENGINES
    // JB = Main Game Screen  (snake gameplay, menus, game-over)
    // JA = Difficulty HUD Screen (shows difficulty level & description)
    wire [12:0] pixel_index_jb, pixel_index_ja; 
    wire [15:0] pixel_data_jb, pixel_data_ja;

    // Screen JB: Main Game Renderer
    reg [23:0] move_counter = 0;
    reg r_speed = 0, r_poison = 0, r_fence = 0, r_invert = 0, r_hardcore = 0;     // Locked difficulty
    wire move_pulse = (move_counter >= (r_speed ? 2_500_000 : 5_000_000));        // Snake speed
    
    Snake_screens renderer (
        .clk(clk_6_25mhz), 
        .pixel_index(pixel_index_jb), .state(state), .skin_id(skin_id),
        .fence_mode(r_fence), .poison_mode(r_poison), 
        .gameover_hover(gameover_sel), .pause_hover(pause_sel),
        .move_counter(move_counter), .hp_loss_flicker(hit_flicker), .current_direction(current_dir),
        .head_x(head_x), .head_y(head_y), .food_x(food_x), .food_y(food_y), 
        .poison_x(poison_x), .poison_y(poison_y),
        .flat_body_x(flat_body_x), .flat_body_y(flat_body_y), .safe_length(safe_length), 
        .score(score), .high_score(high_score),
        .pixel_data(pixel_data_jb)
    );

    Oled_Display screen_jb (
        .clk(clk_6_25mhz), .reset(1'b0), 
        .pixel_index(pixel_index_jb), .pixel_data(pixel_data_jb),
        .cs(JB[0]), .sdin(JB[1]), .sclk(JB[3]), .d_cn(JB[4]), .resn(JB[5]), .vccen(JB[6]), .pmoden(JB[7])
    );

    // Screen JA: Difficulty HUD
    // Shows which difficulty level is selected (sw[5:0]) and a short description.
    // Updates in real-time as the player flips switches before starting a game.
    difficulty difficulty_hud (
        .clk(clk_6_25mhz),
        .sw(sw[5:0]),
        .state(state), // Connected directly to the internal state register
        .pixel_index(pixel_index_ja),
        .pixel_data(pixel_data_ja)
    );

    Oled_Display screen_ja (
        .clk(clk_6_25mhz), .reset(1'b0), 
        .pixel_index(pixel_index_ja), .pixel_data(pixel_data_ja),
        .cs(JA[0]), .sdin(JA[1]), .sclk(JA[3]), .d_cn(JA[4]), .resn(JA[5]), .vccen(JA[6]), .pmoden(JA[7])
    );

    // 5. PHYSICS CORE
    // Handles all collision detection and apple spawning.
    wire hit_food, hit_poison, take_damage;
    wire start_game_pulse = c_pulse && (state == MENU || (state == GAMEOVER && gameover_sel == 1));
    
    physics_core phys_engine (
        .clk(clk), 
        .start_game_pulse(start_game_pulse),
        
        // Pass the raw data in (Physics core does the math now!)
        .head_x(head_x), .head_y(head_y), .current_dir(current_dir),
        .flat_body_x(flat_body_x), .flat_body_y(flat_body_y), .safe_length(safe_length),
        
        // Get the coordinates and damage flags back out
        .food_x(food_x), .food_y(food_y),
        .poison_x(poison_x), .poison_y(poison_y),
        .r_fence(r_fence), .r_poison(r_poison), 
        .hit_food(hit_food), .hit_poison(hit_poison), .take_damage(take_damage)
    );

    // 6. MASTER FSM
    // Handles all game state transitions and live gameplay logic
    integer i;                   // Loop vartiable for body segment operations
    
    always @(posedge clk) begin
    
        // Damage flicker counter
        if (hit_flicker > 0) 
            hit_flicker <= hit_flicker - 1;                
        
        // Movement timer
        if (move_pulse) 
            move_counter <= 0;                                  
        else 
            move_counter <= move_counter + 1;

        // Win Condition: Triggers at 100 points
        if (state == GAME && score >= 100) begin
            state <= GAMEWIN;
            if (score > high_score) high_score <= score;    // Updates high score
        end

        // UI Routing
        if (state == GAMEOVER) begin
            if (l_pulse) 
                gameover_sel <= 0;                  // Menu selection
            else if (r_pulse) 
                gameover_sel <= 1;                  // Play Again selection
        end else if (state == PAUSE) begin
            if (l_pulse) 
                pause_sel <= 0;                     // Menu selection
            else if (r_pulse)
                pause_sel <= 1;                     // Resume Game selection
        end

        // Center Button State Transitions
        // Center Button depends on game state
        if (c_pulse) begin
            
            // Main Menu or (GAMEOVER & 'Play Again selection') screen -> Start game
            if (state == MENU || (state == GAMEOVER && gameover_sel == 1)) begin
                state <= GAME;
                
                // Difficulty locked once game starts
                r_speed <= c_speed; r_poison <= c_poison; r_fence <= c_fence; 
                r_invert <= c_invert; r_hardcore <= c_hardcore;
                
                // Spawn snake safely
                head_x <= 48; head_y <= c_fence ? 48 : 59; 
                current_dir <= UP; 
                
                // Reset score and HP
                score <= 0; 
                hp <= c_hardcore ? 1 : 2;
                hit_flicker <= 0;
                
                safe_length <= 6; 
                for (i = 0; i < 256; i = i + 1) begin 
                    body_x[i] <= 110; body_y[i] <= 110; 
                end
            end else if (state == GAMEOVER && gameover_sel == 0)    // (GAMEOVER & 'Menu selection') screen -> Main Menu
                state <= MENU; 
            else if (state == GAMEWIN)                              // GAMEWIN -> Main Menu
                state <= MENU; 
            else if (state == GAME) begin                           // Centre button will pause the game
                state <= PAUSE; 
                pause_sel <= 1;
            end else if (state == PAUSE) begin
                if (pause_sel == 0)
                    state <= MENU;                                  // If 'Menu selection' selected -> Main Menu
                else state <= GAME;                                 // If 'Resume Game selection' selected -> Game screen
            end  
        end

        // Active Gameplay Loop
        if (state == GAME) begin
        
            // 1. Change Direction
            if ((r_invert ? d_clean : u_clean) && current_dir != DOWN)
                current_dir <= UP;
            else if ((r_invert ? u_clean : d_clean) && current_dir != UP) 
                current_dir <= DOWN;
            else if ((r_invert ? r_clean : l_clean) && current_dir != RIGHT) 
                current_dir <= LEFT;
            else if ((r_invert ? l_clean : r_clean) && current_dir != LEFT)  
                current_dir <= RIGHT;

            // 2. Score Tracking
            if (hit_food) begin
                score <= score + 5;
                if (safe_length < 50) safe_length <= safe_length + 1;          // Snake grows longer
            end
            if (hit_poison) begin
                score <= score - 5;
            end

            // 3. Movement and Damage Checking
            if (move_pulse) begin
                for (i = 255; i > 0; i = i - 1) begin
                    body_x[i] <= body_x[i-1];
                    body_y[i] <= body_y[i-1];
                end
                
                body_x[0] <= head_x; 
                body_y[0] <= head_y;

                if (take_damage) begin
                    if (hp > 1) begin                                   // Lose 1 HP, flash screen, and respawn
                        hp <= hp - 1; 
                        hit_flicker <= 255;
                        head_x <= 48; head_y <= r_fence ? 48 : 59;
                        current_dir <= UP;
                        for (i = 0; i < 256; i = i + 1) begin           // Reset snake body
                            body_x[i] <= 110; body_y[i] <= 110; 
                        end  
                    end else begin                                      // No HP -> GAMEOVER
                        hp <= 0; 
                        state <= GAMEOVER;
                        gameover_sel <= 1;
                        if (score > high_score) high_score <= score;    // Save high score
                    end
                end else begin
                    case(current_dir)
                        UP: head_y <= head_y - 1; 
                        DOWN: head_y <= head_y + 1;
                        LEFT: head_x <= head_x - 1; 
                        RIGHT: head_x <= head_x + 1;
                    endcase
                end
            end
        end
    end
endmodule