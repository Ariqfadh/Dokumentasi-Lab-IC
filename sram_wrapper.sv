
module sram_wrapper #(
    parameter ADDR_WIDTH = 12,
    parameter DATA_WIDTH = 32,
    parameter BWE_WIDTH  = DATA_WIDTH
) (
    // Port A
    input wire [ADDR_WIDTH-1:0] AA,
    input wire [DATA_WIDTH-1:0] DA,
    input wire [ BWE_WIDTH-1:0] BWEBA,
    input wire                  WEBA,
    input wire                  CEBA,
    input wire                  CLKA,

    // Port B
    input wire [ADDR_WIDTH-1:0] AB,
    input wire [DATA_WIDTH-1:0] DB,
    input wire [ BWE_WIDTH-1:0] BWEBB,
    input wire                  WEBB,
    input wire                  CEBB,
    input wire                  CLKB,

    // Memory test port A
    input wire [ADDR_WIDTH-1:0] AMA,
    input wire [DATA_WIDTH-1:0] DMA,
    input wire [ BWE_WIDTH-1:0] BWEBMA,
    input wire                  WEBMA,
    input wire                  CEBMA,

    // Memory test port B
    input wire [ADDR_WIDTH-1:0] AMB,
    input wire [DATA_WIDTH-1:0] DMB,
    input wire [ BWE_WIDTH-1:0] BWEBMB,
    input wire                  WEBMB,
    input wire                  CEBMB,

    // Test controls
    input wire AWT,
    input wire BIST,
    input wire CLKM,

    // Outputs
    output wire [DATA_WIDTH-1:0] QA,
    output wire [DATA_WIDTH-1:0] QB
);

  xxxxx u_sram (  //sesuaikan dengan nama macro
      .AA   (AA),
      .DA   (DA),
      .BWEBA(BWEBA),
      .WEBA (WEBA),
      .CEBA (CEBA),
      .CLKA (CLKA),

      .AB   (AB),
      .DB   (DB),
      .BWEBB(BWEBB),
      .WEBB (WEBB),
      .CEBB (CEBB),
      .CLKB (CLKB),

      .AMA   (AMA),
      .DMA   (DMA),
      .BWEBMA(BWEBMA),
      .WEBMA (WEBMA),
      .CEBMA (CEBMA),

      .AMB   (AMB),
      .DMB   (DMB),
      .BWEBMB(BWEBMB),
      .WEBMB (WEBMB),
      .CEBMB (CEBMB),

      .AWT (AWT),
      .BIST(BIST),
      .CLKM(CLKM),

      .QA(QA),
      .QB(QB)
  );

endmodule

