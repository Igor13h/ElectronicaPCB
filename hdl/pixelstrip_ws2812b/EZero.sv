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
    
    localparam PIXEL_NUM = 128;
    
    logic data_r;
    logic [7:0] addr;
    logic [23:0] data;

    pixelstrip_ctrl 
    #(
        .CLK_FREQ_HZ(50_000_000),
        .PIXEL_NUM(PIXEL_NUM)
    )
    u_pixelstrip_ctrl(
        .i_clk(i_clk_global),
        .i_arst_n(i_arst_n),
        .i_ena('1),
        .o_data_r(data_r),
        .o_addr(addr),
        .i_data(data),
        .o_serial_data(o_front[0])
    );

    rom #(.DEPTH(PIXEL_NUM))
    u_rom(
        .i_clk(i_clk_global),
        .i_arst_n(i_arst_n),
        .i_data_r(data_r),
        .i_addr(addr),
        .o_data(data),
        .o_valid()
    );

endmodule