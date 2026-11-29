// TOP module for EZero PCB, positively do not edit
`ifndef OSCH_TICKS_BEFORE_RST_16B
`define OSCH_TICKS_BEFORE_RST_16B   16'd10000
`endif
`ifndef OSCH_NOM_FREQ
`define OSCH_NOM_FREQ "2.08"
`endif

module top_EZerov1(
    // for eZero 50 MHz clk
    input CLK_GLOBAL,
    // PINS
    inout [19:0] L_IO,
    inout [19:0] R_IO,
    inout [13:0] F_IO,
    // PICO-FPGA BUS
    inout [10:0]   LBUS,
    // SPI to pico
    input  FPGA_SPI_MCLK,
    output FPGA_SPI_SO,
    output FPGA_SPI_SI,
    input  FPGA_SPI_SN,
    // I2C to pico
    input FPGA_I2C_SCL,
    inout FPGA_I2C_SDA
);
    // output pads
    wire [19:0] l_o;
    wire [19:0] r_o;
    wire [13:0] f_o;
    wire [10:0] lbus_o;

    // input pads
    wire [19:0] l_i;
    wire [19:0] r_i;
    wire [13:0] f_i;
    wire [10:0] lbus_i;

    // ASIC peripheral pins
    wire osch_clk;

    // additional control
    reg global_arst_n = 1'b0;

`ifdef ALLOW_LEFT_OUTPUT
    assign L_IO          = l_o;
`else
    assign L_IO          = {{20{1'bz}}};
`endif

`ifdef ALLOW_RIGHT_OUTPUT
    assign R_IO          = r_o;
`else
    assign R_IO          = {20{1'bz}};
`endif

`ifdef ALLOW_FRONT_OUTPUT 
    assign F_IO          = f_o;
`else
    assign F_IO          = {14{1'bz}};
`endif

`ifdef ALLOW_LBUS_OUTPUT
    assign LBUS             = lbus_o;
`else
    assign LBUS             = {11{1'bz}};
`endif
    // inputs
    assign l_i    = L_IO;
    assign r_i    = R_IO;
    assign f_i    = F_IO;
    assign lbus_i = LBUS;

    // SPI & I2C
    assign FPGA_SPI_SO   = 1'bz;
    assign FPGA_SPI_SI   = 1'bz;
    assign FPGA_SPI_SN   = 1'bz;
    assign FPGA_I2C_SDA  = 1'bz;

    OSCH #(
        .NOM_FREQ(`OSCH_NOM_FREQ)
        ) 
    u_OSCH
    (
        .STDBY(1'b0), 
        .OSC(osch_clk), 
        .SEDSTDBY()
    );

    // reset counter for usr logic
    reg [15:0] rst_cnt = {16{1'b0}};
    always @(posedge osch_clk) begin
        if(rst_cnt == `OSCH_TICKS_BEFORE_RST_16B) begin
            global_arst_n <= 1'b1;
        end  else begin
            rst_cnt <= rst_cnt + 16'b1;
        end
    end

    EZero u_EZero(
        .i_clk_global(CLK_GLOBAL),
        .i_arst_n(global_arst_n),
        .i_clk_OSCH(osch_clk),

        // IO
        .i_left(l_i),
        .i_right(r_i),
        .i_front(f_i),
        .i_lbus(lbus_i),

        .o_left(l_o),
        .o_right(r_o),
        .o_front(f_o),
        .o_lbus(lbus_o)
    );
endmodule