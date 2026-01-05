module axi_irq_assertions (
    input logic        ACLK,
    input logic        ARESETn,

    input logic [3:0]  irq_in,
    input logic [3:0]  int_status,
    input logic [3:0]  int_enable,
    input logic        irq_out
);

    // -------------------------------------------------
    // A1: IRQ output must match masked interrupt status
    // -------------------------------------------------
    property irq_masking_correct;
        @(posedge ACLK)
        disable iff (!ARESETn)
        irq_out == |(int_status & int_enable);
    endproperty

    assert property (irq_masking_correct)
        else $error("ASSERTION FAILED: irq_out masking incorrect");

    // -------------------------------------------------
    // A2: Interrupts must latch until cleared
    // -------------------------------------------------
    property interrupt_latches;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (int_status & irq_in) |=> (int_status & irq_in);
    endproperty

    assert property (interrupt_latches)
        else $error("ASSERTION FAILED: interrupt lost before clear");

    // -------------------------------------------------
    // A3: No IRQ when all interrupts disabled
    // -------------------------------------------------
    property no_irq_when_disabled;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (int_enable == 0) |-> (irq_out == 0);
    endproperty

    assert property (no_irq_when_disabled)
        else $error("ASSERTION FAILED: irq_out asserted while disabled");

endmodule
