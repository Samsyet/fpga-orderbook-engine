`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 06:15:22 AM
// Design Name: 
// Module Name: tb_pipeline_cancel_random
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



module tb_pipeline_cancel_random;

reg clk;
reg rst;

reg order_valid;
reg order_side;
reg [4:0] price;
reg [7:0] qty;

reg cancel_valid;
reg cancel_side;
reg [4:0] cancel_price;
reg [7:0] cancel_qty;

wire trade_valid;
wire [4:0] trade_price;
wire [7:0] trade_qty;

order_book_pipeline_cancel dut(
    .clk(clk),
    .rst(rst),

    .order_valid(order_valid),
    .order_side(order_side),
    .price(price),
    .qty(qty),

    .cancel_valid(cancel_valid),
    .cancel_side(cancel_side),
    .cancel_price(cancel_price),
    .cancel_qty(cancel_qty),

    .trade_valid(trade_valid),
    .trade_price(trade_price),
    .trade_qty(trade_qty)
);

always #5 clk = ~clk;

integer k;

initial begin
    clk=0;
    rst=1;

    order_valid=0;
    cancel_valid=0;

    #20 rst=0;

    for(k=0;k<300;k=k+1) begin
        @(posedge clk);

        if($random % 4 == 0) begin
            // cancel event
            cancel_valid = 1;
            cancel_side  = $random % 2;
            cancel_price = $random % 32;
            cancel_qty   = ($random % 10) + 1;
            order_valid  = 0;
        end
        else begin
            // add order
            order_valid = 1;
            order_side  = $random % 2;
            price       = $random % 32;
            qty         = ($random % 20) + 1;
            cancel_valid = 0;
        end

    end

    @(posedge clk);
    order_valid=0;
    cancel_valid=0;

    #500 $finish;

end

endmodule
