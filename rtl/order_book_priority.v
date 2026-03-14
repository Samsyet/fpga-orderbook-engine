`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 05:57:24 AM
// Design Name: 
// Module Name: order_book_priority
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


module order_book_priority(
    input clk,
    input rst,

    input order_valid,
    input order_side,        // 0 = buy 1 = sell
    input [3:0] price,
    input [7:0] qty,

    output reg trade_valid,
    output reg [3:0] trade_price,
    output reg [7:0] trade_qty
);

reg [7:0] bid_book [0:15];
reg [7:0] ask_book [0:15];

integer i;

reg [3:0] best_ask;
reg [3:0] best_bid;
reg ask_found;
reg bid_found;

always @(*) begin
    best_ask = 0;
    best_bid = 0;
    ask_found = 0;
    bid_found = 0;

    // find lowest ask
    for(i=0;i<16;i=i+1) begin
        if(!ask_found && ask_book[i] > 0) begin
            best_ask = i;
            ask_found = 1;
        end
    end

    // find highest bid
    for(i=15;i>=0;i=i-1) begin
        if(!bid_found && bid_book[i] > 0) begin
            best_bid = i;
            bid_found = 1;
        end
    end
end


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

                if(ask_found && price >= best_ask) begin
                    trade_valid <= 1;
                    trade_price <= best_ask;

                    if(qty <= ask_book[best_ask]) begin
                        trade_qty <= qty;
                        ask_book[best_ask] <= ask_book[best_ask] - qty;
                    end
                    else begin
                        trade_qty <= ask_book[best_ask];
                        ask_book[best_ask] <= 0;
                    end
                end
                else begin
                    bid_book[price] <= bid_book[price] + qty;
                end

            end
            else begin
                // SELL

                if(bid_found && price <= best_bid) begin
                    trade_valid <= 1;
                    trade_price <= best_bid;

                    if(qty <= bid_book[best_bid]) begin
                        trade_qty <= qty;
                        bid_book[best_bid] <= bid_book[best_bid] - qty;
                    end
                    else begin
                        trade_qty <= bid_book[best_bid];
                        bid_book[best_bid] <= 0;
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
