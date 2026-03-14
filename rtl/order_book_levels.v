`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 05:47:24 AM
// Design Name: 
// Module Name: order_book_levels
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


module order_book_levels(
    input clk,
    input rst,

    input order_valid,
    input order_side,     // 0 buy 1 sell
    input [3:0] price,    // 16 levels
    input [7:0] qty,

    output reg trade_valid,
    output reg [3:0] trade_price,
    output reg [7:0] trade_qty
);

reg [7:0] bid_book [0:15];
reg [7:0] ask_book [0:15];

integer i;

always @(posedge clk) begin
    if(rst) begin
        for(i=0;i<16;i=i+1) begin
            bid_book[i] <= 0;
            ask_book[i] <= 0;
        end
        trade_valid <= 0;
    end
    else begin
        trade_valid <= 0;

        if(order_valid) begin

            if(order_side==0) begin
                // BUY

                if(ask_book[price] > 0) begin
                    trade_valid <= 1;
                    trade_price <= price;

                    if(qty <= ask_book[price]) begin
                        trade_qty <= qty;
                        ask_book[price] <= ask_book[price] - qty;
                    end
                    else begin
                        trade_qty <= ask_book[price];
                        ask_book[price] <= 0;
                    end
                end
                else begin
                    bid_book[price] <= bid_book[price] + qty;
                end

            end
            else begin
                // SELL

                if(bid_book[price] > 0) begin
                    trade_valid <= 1;
                    trade_price <= price;

                    if(qty <= bid_book[price]) begin
                        trade_qty <= qty;
                        bid_book[price] <= bid_book[price] - qty;
                    end
                    else begin
                        trade_qty <= bid_book[price];
                        bid_book[price] <= 0;
                    end
                end
                else begin
                    ask_book[price] <= ask_book[price] + qty;
                end

            end

        end

    end
end

endmodule
