module axi_irq_top (
    input  logic        ACLK,
    input  logic        ARESETn,

    // AXI-Lite Write Address Channel
    input  logic        AWVALID,
    output logic        AWREADY,
    input  logic [31:0] AWADDR,

    // AXI-Lite Write Data Channel
    input  logic        WVALID,
    output logic        WREADY,
    input  logic [31:0] WDATA,

    // AXI-Lite Write Response Channel
    output logic        BVALID,
    input  logic        BREADY,

    // AXI-Lite Read Address Channel
    input  logic        ARVALID,
    output logic        ARREADY,
    input  logic [31:0] ARADDR,

    // AXI-Lite Read Data Channel
    output logic        RVALID,
    input  logic        RREADY,
    output logic [31:0] RDATA,

    // Interrupts
    input  logic [3:0]  irq_in,
    output logic        irq_out
);

    // Internal register interface
    logic        wr_en;
    logic        rd_en;
    logic [31:0] addr;
    logic [31:0] wdata;
    logic [31:0] rdata;

    // AXI-Lite slave interface
    axi_lite_slave_if u_axi_if (
        .ACLK     (ACLK),
        .ARESETn  (ARESETn),
        .AWVALID  (AWVALID),
        .AWREADY  (AWREADY),
        .AWADDR   (AWADDR),
        .WVALID   (WVALID),
        .WREADY   (WREADY),
        .WDATA    (WDATA),
        .BVALID   (BVALID),
        .BREADY   (BREADY),
        .ARVALID  (ARVALID),
        .ARREADY  (ARREADY),
        .ARADDR   (ARADDR),
        .RVALID   (RVALID),
        .RREADY   (RREADY),
        .RDATA    (RDATA),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .addr     (addr),
        .wdata    (wdata),
        .rdata    (rdata)
    );

    // Interrupt controller
    interrupt_ctrl u_intc (
        .clk       (ACLK),
        .resetn    (ARESETn),
        .wr_en     (wr_en),
        .rd_en     (rd_en),
        .addr      (addr),
        .wdata     (wdata),
        .rdata     (rdata),
        .irq_in    (irq_in),
        .irq_out   (irq_out)
    );

endmodule
