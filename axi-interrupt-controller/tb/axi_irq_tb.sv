module axi_irq_tb;

    // Clock / reset
    logic ACLK;
    logic ARESETn;

    // AXI-Lite signals
    logic        AWVALID;
    logic        AWREADY;
    logic [31:0] AWADDR;

    logic        WVALID;
    logic        WREADY;
    logic [31:0] WDATA;

    logic        BVALID;
    logic        BREADY;

    logic        ARVALID;
    logic        ARREADY;
    logic [31:0] ARADDR;

    logic        RVALID;
    logic        RREADY;
    logic [31:0] RDATA;

    // Interrupts
    logic [3:0] irq_in;
    logic       irq_out;

    // DUT
    axi_irq_top dut (.*);

    // Clock (100 MHz)
    always #5 ACLK = ~ACLK;

    // -----------------------------
    // AXI-Lite write task
    // -----------------------------
    task axi_write(input [31:0] addr, input [31:0] data);
        begin
            @(posedge ACLK);
            AWVALID <= 1;
            WVALID  <= 1;
            AWADDR  <= addr;
            WDATA   <= data;
            BREADY  <= 1;

            @(posedge ACLK);
            AWVALID <= 0;
            WVALID  <= 0;

            wait (BVALID);
            @(posedge ACLK);
            BREADY <= 0;
        end
    endtask

    // -----------------------------
    // AXI-Lite read task
    // -----------------------------
    task axi_read(input [31:0] addr);
        begin
            @(posedge ACLK);
            ARVALID <= 1;
            ARADDR  <= addr;
            RREADY  <= 1;

            @(posedge ACLK);
            ARVALID <= 0;

            wait (RVALID);
            @(posedge ACLK);
            RREADY <= 0;
        end
    endtask

    initial begin
        $dumpfile("axi_irq_wave.vcd");
        $dumpvars(0, axi_irq_tb);

        // Init
        ACLK    = 0;
        ARESETn= 0;
        AWVALID= 0;
        WVALID = 0;
        BREADY = 0;
        ARVALID= 0;
        RREADY = 0;
        AWADDR = 0;
        WDATA  = 0;
        ARADDR = 0;
        irq_in = 0;

        // Reset
        #20 ARESETn = 1;

        // Enable interrupts [3:0]
        axi_write(32'h04, 32'hF);

        // Raise external interrupt 1
        irq_in[1] = 1'b1;
        #20;

        // Read status
        axi_read(32'h00);

        // Clear interrupt 1
        axi_write(32'h08, 32'h2);

        // Force interrupt 2 via software
        axi_write(32'h0C, 32'h4);

        #50 $finish;
    end
// -------------------------------------------------
// Bind assertions (non-intrusive)
// -------------------------------------------------
axi_irq_assertions u_axi_irq_assertions (
    .ACLK       (ACLK),
    .ARESETn    (ARESETn),
    .irq_in     (irq_in),
    .int_status (dut.u_intc.int_status),
    .int_enable (dut.u_intc.int_enable),
    .irq_out    (irq_out)
);

endmodule
