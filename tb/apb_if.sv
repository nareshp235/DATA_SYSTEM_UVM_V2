//============================================================
// File Name   : apb_if.sv
// Description : APB interface used between UVM TB and DUT V2
//
// V2 Enhancements:
// - Retains V1 APB signals
// - Adds DPU interrupt
// - Adds Data Processor interrupt
//
// Purpose:
// - Bundles APB signals
// - Provides driver and monitor clocking blocks
// - Carries IRQ and reset signals
// - Physical connection between UVM TB and DUT
// - Driver drives APB through drv_cb
// - Monitor samples APB through mon_cb
//============================================================

interface apb_if (input logic pclk);

    //--------------------------------------------------------
    // Reset
    //--------------------------------------------------------
    logic preset_n;

    //--------------------------------------------------------
    // APB Signals
    //--------------------------------------------------------
    logic         psel;
    logic         penable;
    logic         pwrite;

    logic [15:0]  paddr;
    logic [31:0]  pwdata;

    logic [31:0]  prdata;
    logic         pready;
    logic         pslverr;

    //--------------------------------------------------------
    // Interrupt Signals
    //--------------------------------------------------------
    logic dc_irq;
    logic dp_irq;

    //========================================================
    // Driver Clocking Block
    //========================================================
    clocking drv_cb @(posedge pclk);

        default input #1step output #0;

        // Outputs driven by APB driver
        output psel;
        output penable;
        output pwrite;
        output paddr;
        output pwdata;

        // Inputs from DUT
        input  prdata;
        input  pready;
        input  pslverr;

        input  dc_irq;
	input  dp_irq;

    endclocking

    //========================================================
    // Monitor Clocking Block
    //========================================================
    clocking mon_cb @(posedge pclk);

        default input #1step;

	input preset_n;

        input psel;
        input penable;
        input pwrite;

        input paddr;
        input pwdata;

        input prdata;
        input pready;
        input pslverr;

        input dc_irq;
	input dp_irq;

    endclocking


    //========================================================
    // Modports
    //========================================================
    modport DRIVER (
        clocking drv_cb,
        input preset_n
    );

    modport MONITOR (
        clocking mon_cb
        //input preset_n
    );

endinterface
