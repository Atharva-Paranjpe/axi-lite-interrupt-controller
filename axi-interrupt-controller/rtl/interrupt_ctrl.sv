module interrupt_ctrl #(
    parameter NUM_IRQ = 4
)(
    input  logic              clk,
    input  logic              resetn,

    input  logic              wr_en,
    input  logic              rd_en,
    input  logic [31:0]       addr,
    input  logic [31:0]       wdata,
    output logic [31:0]       rdata,

    input  logic [NUM_IRQ-1:0] irq_in,
    output logic               irq_out
);

    // Register offsets
    localparam INT_STATUS_ADDR = 32'h00;
    localparam INT_ENABLE_ADDR = 32'h04;
    localparam INT_CLEAR_ADDR  = 32'h08;
    localparam INT_FORCE_ADDR  = 32'h0C;

    logic [NUM_IRQ-1:0] int_status;
    logic [NUM_IRQ-1:0] int_enable;

    // -----------------------------
    // INTERRUPT STATUS LOGIC
    // -----------------------------
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            int_status <= '0;
        end else begin
            // Hardware interrupts set status
            int_status <= int_status | irq_in;

            // Software force
            if (wr_en && addr == INT_FORCE_ADDR)
                int_status <= int_status | wdata[NUM_IRQ-1:0];

            // Software clear
            if (wr_en && addr == INT_CLEAR_ADDR)
                int_status <= int_status & ~wdata[NUM_IRQ-1:0];
        end
    end

    // -----------------------------
    // INTERRUPT ENABLE REGISTER
    // -----------------------------
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn)
            int_enable <= '0;
        else if (wr_en && addr == INT_ENABLE_ADDR)
            int_enable <= wdata[NUM_IRQ-1:0];
    end

    // -----------------------------
    // READ LOGIC
    // -----------------------------
    always_comb begin
        case (addr)
            INT_STATUS_ADDR: rdata = {{(32-NUM_IRQ){1'b0}}, int_status};
            INT_ENABLE_ADDR: rdata = {{(32-NUM_IRQ){1'b0}}, int_enable};
            default:         rdata = 32'h0;
        endcase
    end

    // -----------------------------
    // INTERRUPT OUTPUT
    // -----------------------------
    assign irq_out = |(int_status & int_enable);

endmodule
