`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 06:03:03 AM
// Design Name: 
// Module Name: tb_order_book_pipeline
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


module tb_order_book_pipeline;

reg clk;
reg rst;

reg order_valid;
reg order_side;
reg [4:0] price;
reg [7:0] qty;

wire trade_valid;
wire [4:0] trade_price;
wire [7:0] trade_qty;

order_book_pipeline dut(
    .clk(clk),
    .rst(rst),
    .order_valid(order_valid),
    .order_side(order_side),
    .price(price),
    .qty(qty),
    .trade_valid(trade_valid),
    .trade_price(trade_price),
    .trade_qty(trade_qty)
);

always #5 clk = ~clk;

initial begin
    clk=0;
    rst=1;
    order_valid=0;

    #20 rst=0;

    // sell at 10
    #10 order_valid=1; order_side=1; price=10; qty=20;
    #10 order_valid=0;

    // buy at 15 -> should trade at 10
    #20 order_valid=1; order_side=0; price=15; qty=5;
    #10 order_valid=0;

    // buy at 8 -> stored
    #20 order_valid=1; order_side=0; price=8; qty=12;
    #10 order_valid=0;

    // sell at 6 -> trade at 8
    #20 order_valid=1; order_side=1; price=6; qty=7;
    #10 order_valid=0;

    #200 $finish;
end

endmodule
