`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 05:32:14 AM
// Design Name: 
// Module Name: order_book_top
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


module order_book_top(
    input clk,
    input rst,

    input        order_valid,
    input        order_side,     // 0 = buy, 1 = sell
    input [7:0]  order_price,
    input [7:0]  order_qty,

    output reg        trade_valid,
    output reg [7:0]  trade_price,
    output reg [7:0]  trade_qty
);

reg [7:0] best_bid_price;
reg [7:0] best_bid_qty;

reg [7:0] best_ask_price;
reg [7:0] best_ask_qty;

always @(posedge clk) begin
    if (rst) begin
        best_bid_price <= 0;
        best_bid_qty   <= 0;
        best_ask_price <= 8'hFF;
        best_ask_qty   <= 0;

        trade_valid <= 0;
    end
    else begin
        trade_valid <= 0;

        if (order_valid) begin

            // BUY ORDER
            if (order_side == 0) begin
                if (order_price >= best_ask_price && best_ask_qty != 0) begin
                    // MATCH
                    trade_valid <= 1;
                    trade_price <= best_ask_price;
                    trade_qty   <= (order_qty < best_ask_qty) ? order_qty : best_ask_qty;

                    best_ask_qty <= best_ask_qty - trade_qty;
                end
                else begin
                    // UPDATE BID
                    if (order_price > best_bid_price) begin
                        best_bid_price <= order_price;
                        best_bid_qty   <= order_qty;
                    end
                end
            end

            // SELL ORDER
            else begin
                if (order_price <= best_bid_price && best_bid_qty != 0) begin
                    // MATCH
                    trade_valid <= 1;
                    trade_price <= best_bid_price;
                    trade_qty   <= (order_qty < best_bid_qty) ? order_qty : best_bid_qty;

                    best_bid_qty <= best_bid_qty - trade_qty;
                end
                else begin
                    // UPDATE ASK
                    if (order_price < best_ask_price) begin
                        best_ask_price <= order_price;
                        best_ask_qty   <= order_qty;
                    end
                end
            end

        end
    end
end

endmodule
