`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/23/2026 08:51:47 PM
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

// For JB port, GAME OVER, YOU WIN, >START GAME, HIGH SCORE
module JB_font_rom (
    input [6:0] char_code,
    input [3:0] row,         
    output reg [15:0] rom_data 
);

    always @(*) begin
        rom_data = 16'h0000; 

        case (char_code)
            
            // Letters (All uppercase to retro)
            7'h41: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h003E; 2:rom_data=16'h0036; 3:rom_data=16'h003E; 4:rom_data=16'h0036; 5:rom_data=16'h0036; 6:rom_data=16'h0036; default:rom_data=0; endcase // A
            7'h43: case(row) 0:rom_data=16'h001E; 1:rom_data=16'h003E; 2:rom_data=16'h0030; 3:rom_data=16'h0030; 4:rom_data=16'h0030; 5:rom_data=16'h003E; 6:rom_data=16'h001E; default:rom_data=0; endcase // C
            7'h45: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h0030; 2:rom_data=16'h0030; 3:rom_data=16'h003C; 4:rom_data=16'h0030; 5:rom_data=16'h0030; 6:rom_data=16'h003E; default:rom_data=0; endcase // E
            7'h47: case(row) 0:rom_data=16'h001E; 1:rom_data=16'h003E; 2:rom_data=16'h0030; 3:rom_data=16'h0036; 4:rom_data=16'h0036; 5:rom_data=16'h003E; 6:rom_data=16'h001E; default:rom_data=0; endcase // G
            7'h48: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h003E; 4:rom_data=16'h0036; 5:rom_data=16'h0036; 6:rom_data=16'h0036; default:rom_data=0; endcase // H
            7'h49: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h001C; 2:rom_data=16'h001C; 3:rom_data=16'h001C; 4:rom_data=16'h001C; 5:rom_data=16'h001C; 6:rom_data=16'h003E; default:rom_data=0; endcase // I
            7'h4D: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h003E; 2:rom_data=16'h003E; 3:rom_data=16'h0036; 4:rom_data=16'h0036; 5:rom_data=16'h0036; 6:rom_data=16'h0036; default:rom_data=0; endcase // M
            7'h4E: case(row) 0:rom_data=16'h0032; 1:rom_data=16'h003A; 2:rom_data=16'h003E; 3:rom_data=16'h002E; 4:rom_data=16'h0026; 5:rom_data=16'h0026; 6:rom_data=16'h0026; default:rom_data=0; endcase // N 
            7'h4F: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h003E; 2:rom_data=16'h0036; 3:rom_data=16'h0036; 4:rom_data=16'h0036; 5:rom_data=16'h003E; 6:rom_data=16'h001C; default:rom_data=0; endcase // O
            7'h52: case(row) 0:rom_data=16'h003C; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h003C; 4:rom_data=16'h003C; 5:rom_data=16'h0036; 6:rom_data=16'h0036; default:rom_data=0; endcase // R
            7'h53: case(row) 0:rom_data=16'h001E; 1:rom_data=16'h003E; 2:rom_data=16'h0030; 3:rom_data=16'h001C; 4:rom_data=16'h000E; 5:rom_data=16'h003E; 6:rom_data=16'h003C; default:rom_data=0; endcase // S
            7'h54: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h001C; 2:rom_data=16'h001C; 3:rom_data=16'h001C; 4:rom_data=16'h001C; 5:rom_data=16'h001C; 6:rom_data=16'h001C; default:rom_data=0; endcase // T 
            7'h55: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h0036; 4:rom_data=16'h0036; 5:rom_data=16'h003E; 6:rom_data=16'h001C; default:rom_data=0; endcase // U
            7'h56: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h001C; 4:rom_data=16'h001C; 5:rom_data=16'h0008; 6:rom_data=16'h0008; default:rom_data=0; endcase // V 
            7'h57: case(row) 0:rom_data=16'h0022; 1:rom_data=16'h0022; 2:rom_data=16'h0022; 3:rom_data=16'h002A; 4:rom_data=16'h002A; 5:rom_data=16'h0036; 6:rom_data=16'h0014; default:rom_data=0; endcase // W
            7'h59: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h001C; 4:rom_data=16'h001C; 5:rom_data=16'h001C; 6:rom_data=16'h001C; default:rom_data=0; endcase // Y
            
            // Numbers
            7'h30: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h003E; 2:rom_data=16'h0036; 3:rom_data=16'h0036; 4:rom_data=16'h0036; 5:rom_data=16'h003E; 6:rom_data=16'h001C; default:rom_data=0; endcase // 0
            7'h31: case(row) 0:rom_data=16'h000C; 1:rom_data=16'h001C; 2:rom_data=16'h003C; 3:rom_data=16'h000C; 4:rom_data=16'h000C; 5:rom_data=16'h000C; 6:rom_data=16'h003E; default:rom_data=0; endcase // 1
            7'h32: case(row) 0:rom_data=16'h001E; 1:rom_data=16'h003E; 2:rom_data=16'h0006; 3:rom_data=16'h001C; 4:rom_data=16'h0030; 5:rom_data=16'h003E; 6:rom_data=16'h003E; default:rom_data=0; endcase // 2
            7'h33: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h0006; 2:rom_data=16'h001E; 3:rom_data=16'h0006; 4:rom_data=16'h0006; 5:rom_data=16'h003E; 6:rom_data=16'h001E; default:rom_data=0; endcase // 3
            7'h34: case(row) 0:rom_data=16'h0036; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h003E; 4:rom_data=16'h0006; 5:rom_data=16'h0006; 6:rom_data=16'h0006; default:rom_data=0; endcase // 4
            7'h35: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h0030; 2:rom_data=16'h003E; 3:rom_data=16'h0006; 4:rom_data=16'h0006; 5:rom_data=16'h003E; 6:rom_data=16'h003C; default:rom_data=0; endcase // 5
            7'h36: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h0036; 2:rom_data=16'h0030; 3:rom_data=16'h003E; 4:rom_data=16'h0036; 5:rom_data=16'h0036; 6:rom_data=16'h001C; default:rom_data=0; endcase // 6
            7'h37: case(row) 0:rom_data=16'h003E; 1:rom_data=16'h0006; 2:rom_data=16'h000C; 3:rom_data=16'h0018; 4:rom_data=16'h0018; 5:rom_data=16'h0018; 6:rom_data=16'h0018; default:rom_data=0; endcase // 7
            7'h38: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h001C; 4:rom_data=16'h0036; 5:rom_data=16'h0036; 6:rom_data=16'h001C; default:rom_data=0; endcase // 8
            7'h39: case(row) 0:rom_data=16'h001C; 1:rom_data=16'h0036; 2:rom_data=16'h0036; 3:rom_data=16'h003E; 4:rom_data=16'h0006; 5:rom_data=16'h0036; 6:rom_data=16'h001C; default:rom_data=0; endcase // 9
            
            // Signs
            7'h3E: case(row) 0:rom_data=16'h0030; 1:rom_data=16'h0018; 2:rom_data=16'h000C; 3:rom_data=16'h0006; 4:rom_data=16'h000C; 5:rom_data=16'h0018; 6:rom_data=16'h0030; default:rom_data=0; endcase // >

            // Icons for buttons
            // > icon
            7'h10: case(row)
                2:rom_data=16'h03E0; 3:rom_data=16'h0FF0; 4:rom_data=16'h1C38; 
                5:rom_data=16'h381C; 6:rom_data=16'h383E; 7:rom_data=16'h381F; 
                8:rom_data=16'h380E; 9:rom_data=16'h381C; 10:rom_data=16'h1C00; 
                11:rom_data=16'h0FF0; 12:rom_data=16'h03E0; default:rom_data=0;
            endcase
            
            // Home icon
            7'h11: case(row) 
                1:rom_data=16'h0180; 2:rom_data=16'h03C0; 3:rom_data=16'h07E0; 
                4:rom_data=16'h0FF0; 5:rom_data=16'h1FF8; 6:rom_data=16'h3FFC; 
                7:rom_data=16'h0FF0; 8:rom_data=16'h0FF0; 9:rom_data=16'h0C30; 
                10:rom_data=16'h0C30; 11:rom_data=16'h0C30; 12:rom_data=16'h0C30; 
                default:rom_data=0;
            endcase
            
            default: rom_data = 16'h0000;
        endcase
    end
endmodule
