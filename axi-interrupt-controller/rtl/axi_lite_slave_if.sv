module axi_lite_slave_if #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  logic                  ACLK,
    input  logic                  ARESETn,

    // Write address channel
    input  logic                  AWVALID,
    output logic                  AWREADY,
    input  logic [ADDR_WIDTH-1:0] AWADDR,

    // Write data channel
    input  logic                  WVALID,
    output logic                  WREADY,
    input  logic [DATA_WIDTH-1:0] WDATA,

    // Write response channel
    output logic                  BVALID,
    input  logic                  BREADY,

    // Read address channel
    input  logic                  ARVALID,
    output logic                  ARREADY,
    input  logic [ADDR_WIDTH-1:0] ARADDR,

    // Read data channel
    output logic                  RVALID,
    input  logic                  RREADY,
    output logic [DATA_WIDTH-1:0] RDATA,

    // Register interface
    output logic                  wr_en,
    output logic                  rd_en,
    output logic [ADDR_WIDTH-1:0] addr,
    output logic [DATA_WIDTH-1:0] wdata,
    input  logic [DATA_WIDTH-1:0] rdata
);

    // Simple AXI-Lite handshake (single-cycle accept)
    assign AWREADY = 1'b1;
    assign WREADY  = 1'b1;
    assign ARREADY = 1'b1;

    // Write enable
    assign wr_en = AWVALID & WVALID;
    assign addr  = AWVALID ? AWADDR : ARADDR;
    assign wdata = WDATA;

    // Read enable
    assign rd_en = ARVALID;

    // Write response
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn)
            BVALID <= 1'b0;
        else if (wr_en)
            BVALID <= 1'b1;
        else if (BREADY)
            BVALID <= 1'b0;
    end

    // Read response
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            RVALID <= 1'b0;
            RDATA  <= '0;
        end else if (rd_en) begin
            RVALID <= 1'b1;
            RDATA  <= rdata;
        end else if (RREADY) begin
            RVALID <= 1'b0;
        end
    end

endmodule
