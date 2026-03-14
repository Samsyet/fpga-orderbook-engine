`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 05:58:14 AM
// Design Name: 
// Module Name: tb_order_book_priority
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


module tb_order_book_priority;

reg clk;
reg rst;

reg order_valid;
reg order_side;
reg [3:0] price;
reg [7:0] qty;

wire trade_valid;
wire [3:0] trade_price;
wire [7:0] trade_qty;

order_book_priority dut(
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

    // SELL at price 4 qty 10
    #10 order_valid=1; order_side=1; price=4; qty=10;
    #10 order_valid=0;

    // BUY at price 6 qty 5  → should match at price 4
    #20 order_valid=1; order_side=0; price=6; qty=5;
    #10 order_valid=0;

    // BUY at price 3 qty 8 → goes to book
    #20 order_valid=1; order_side=0; price=3; qty=8;
    #10 order_valid=0;

    // SELL at price 2 qty 4 → should match best bid = 3
    #20 order_valid=1; order_side=1; price=2; qty=4;
    #10 order_valid=0;

    #100 $finish;
end

endmodule
