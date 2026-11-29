//============================================================
// File Name   : data_sys_top.sv
// Description : Top-level integration
//
// Integrates:
// - APB register block
// - Data Controller(DC)
// - Data Processor(DP)
// - Shared SRAM
//
// SRAM ownership:
// - DC owns SRAM while dc_busy = 1
// - DP owns SRAM while dp_busy = 1
//
//             Shared SRAM
//                 ▲
//                 │
//      |----------+-----------|
//      │                      │
//      │                      │
//   Data Controller       Data Processor
//   read + write           read only
//      │                      │
//      └──── arbitration ─────┘
//
//============================================================

module data_sys_top (

    input  logic         pclk,
    input  logic         preset_n,

    //========================================================
    // APB Interface
    //========================================================
    input  logic         psel,
    input  logic         penable,
    input  logic         pwrite,
    input  logic [15:0]  paddr,
    input  logic [31:0]  pwdata,

    output logic [31:0]  prdata,
    output logic         pready,
    output logic         pslverr,

    //========================================================
    // Interrupt Outputs
    //========================================================
    output logic         dc_irq,
    output logic         dp_irq

);

    //========================================================
    // DC Configuration / Control
    //========================================================
    logic [7:0]   dc_src_addr;
    logic [7:0]   dc_dst_addr;
    logic [15:0]  dc_length;
    logic         dc_start;
    logic         dc_irq_clear;

    //========================================================
    // DC Status
    //========================================================
    logic dc_busy;
    logic dc_done;
    logic dc_error;

    //========================================================
    // DP Configuration / Control
    //========================================================
    logic [7:0]   dp_src_addr;
    logic [15:0]  dp_length;
    logic         dp_start;
    logic         dp_irq_clear;

    //========================================================
    // DP Status / Result
    //========================================================
    logic         dp_busy;
    logic         dp_done;
    logic         dp_error;
    logic [31:0]  dp_result;

    //========================================================
    // DC SRAM Interface
    //========================================================
    logic         dc_sram_we;
    logic [7:0]   dc_sram_waddr;
    logic [31:0]  dc_sram_wdata;
    logic [7:0]   dc_sram_raddr;
    logic [31:0]  dc_sram_rdata;

    //========================================================
    // DP SRAM Interface
    //========================================================
    logic [7:0]   dp_sram_raddr;
    logic [31:0]  dp_sram_rdata;

    //========================================================
    // Shared SRAM Interface
    //========================================================
    logic         sram_we;
    logic [7:0]   sram_waddr;
    logic [31:0]  sram_wdata;

    logic [7:0]   sram_raddr;
    logic [31:0]  sram_rdata;

    //========================================================
    // APB Register Block
    //========================================================
    apb_slave_reg u_apb_slave_reg (

        .pclk              (pclk),
        .preset_n          (preset_n),

        .psel              (psel),
        .penable           (penable),
        .pwrite            (pwrite),
        .paddr             (paddr),
        .pwdata            (pwdata),

        .prdata            (prdata),
        .pready            (pready),
        .pslverr           (pslverr),

        //----------------------------------------------------
        // DC Interface
        //----------------------------------------------------
        .dc_src_addr      (dc_src_addr),
        .dc_dst_addr      (dc_dst_addr),
        .dc_length        (dc_length),
        .dc_start         (dc_start),
        .dc_irq_clear     (dc_irq_clear),

        .dc_busy          (dc_busy),
        .dc_done          (dc_done),
        .dc_error         (dc_error),
        .dc_irq_status    (dc_irq),

        //----------------------------------------------------
        // DP Interface
        //----------------------------------------------------
        .dp_src_addr     (dp_src_addr),
        .dp_length       (dp_length),
        .dp_start        (dp_start),
        .dp_irq_clear    (dp_irq_clear),

        .dp_busy         (dp_busy),
        .dp_done         (dp_done),
        .dp_error        (dp_error),
        .dp_result       (dp_result),
        .dp_irq_status   (dp_irq)

    );

    //========================================================
    // Data Controller
    //========================================================
    data_controller u_data_controller (

        .clk            (pclk),
        .rst_n          (preset_n),

        .start          (dc_start),
        .src_addr       (dc_src_addr),
        .dst_addr       (dc_dst_addr),
        .length         (dc_length),
        .irq_clear      (dc_irq_clear),

        .sram_we        (dc_sram_we),
        .sram_waddr     (dc_sram_waddr),
        .sram_wdata     (dc_sram_wdata),

        .sram_raddr     (dc_sram_raddr),
        .sram_rdata     (dc_sram_rdata),

        .busy           (dc_busy),
        .done           (dc_done),
        .error          (dc_error),
        .irq            (dc_irq)

    );

    //========================================================
    // Data Processor
    //========================================================
    data_processor u_data_processor (

        .clk            (pclk),
        .rst_n          (preset_n),

        .start          (dp_start),
        .src_addr       (dp_src_addr),
        .length         (dp_length),
        .irq_clear      (dp_irq_clear),

        .sram_raddr     (dp_sram_raddr),
        .sram_rdata     (dp_sram_rdata),

        .busy           (dp_busy),
        .done           (dp_done),
        .error          (dp_error),
        .result         (dp_result),
        .irq            (dp_irq)

    );

    //========================================================
    // SRAM Arbitration
    //
    // Priority:
    //   1. DPU
    //   2. Processor
    //
    // Processor only reads SRAM.
    // DPU can read and write SRAM.
    //========================================================

    always_comb begin

      //----------------------------------------------------
      // Safe defaults
      //----------------------------------------------------
      sram_we    = 1'b0;
      sram_waddr = '0;
      sram_wdata = '0;
      sram_raddr = '0;

      //----------------------------------------------------
      // DPU owns SRAM while active
      //----------------------------------------------------
      if (dc_busy) begin
        sram_we    = dc_sram_we;
        sram_waddr = dc_sram_waddr;
        sram_wdata = dc_sram_wdata;
        sram_raddr = dc_sram_raddr;
      end

      //----------------------------------------------------
      // Processor owns SRAM when DPU is idle
      //----------------------------------------------------
      else if (dp_busy) begin
        sram_we    = 1'b0;
        sram_waddr = '0;
        sram_wdata = '0;
        sram_raddr = dp_sram_raddr;
      end

    end

    //========================================================
    // Shared SRAM Read Data
    //========================================================

    assign dc_sram_rdata = sram_rdata;
    assign dp_sram_rdata = sram_rdata;

    //========================================================
    // SRAM Model
    //========================================================
    sram_model u_sram_model (

      .clk        (pclk),
      .rst_n      (preset_n),

      .we         (sram_we),
      .waddr      (sram_waddr),
      .wdata      (sram_wdata),

      .raddr      (sram_raddr),
      .rdata      (sram_rdata)

    );

endmodule
