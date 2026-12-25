`include "ws2812.vh"
module pixelstrip_ctrl #(
    parameter int CLK_FREQ_HZ = 50_000_000,
    parameter [7:0] PIXEL_NUM = 8'd16
)(
    input i_clk,
    input i_arst_n,
    input i_ena,

    input [23:0] i_data,
    output logic o_data_r,
    output logic [7:0] o_addr,

    output logic o_serial_data
);

    typedef enum logic [2:0] {
        ST_IDLE             = 3'b000,
        ST_START_PIXEL      = 3'b001,
        ST_START_PIXEL_FINI = 3'b010,
        ST_FETCH_PIXEL      = 3'b011,
        ST_WAIT_PIXEL       = 3'b100,
        ST_RESET_PIXEL      = 3'b101,
        ST_RESET_PIXEL_WAIT = 3'b110
    } st_t;

    localparam RESET_NS = `WS2812_RESET_NS;
    localparam int RESET_CLKs = int'(((64'(RESET_NS)   * 64'(CLK_FREQ_HZ)) + 64'd999_999_999) / 64'd1_000_000_000);
    localparam int RESET_CLKs_BWIDTH = $clog2(RESET_CLKs+1);
    logic [7:0] addr_cnt;
    logic [RESET_CLKs_BWIDTH:0] reset_cnt;
    st_t st;
    logic [23:0] pixel_data;
    logic pixel_start;
    logic pixel_rdy;

    ws2812b_ctrl u_ws2812b_ctrl(
        .i_clk         (i_clk),
        .i_rst_n       (i_arst_n),
        .i_ena         (pixel_start),
        .i_r           (pixel_data[23:16]),
        .i_g           (pixel_data[15:8]),
        .i_b           (pixel_data[7:0]),
        .o_rdy         (pixel_rdy),
        .o_serial_data (o_serial_data)
    );

    always_ff @(posedge i_clk or negedge i_arst_n) begin
        if(!i_arst_n) begin
            addr_cnt <= '0;
            pixel_data <= '0;
            st <= ST_RESET_PIXEL;
            o_data_r <= '0;
            pixel_start <= '0;
            reset_cnt <= '0;
        end else begin
            case(st)
                ST_IDLE: begin
                    if(i_ena) begin
                        st <= ST_FETCH_PIXEL;
                        o_data_r <= '1;
                        addr_cnt <= '0;
                    end
                end
                ST_START_PIXEL: begin
                    if(pixel_rdy) begin
                        st <= ST_START_PIXEL_FINI;
                        pixel_start <= '1;
                        pixel_data <= i_data;
                    end
                end
                ST_START_PIXEL_FINI: begin
                    st <= ST_WAIT_PIXEL;
                    pixel_start <= '0;
                end
                ST_WAIT_PIXEL: begin
                    if(pixel_rdy == '1) begin
                        if(addr_cnt == PIXEL_NUM-1'b1) begin
                            st <= ST_RESET_PIXEL;
                        end else begin
                            addr_cnt <= addr_cnt + 1'b1;
                            o_data_r <= '1;
                            st <= ST_FETCH_PIXEL;
                        end
                    end
                end
                ST_FETCH_PIXEL: begin
                    st <= ST_START_PIXEL;
                    o_data_r <= '0;
                end

                ST_RESET_PIXEL: begin
                    reset_cnt <= RESET_CLKs_BWIDTH'(RESET_CLKs);
                    st <= ST_RESET_PIXEL_WAIT;
                end
                ST_RESET_PIXEL_WAIT: begin
                    if(reset_cnt == '0) begin
                        st <= ST_IDLE;
                    end else begin
                        reset_cnt <= reset_cnt - 1'b1;
                    end
                end
            endcase
        end
    end
    assign o_addr = addr_cnt;
endmodule