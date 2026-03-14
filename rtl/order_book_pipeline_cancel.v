`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/14/2026 06:14:50 AM
// Design Name: 
// Module Name: order_book_pipeline_cancel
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


module order_book_pipeline_cancel(
    input clk,
    input rst,

    /* ADD ORDER */
    input order_valid,
    input order_side,        // 0 buy 1 sell
    input [4:0] price,
    input [7:0] qty,

    /* CANCEL ORDER */
    input cancel_valid,
    input cancel_side,
    input [4:0] cancel_price,
    input [7:0] cancel_qty,

    output reg trade_valid,
    output reg [4:0] trade_price,
    output reg [7:0] trade_qty
);

reg [7:0] bid_book [0:31];
reg [7:0] ask_book [0:31];

integer i;

/* ---------- PIPELINE STAGE 0 ---------- */
reg s0_valid;
reg s0_side;
reg [4:0] s0_price;
reg [7:0] s0_qty;

/* ---------- PIPELINE STAGE 1 ---------- */
reg s1_valid;
reg s1_side;
reg [4:0] s1_price;
reg [7:0] s1_qty;

reg [4:0] best_ask;
reg [4:0] best_bid;
reg ask_found;
reg bid_found;


/* stage0 register */
always @(posedge clk) begin
    if(rst) begin
        s0_valid <= 0;
    end else begin
        s0_valid <= order_valid;
        s0_side  <= order_side;
        s0_price <= price;
        s0_qty   <= qty;
    end
end


/* combinational scan */
always @(*) begin
    best_ask = 0;
    best_bid = 0;
    ask_found = 0;
    bid_found = 0;

    for(i=0;i<32;i=i+1) begin
        if(!ask_found && ask_book[i] > 0) begin
            best_ask = i;
            ask_found = 1;
        end
    end

    for(i=31;i>=0;i=i-1) begin
        if(!bid_found && bid_book[i] > 0) begin
            best_bid = i;
            bid_found = 1;
        end
    end
end


/* stage1 register */
always @(posedge clk) begin
    if(rst) begin
        s1_valid <= 0;
    end else begin
        s1_valid <= s0_valid;
        s1_side  <= s0_side;
        s1_price <= s0_price;
        s1_qty   <= s0_qty;
    end
end


/* stage2: cancel + match + update */
always @(posedge clk) begin
    if(rst) begin
        trade_valid <= 0;
        for(i=0;i<32;i=i+1) begin
            bid_book[i] <= 0;
            ask_book[i] <= 0;
        end
    end
    else begin

        trade_valid <= 0;

        /* ---------- CANCEL LOGIC ---------- */
        if(cancel_valid) begin

            if(cancel_side==0) begin
                // cancel bid
                if(bid_book[cancel_price] <= cancel_qty)
                    bid_book[cancel_price] <= 0;
                else
                    bid_book[cancel_price] <= bid_book[cancel_price] - cancel_qty;
            end
            else begin
                // cancel ask
                if(ask_book[cancel_price] <= cancel_qty)
                    ask_book[cancel_price] <= 0;
                else
                    ask_book[cancel_price] <= ask_book[cancel_price] - cancel_qty;
            end

        end

        /* ---------- MATCH LOGIC ---------- */
        else if(s1_valid) begin

            if(s1_side==0) begin
                // BUY

                if(ask_found && s1_price >= best_ask) begin
                    trade_valid <= 1;
                    trade_price <= best_ask;

                    if(s1_qty <= ask_book[best_ask]) begin
                        trade_qty <= s1_qty;
                        ask_book[best_ask] <= ask_book[best_ask] - s1_qty;
                    end
                    else begin
                        trade_qty <= ask_book[best_ask];
                        ask_book[best_ask] <= 0;
                    end
                end
                else begin
                    bid_book[s1_price] <= bid_book[s1_price] + s1_qty;
                end

            end
            else begin
                // SELL

                if(bid_found && s1_price <= best_bid) begin
                    trade_valid <= 1;
                    trade_price <= best_bid;

                    if(s1_qty <= bid_book[best_bid]) begin
                        trade_qty <= s1_qty;
                        bid_book[best_bid] <= bid_book[best_bid] - s1_qty;
                    end
                    else begin
                        trade_qty <= bid_book[best_bid];
                        bid_book[best_bid] <= 0;
                    end
                end
                else begin
                    ask_book[s1_price] <= ask_book[s1_price] + s1_qty;
                end

            end

        end

    end
end

endmodule
