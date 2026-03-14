`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 06:07:23 AM
// Design Name: 
// Module Name: tb_order_book_pipeline_random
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




module tb_order_book_pipeline_random;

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

integer k;
integer order_count = 0;
integer trade_count = 0;

always @(posedge clk) begin
    if(order_valid)
        order_count = order_count + 1;

    if(trade_valid)
        trade_count = trade_count + 1;
end

initial begin

    clk=0;
    rst=1;
    order_valid=0;

    #20 rst=0;

    for(k=0;k<200;k=k+1) begin
        @(posedge clk);
        order_valid = 1;
        order_side  = $random % 2;
        price       = $random % 32;
        qty         = ($random % 20) + 1;
    end

    @(posedge clk);
    order_valid = 0;

    #500;

    $display("TOTAL ORDERS = %d", order_count);
    $display("TOTAL TRADES = %d", trade_count);

    $finish;

end

endmodule
