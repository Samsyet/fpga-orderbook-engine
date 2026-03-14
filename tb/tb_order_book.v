`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 05:42:07 AM
// Design Name: 
// Module Name: tb_order_book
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


module tb_order_book;

reg clk = 0;
always #5 clk = ~clk;

reg rst;

reg order_valid;
reg order_side;
reg [7:0] order_price;
reg [7:0] order_qty;

wire trade_valid;
wire [7:0] trade_price;
wire [7:0] trade_qty;

order_book_top dut(
    .clk(clk),
    .rst(rst),
    .order_valid(order_valid),
    .order_side(order_side),
    .order_price(order_price),
    .order_qty(order_qty),
    .trade_valid(trade_valid),
    .trade_price(trade_price),
    .trade_qty(trade_qty)
);

initial begin
    rst = 1;
    order_valid = 0;
    #20;
    rst = 0;

    // place sell order
    #10;
    order_valid = 1;
    order_side = 1;
    order_price = 50;
    order_qty = 10;

    #10 order_valid = 0;

    // place buy that matches
    #20;
    order_valid = 1;
    order_side = 0;
    order_price = 55;
    order_qty = 5;

    #10 order_valid = 0;

    #100 $finish;
end

endmodule
