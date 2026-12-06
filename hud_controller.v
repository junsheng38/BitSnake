`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/23/2026 08:52:06 PM
// Design Name: 
// Module Name:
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


module difficulty (
    input clk,                
    input [5:0] sw,
    input [2:0] state, 
    input [12:0] pixel_index, 
    output [15:0] pixel_data
);

    // --- Game States ---
    localparam MENU     = 3'd0;
    localparam GAME     = 3'd1;
    localparam GAMEOVER = 3'd2;
    localparam PAUSE    = 3'd3;
    localparam GAMEWIN  = 3'd4;

    // --- Coordinate Math ---
    // The PMOD screen draws backward, so we flip the grid coordinates
    wire [6:0] grid_x = pixel_index % 96;
    wire [5:0] grid_y = pixel_index / 96;
    wire [6:0] x = 95 - grid_x; 
    wire [5:0] y = 63 - grid_y;

    // --- Text Variables ---
    reg [4:0] letter_position; 
    reg [6:0] letter_hex;
    reg [2:0] letter_row;
    reg [2:0] letter_column;        
    wire [7:0] row_pattern;
    
    // Temporary buffer to hold the pixel color before sending it to the screen
    reg [15:0] color_buffer;
    assign pixel_data = color_buffer;

    // --- HUD LOCKING LOGIC ---
    reg [2:0] selected_difficulty;
    always @(posedge clk) begin
        // Only allow switches to change the HUD text if the game is NOT currently active!
        if (state == MENU || state == GAMEOVER || state == GAMEWIN) begin
            if      (sw[5]) selected_difficulty <= 5;
            else if (sw[4]) selected_difficulty <= 4;
            else if (sw[3]) selected_difficulty <= 3;
            else if (sw[2]) selected_difficulty <= 2;
            else if (sw[1]) selected_difficulty <= 1;
            else if (sw[0]) selected_difficulty <= 0;
            else            selected_difficulty <= 7; 
        end
    end

    // --- TEXT RENDERING LOGIC ---
    always @(*) begin
        letter_hex = 7'h20; // Default Space
        letter_row = 0;
        letter_column = 0;
        letter_position = 5'd31;

        // --- RENDER "S 5 4 3 2 1 0" HEADER ---
        if (y >= 5 && y <= 12) begin
            letter_row = y - 5;
            if ((x % 16) >= 2 && (x % 16) <= 7) begin
                letter_hex = 7'h53; // 'S'
                letter_column = (x % 16) - 2;
            end 
            else if ((x % 16) >= 8 && (x % 16) <= 13) begin
                case (x[6:4])
                    3'd0: letter_hex = 7'h35; // 5
                    3'd1: letter_hex = 7'h34; // 4
                    3'd2: letter_hex = 7'h33; // 3
                    3'd3: letter_hex = 7'h32; // 2
                    3'd4: letter_hex = 7'h31; // 1
                    3'd5: letter_hex = 7'h30; // 0
                    default: letter_hex = 7'h20;
                endcase
                letter_column = (x % 16) - 8;
            end 
        end
        // --- RENDER CURRENT MODIFIER DESCRIPTION ---
        else case (selected_difficulty)
            0: begin 
                // "Increased Speed"
                if (y >= 35 && y <= 42) begin
                    letter_row = y - 35;
                    letter_position = (x >= 3) ? (x - 3) / 6 : 5'd31;
                    letter_column = (x >= 3) ? (x - 3) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h63; 3:letter_hex=7'h72; 4:letter_hex=7'h65; 5:letter_hex=7'h61; 6:letter_hex=7'h73; 7:letter_hex=7'h65; 8:letter_hex=7'h64; 10:letter_hex=7'h53; 11:letter_hex=7'h70; 12:letter_hex=7'h65; 13:letter_hex=7'h65; 14:letter_hex=7'h64; default:letter_hex=7'h20; endcase
                end
            end
            1: begin 
                // "Increased Speed"
                if (y >= 30 && y <= 37) begin
                    letter_row = y - 30;
                    letter_position = (x >= 3) ? (x - 3) / 6 : 5'd31;
                    letter_column = (x >= 3) ? (x - 3) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h63; 3:letter_hex=7'h72; 4:letter_hex=7'h65; 5:letter_hex=7'h61; 6:letter_hex=7'h73; 7:letter_hex=7'h65; 8:letter_hex=7'h64; 10:letter_hex=7'h53; 11:letter_hex=7'h70; 12:letter_hex=7'h65; 13:letter_hex=7'h65; 14:letter_hex=7'h64; default:letter_hex=7'h20; endcase
                // "Poison Apple"
                end else if (y >= 42 && y <= 49) begin
                    letter_row = y - 42;
                    letter_position = (x >= 12) ? (x - 12) / 6 : 5'd31;
                    letter_column = (x >= 12) ? (x - 12) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h50; 1:letter_hex=7'h6F; 2:letter_hex=7'h69; 3:letter_hex=7'h73; 4:letter_hex=7'h6F; 5:letter_hex=7'h6E; 7:letter_hex=7'h41; 8:letter_hex=7'h70; 9:letter_hex=7'h70; 10:letter_hex=7'h6C; 11:letter_hex=7'h65; default:letter_hex=7'h20; endcase
                end
            end
            2: begin 
                // "Increased Speed"
                if (y >= 30 && y <= 37) begin
                    letter_row = y - 30;
                    letter_position = (x >= 3) ? (x - 3) / 6 : 5'd31;
                    letter_column = (x >= 3) ? (x - 3) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h63; 3:letter_hex=7'h72; 4:letter_hex=7'h65; 5:letter_hex=7'h61; 6:letter_hex=7'h73; 7:letter_hex=7'h65; 8:letter_hex=7'h64; 10:letter_hex=7'h53; 11:letter_hex=7'h70; 12:letter_hex=7'h65; 13:letter_hex=7'h65; 14:letter_hex=7'h64; default:letter_hex=7'h20; endcase
                // "Electric Gate"
                end else if (y >= 42 && y <= 49) begin
                    letter_row = y - 42;
                    letter_position = (x >= 9) ? (x - 9) / 6 : 5'd31;
                    letter_column = (x >= 9) ? (x - 9) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h45; 1:letter_hex=7'h6C; 2:letter_hex=7'h65; 3:letter_hex=7'h63; 4:letter_hex=7'h74; 5:letter_hex=7'h72; 6:letter_hex=7'h69; 7:letter_hex=7'h63; 9:letter_hex=7'h47; 10:letter_hex=7'h61; 11:letter_hex=7'h74; 12:letter_hex=7'h65; default:letter_hex=7'h20; endcase
                end
            end
            3: begin 
                // "Increased Speed"
                if (y >= 25 && y <= 32) begin
                    letter_row = y - 25;
                    letter_position = (x >= 3) ? (x - 3) / 6 : 5'd31;
                    letter_column = (x >= 3) ? (x - 3) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h63; 3:letter_hex=7'h72; 4:letter_hex=7'h65; 5:letter_hex=7'h61; 6:letter_hex=7'h73; 7:letter_hex=7'h65; 8:letter_hex=7'h64; 10:letter_hex=7'h53; 11:letter_hex=7'h70; 12:letter_hex=7'h65; 13:letter_hex=7'h65; 14:letter_hex=7'h64; default:letter_hex=7'h20; endcase
                // "Poison Apple"
                end else if (y >= 37 && y <= 44) begin
                    letter_row = y - 37;
                    letter_position = (x >= 12) ? (x - 12) / 6 : 5'd31;
                    letter_column = (x >= 12) ? (x - 12) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h50; 1:letter_hex=7'h6F; 2:letter_hex=7'h69; 3:letter_hex=7'h73; 4:letter_hex=7'h6F; 5:letter_hex=7'h6E; 7:letter_hex=7'h41; 8:letter_hex=7'h70; 9:letter_hex=7'h70; 10:letter_hex=7'h6C; 11:letter_hex=7'h65; default:letter_hex=7'h20; endcase
                // "Electric Gate"
                end else if (y >= 49 && y <= 56) begin
                    letter_row = y - 49;
                    letter_position = (x >= 9) ? (x - 9) / 6 : 5'd31;
                    letter_column = (x >= 9) ? (x - 9) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h45; 1:letter_hex=7'h6C; 2:letter_hex=7'h65; 3:letter_hex=7'h63; 4:letter_hex=7'h74; 5:letter_hex=7'h72; 6:letter_hex=7'h69; 7:letter_hex=7'h63; 9:letter_hex=7'h47; 10:letter_hex=7'h61; 11:letter_hex=7'h74; 12:letter_hex=7'h65; default:letter_hex=7'h20; endcase
                end
            end
            4: begin 
                // "Inverted Control"
                if (y >= 35 && y <= 42) begin
                    letter_row = y - 35;
                    letter_position = (x >= 0) ? (x - 0) / 6 : 5'd31;
                    letter_column = (x >= 0) ? (x - 0) % 6 : 0;
                    case(letter_position) 
                        0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h76; 3:letter_hex=7'h65; 
                        4:letter_hex=7'h72; 5:letter_hex=7'h74; 6:letter_hex=7'h65; 7:letter_hex=7'h64; 
                        9:letter_hex=7'h43; 10:letter_hex=7'h6F; 11:letter_hex=7'h6E; 12:letter_hex=7'h74; 
                        13:letter_hex=7'h72; 14:letter_hex=7'h6F; 15:letter_hex=7'h6C; 
                        default:letter_hex=7'h20; 
                    endcase
                end
            end
            5: begin 
                // "Hardcore"
                if (y >= 25 && y <= 32) begin
                    letter_row = y - 25;
                    letter_position = (x >= 24) ? (x - 24) / 6 : 5'd31;
                    letter_column = (x >= 24) ? (x - 24) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h48; 1:letter_hex=7'h61; 2:letter_hex=7'h72; 3:letter_hex=7'h64; 4:letter_hex=7'h63; 5:letter_hex=7'h6F; 6:letter_hex=7'h72; 7:letter_hex=7'h65; default:letter_hex=7'h20; endcase
                // "One HP"
                end else if (y >= 37 && y <= 44) begin
                    letter_row = y - 37;
                    letter_position = (x >= 30) ? (x - 30) / 6 : 5'd31;
                    letter_column = (x >= 30) ? (x - 30) % 6 : 0;
                    case(letter_position) 0:letter_hex=7'h4F; 1:letter_hex=7'h6E; 2:letter_hex=7'h65; 4:letter_hex=7'h48; 5:letter_hex=7'h50; default:letter_hex=7'h20; endcase
                // "Inverted Control"
                end else if (y >= 49 && y <= 56) begin
                    letter_row = y - 49;
                    letter_position = (x >= 0) ? (x - 0) / 6 : 5'd31;
                    letter_column = (x >= 0) ? (x - 0) % 6 : 0;
                    case(letter_position) 
                        0:letter_hex=7'h49; 1:letter_hex=7'h6E; 2:letter_hex=7'h76; 3:letter_hex=7'h65; 
                        4:letter_hex=7'h72; 5:letter_hex=7'h74; 6:letter_hex=7'h65; 7:letter_hex=7'h64; 
                        9:letter_hex=7'h43; 10:letter_hex=7'h6F; 11:letter_hex=7'h6E; 12:letter_hex=7'h74; 
                        13:letter_hex=7'h72; 14:letter_hex=7'h6F; 15:letter_hex=7'h6C; 
                        default:letter_hex=7'h20; 
                    endcase
                end
            end
        endcase
    end

    // Pulling the font data from the JA screen ROM
    JA_font_rom font (.char_code(letter_hex), .row(letter_row), .rom_data(row_pattern));

    // --- FINAL RENDERER ---
    always @(posedge clk) begin
        // Draw the white active mode selection box
        if (y >= 16 && y <= 17 && x >= ((5 - selected_difficulty) * 16 + 7) && x <= ((5 - selected_difficulty) * 16 + 8)) 
            color_buffer <= 16'hFFFF; 
        // Draw the text
        else if (row_pattern[5 - letter_column]) 
            color_buffer <= 16'hFFFF; 
        // Blank background
        else 
            color_buffer <= 16'h0000;
    end
endmodule
