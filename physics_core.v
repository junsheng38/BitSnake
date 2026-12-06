`timescale 1ns / 1ps

module physics_core (
    input clk,               
    input start_game_pulse,  

    // RAW Snake Data (Replaces the 6 hitbox inputs)
    input [6:0] head_x,
    input [6:0] head_y,
    input [1:0] current_dir,
    
    // Flattened Body Arrays for self-hit detection
    input [1791:0] flat_body_x,
    input [1791:0] flat_body_y,
    input [6:0] safe_length,

    // Game Difficulty Modifiers
    input r_fence,
    input r_poison,

    // Apple and Poison Apple Coordinates
    output reg [6:0] food_x,
    output reg [6:0] food_y,
    output reg [6:0] poison_x,
    output reg [6:0] poison_y,

    // Physics Outputs
    output hit_food,
    output hit_poison,
    output take_damage
);

    // Direction Definitions
    localparam UP = 2'b00, DOWN = 2'b01, LEFT = 2'b10, RIGHT = 2'b11;

    // Hitbox Calculations
    wire [6:0] tip_x = (current_dir == LEFT) ? head_x : (current_dir == RIGHT) ? head_x + 4 : head_x + 2;
    wire [6:0] tip_y = (current_dir == UP)   ? head_y : (current_dir == DOWN)  ? head_y + 4 : head_y + 2;

    wire [6:0] mouth_x_min = (current_dir == RIGHT) ? head_x + 3 : (current_dir == LEFT) ? head_x : head_x + 1;
    wire [6:0] mouth_x_max = (current_dir == RIGHT) ? head_x + 4 : (current_dir == LEFT) ? head_x + 1 : head_x + 3;
    wire [6:0] mouth_y_min = (current_dir == DOWN)  ? head_y + 3 : (current_dir == UP)   ? head_y : head_y + 1;
    wire [6:0] mouth_y_max = (current_dir == DOWN)  ? head_y + 4 : (current_dir == UP)   ? head_y + 1 : head_y + 3;

    // Self-collision Detection
    reg self_hit; 
    integer j;
    always @(posedge clk) begin 
        self_hit <= 0; 
        for (j = 3; j < 35; j = j + 1) begin
            // We use indexed part-select [+:] to extract the specific 7-bit coordinate from the flattened array
            if (j < safe_length && flat_body_x[(j*5)*7 +: 7] != 110) begin
                if (tip_x >= flat_body_x[(j*5)*7 +: 7] && tip_x <= flat_body_x[(j*5)*7 +: 7] + 4 && 
                    tip_y >= flat_body_y[(j*5)*7 +: 7] && tip_y <= flat_body_y[(j*5)*7 +: 7] + 4) begin
                    self_hit <= 1;    
                end
            end
        end
    end

    // Pseudo-Random Number Generator
    // Uses a 16 bit Linear Feedback Shift Register
    // Shifts bits to the left and uses XOR taps to generate a new random number
    reg [15:0] lfsr = 16'hACE1; 
    always @(posedge clk) begin
        lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
        
        // Spawning Logic
        if (start_game_pulse) begin
            food_x <= 20; food_y <= 20;
            poison_x <= 60; poison_y <= 40;
        end else begin
            if (hit_food) begin
                food_x <= r_fence ? ((lfsr[6:0] % 70) + 11) : ((lfsr[6:0] % 80) + 5);
                food_y <= r_fence ? ((lfsr[12:7] % 38) + 11) : ((lfsr[12:7] % 50) + 5);
            end
            if (hit_poison) begin
                poison_x <= r_fence ? ((lfsr[12:7] % 70) + 11) : ((lfsr[12:7] % 80) + 5);
                poison_y <= r_fence ? ((lfsr[6:0] % 38) + 11) : ((lfsr[6:0] % 50) + 5);
            end
        end
    end

    // Axis Aligned Bounding Box Collision Detection
    // Checks for simultaneous overlap on the X and Y axes
    // The 3x3 apple is padded to a 5x5 hitbox to be more forgiving to the player
    assign hit_food = (food_x <= mouth_x_max + 1 && food_x + 3 >= mouth_x_min) && 
                      (food_y <= mouth_y_max + 1 && food_y + 3 >= mouth_y_min);
    // Poison apple collision
    assign hit_poison = r_poison && 
                        (poison_x <= mouth_x_max + 1 && poison_x + 3 >= mouth_x_min) && 
                        (poison_y <= mouth_y_max + 1 && poison_y + 3 >= mouth_y_min);

    // Boundary collision logic
    // Check if the tip of the snake exceeds the 96x64 OLED resolution
    wire hit_outer_wall = (tip_x > 95 || tip_y > 63);
    // if r_fence is active, enforce a smaller playable area
    wire hit_inner_fence = r_fence && (tip_x <= 10 || tip_x >= 85 || tip_y <= 10 || tip_y >= 53);
    // Fence damage logic
    // The snake takes damage if it hits the outer screen, the inner fence, or itself
    // This triggers the main FSM to minus health or trigger Game Over
    assign take_damage = hit_outer_wall || hit_inner_fence || self_hit;

endmodule
