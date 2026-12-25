`ifndef WS2812_H
`define WS2812_H

`ifdef WS2812_LEGACY
    `define WS2812_T0H_NS   350
    `define WS2812_T1H_NS   700
    `define WS2812_T0L_NS   800
    `define WS2812_T1L_NS   600
    `define WS2812_RESET_NS 50000
`elsif WS2812_V5 || WS2812_C
    `define WS2812_T0H_NS   300
    `define WS2812_T1H_NS   900
    `define WS2812_T0L_NS   900
    `define WS2812_T1L_NS   300
    `define WS2812_RESET_NS 300000
`else
    // Default: WS2812B
    `define WS2812_T0H_NS   400
    `define WS2812_T1H_NS   850
    `define WS2812_T0L_NS   850
    `define WS2812_T1L_NS   400
    `define WS2812_RESET_NS 50000
`endif


`endif // WS2812_H
