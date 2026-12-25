`timescale 1ns/1ps
`include "ws2812.vh"
module ws2812b_ctrl #(
    parameter int CLK_FREQ_HZ = 50_000_000
) (
    input  logic       i_clk,
    input  logic       i_rst_n,
    input  logic       i_ena,

    input  logic [7:0] i_r,
    input  logic [7:0] i_g,
    input  logic [7:0] i_b,

    output logic       o_rdy,
    output logic       o_serial_data
);

    typedef enum logic [1:0] {
        ST_IDLE,
        ST_TH,
        ST_TL,
        ST_SHL
    } st_t;

    typedef longint unsigned u64_t;

    localparam int T0H_NS   = `WS2812_T0H_NS;
    localparam int T1H_NS   = `WS2812_T1H_NS;
    localparam int T0L_NS   = `WS2812_T0L_NS;
    localparam int T1L_NS   = `WS2812_T1L_NS;
    //localparam int RESET_NS = `WS2812_RESET_NS;

    localparam unsigned T0H_CLKs   = 32'(((u64_t'(T0H_NS)   * u64_t'(CLK_FREQ_HZ)) + 64'd999_999_999) / 64'd1_000_000_000);
    localparam unsigned T1H_CLKs   = 32'(((u64_t'(T1H_NS)   * u64_t'(CLK_FREQ_HZ)) + 64'd999_999_999) / 64'd1_000_000_000);
    localparam unsigned T0L_CLKs   = 32'(((u64_t'(T0L_NS)   * u64_t'(CLK_FREQ_HZ)) + 64'd999_999_999) / 64'd1_000_000_000);
    localparam unsigned T1L_CLKs   = 32'(((u64_t'(T1L_NS)   * u64_t'(CLK_FREQ_HZ)) + 64'd999_999_999) / 64'd1_000_000_000);

    localparam int unsigned T0_TOTAL = T0H_CLKs + T0L_CLKs;
    localparam int unsigned T1_TOTAL = T1H_CLKs + T1L_CLKs;
    localparam int unsigned TMAX     = (T0_TOTAL > T1_TOTAL) ? T0_TOTAL : T1_TOTAL;
    localparam int unsigned CNT_W    = (TMAX > 1) ? $clog2(TMAX) : '1;

    // MSB-first wire order: G[7:0] -> R[7:0] -> B[7:0]
    logic [23:0]      shl_pixel_data;
    logic [CNT_W-1:0] tcnt;
    logic [4:0]       shl_cnt;
    st_t              st;

    always_ff @(posedge i_clk or negedge i_rst_n) begin : FSM
        if (!i_rst_n) begin
            st             <= ST_IDLE;
            shl_pixel_data <= '0;
            tcnt           <= '0;
            shl_cnt        <= '0;
            o_serial_data  <= 1'b0;
        end else begin
            case (st)
                ST_IDLE: begin
                    o_serial_data <= 1'b0;
                    if (i_ena) begin
                        shl_pixel_data <= {i_g, i_r, i_b};
                        shl_cnt        <= 5'd24;
                        st             <= ST_SHL;
                    end
                end

                ST_SHL: begin
                    if (shl_cnt == 5'd0) begin
                        o_serial_data <= 1'b0;
                        st            <= ST_IDLE;
                    end else begin
                        shl_cnt       <= shl_cnt - 5'd1;
                        o_serial_data <= 1'b1;
                        tcnt          <= shl_pixel_data[23] ? CNT_W'(T1H_CLKs - 1) : CNT_W'(T0H_CLKs - 1);
                        st            <= ST_TH;
                    end
                end

                ST_TH: begin
                    o_serial_data <= 1'b1;
                    if (tcnt == '0) begin
                        tcnt <= shl_pixel_data[23] ? CNT_W'(T1L_CLKs - 1) : CNT_W'(T0L_CLKs - 1);
                        st   <= ST_TL;
                    end else begin
                        tcnt <= tcnt - 1'b1;
                    end
                end

                ST_TL: begin
                    o_serial_data <= 1'b0;
                    if (tcnt == '0) begin
                        shl_pixel_data <= {shl_pixel_data[22:0], 1'b0};
                        st             <= ST_SHL;
                    end else begin
                        tcnt <= tcnt - 1'b1;
                    end
                end

                default: begin
                    st            <= ST_IDLE;
                    o_serial_data <= 1'b0;
                end
            endcase
        end
    end

    assign o_rdy = (st == ST_IDLE);

endmodule
