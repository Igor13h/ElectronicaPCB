// top usermodule
module EZero(
    // 50 MHz
    input logic i_clk_global,
    input logic i_arst_n,
    // 2.08 MHz
    input logic i_clk_OSCH,

    // external IO
    input logic [19:0] i_left,
    input logic [19:0] i_right,
    input logic [13:0] i_front,

    output logic [19:0] o_left,
    output logic [19:0] o_right,
    output logic [13:0] o_front,
    // internal IO(BUS)
    input logic [10:0]  i_lbus,
    output logic [10:0] o_lbus
);
    led_indicators u_leds(
        .i_clk(i_clk_global),
        .i_arst_n(i_arst_n),
        .o_led(o_front[7:0])
    );
endmodule