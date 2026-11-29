module led_indicators(
    input logic i_clk,
    input logic i_arst_n,
    
    output logic [7:0] o_led
);
    // if clk 50 MHz
    localparam FREQ_CLK = 50_000_000;
    localparam LED_FREQ = 10;
    
    logic [$clog2(FREQ_CLK)-1:0] cnt;

    always_ff @(posedge i_clk or negedge i_arst_n) begin
        if(~i_arst_n) begin
            cnt <= '0;
        end else begin
            cnt <= cnt + 1'b1;
        end
    end
    
    assign o_led = cnt[$clog2(FREQ_CLK)-1:$clog2(FREQ_CLK)-8];

endmodule