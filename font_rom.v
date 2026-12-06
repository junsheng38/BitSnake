`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/23/2026 08:52:25 PM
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

//For JA port oled (Difficulty description)
module JA_font_rom (
    input [6:0] char_code,
    input [2:0] row,
    output reg [7:0] rom_data
);
    always @(*) begin
        case (char_code)
            // Uppercase
            7'h41: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h22; 3:rom_data=8'h3E; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h22; default:rom_data=0; endcase // A
            7'h43: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h20; 3:rom_data=8'h20; 4:rom_data=8'h20; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // C
            7'h45: case(row) 0:rom_data=8'h3E; 1:rom_data=8'h20; 2:rom_data=8'h20; 3:rom_data=8'h3C; 4:rom_data=8'h20; 5:rom_data=8'h20; 6:rom_data=8'h3E; default:rom_data=0; endcase // E
            7'h47: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h20; 3:rom_data=8'h2E; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // G
            7'h48: case(row) 0:rom_data=8'h22; 1:rom_data=8'h22; 2:rom_data=8'h22; 3:rom_data=8'h3E; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h22; default:rom_data=0; endcase // H
            7'h49: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h08; 2:rom_data=8'h08; 3:rom_data=8'h08; 4:rom_data=8'h08; 5:rom_data=8'h08; 6:rom_data=8'h1C; default:rom_data=0; endcase // I
            7'h4F: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h22; 3:rom_data=8'h22; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // O
            7'h50: case(row) 0:rom_data=8'h3C; 1:rom_data=8'h22; 2:rom_data=8'h22; 3:rom_data=8'h3C; 4:rom_data=8'h20; 5:rom_data=8'h20; 6:rom_data=8'h20; default:rom_data=0; endcase // P
            7'h53: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h20; 3:rom_data=8'h1C; 4:rom_data=8'h02; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // S

            // Lowercase
            7'h61: case(row) 2:rom_data=8'h1C; 3:rom_data=8'h02; 4:rom_data=8'h1E; 5:rom_data=8'h22; 6:rom_data=8'h1E; default:rom_data=0; endcase // a
            7'h63: case(row) 2:rom_data=8'h1C; 3:rom_data=8'h22; 4:rom_data=8'h20; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // c
            7'h64: case(row) 0:rom_data=8'h02; 1:rom_data=8'h02; 2:rom_data=8'h1E; 3:rom_data=8'h22; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h1E; default:rom_data=0; endcase // d
            7'h65: case(row) 2:rom_data=8'h1C; 3:rom_data=8'h22; 4:rom_data=8'h3E; 5:rom_data=8'h20; 6:rom_data=8'h1C; default:rom_data=0; endcase // e
            7'h69: case(row) 0:rom_data=8'h08; 2:rom_data=8'h18; 3:rom_data=8'h08; 4:rom_data=8'h08; 5:rom_data=8'h08; 6:rom_data=8'h1C; default:rom_data=0; endcase // i
            7'h6C: case(row) 0:rom_data=8'h18; 1:rom_data=8'h08; 2:rom_data=8'h08; 3:rom_data=8'h08; 4:rom_data=8'h08; 5:rom_data=8'h08; 6:rom_data=8'h1C; default:rom_data=0; endcase // l
            7'h6E: case(row) 2:rom_data=8'h2E; 3:rom_data=8'h32; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h22; default:rom_data=0; endcase // n
            7'h6F: case(row) 2:rom_data=8'h1C; 3:rom_data=8'h22; 4:rom_data=8'h22; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // o
            7'h70: case(row) 2:rom_data=8'h3C; 3:rom_data=8'h22; 4:rom_data=8'h22; 5:rom_data=8'h3C; 6:rom_data=8'h20; 7:rom_data=8'h20; default:rom_data=0; endcase // p
            7'h72: case(row) 2:rom_data=8'h2C; 3:rom_data=8'h32; 4:rom_data=8'h20; 5:rom_data=8'h20; 6:rom_data=8'h20; default:rom_data=0; endcase // r
            7'h73: case(row) 2:rom_data=8'h1E; 3:rom_data=8'h20; 4:rom_data=8'h1C; 5:rom_data=8'h02; 6:rom_data=8'h3C; default:rom_data=0; endcase // s
            7'h74: case(row) 0:rom_data=8'h08; 1:rom_data=8'h3E; 2:rom_data=8'h08; 3:rom_data=8'h08; 4:rom_data=8'h08; 5:rom_data=8'h08; 6:rom_data=8'h04; default:rom_data=0; endcase // t
            7'h76: case(row) 2:rom_data=8'h22; 3:rom_data=8'h22; 4:rom_data=8'h22; 5:rom_data=8'h14; 6:rom_data=8'h08; default:rom_data=0; endcase // v

            // Numbers (For switches)
            7'h30: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h26; 3:rom_data=8'h2A; 4:rom_data=8'h32; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // 0
            7'h31: case(row) 0:rom_data=8'h08; 1:rom_data=8'h18; 2:rom_data=8'h08; 3:rom_data=8'h08; 4:rom_data=8'h08; 5:rom_data=8'h08; 6:rom_data=8'h1C; default:rom_data=0; endcase // 1
            7'h32: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h02; 3:rom_data=8'h0C; 4:rom_data=8'h10; 5:rom_data=8'h20; 6:rom_data=8'h3E; default:rom_data=0; endcase // 2
            7'h33: case(row) 0:rom_data=8'h1C; 1:rom_data=8'h22; 2:rom_data=8'h02; 3:rom_data=8'h0C; 4:rom_data=8'h02; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // 3
            7'h34: case(row) 0:rom_data=8'h04; 1:rom_data=8'h0C; 2:rom_data=8'h14; 3:rom_data=8'h24; 4:rom_data=8'h3E; 5:rom_data=8'h04; 6:rom_data=8'h04; default:rom_data=0; endcase // 4
            7'h35: case(row) 0:rom_data=8'h3E; 1:rom_data=8'h20; 2:rom_data=8'h3C; 3:rom_data=8'h02; 4:rom_data=8'h02; 5:rom_data=8'h22; 6:rom_data=8'h1C; default:rom_data=0; endcase // 5
            
            default: rom_data = 8'h00; // Space
        endcase
    end
endmodule
