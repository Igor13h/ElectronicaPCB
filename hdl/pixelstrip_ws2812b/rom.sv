`include "ws2812.vh"

module rom #(
    parameter int DEPTH = 16
)(
    input  logic        i_clk,
    input  logic        i_arst_n,
    input  logic        i_data_r,
    input  logic [7:0]  i_addr,
    output logic [23:0] o_data,
    output logic        o_valid
);

    function automatic logic [23:0] rgb24(
        input logic [7:0] r,
        input logic [7:0] g,
        input logic [7:0] b
    );
        rgb24 = {r, g, b};
    endfunction

    localparam logic [23:0] PALETTE [0:15] = '{
        rgb24(8'h48, 8'h10, 8'h08),
        rgb24(8'h58, 8'h18, 8'h0A),
        rgb24(8'h68, 8'h24, 8'h08),
        rgb24(8'h70, 8'h34, 8'h06),
        rgb24(8'h54, 8'h2A, 8'h12),
        rgb24(8'h3A, 8'h18, 8'h2E),
        rgb24(8'h26, 8'h0E, 8'h48),
        rgb24(8'h18, 8'h08, 8'h5C),
        rgb24(8'h14, 8'h0A, 8'h64),
        rgb24(8'h24, 8'h16, 8'h68),
        rgb24(8'h3C, 8'h28, 8'h64),
        rgb24(8'h56, 8'h42, 8'h5C),
        rgb24(8'h6A, 8'h5E, 8'h52),
        rgb24(8'h64, 8'h6C, 8'h3E),
        rgb24(8'h48, 8'h54, 8'h28),
        rgb24(8'h24, 8'h2C, 8'h18)
    };

    logic [23:0] mem [0:DEPTH-1];

    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = PALETTE[i % 16];
        end
    end

    always_ff @(posedge i_clk or negedge i_arst_n) begin
        if (!i_arst_n) begin
            o_data  <= 24'h00_00_00;
            o_valid <= 1'b0;
        end else begin
            o_valid <= i_data_r;
            if (i_data_r) begin
                o_data <= (i_addr < DEPTH) ? mem[i_addr] : 24'h00_00_00;
            end
        end
    end

endmodule