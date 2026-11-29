//============================================================
// File Name   : data_processor.sv
// Description : Simple SRAM data processor for DPU V2
//
// Function:
// - Reads LENGTH words from SRAM starting at SRC_ADDR
// - Accumulates all 32-bit words
// - Stores final sum in RESULT
// - Raises IRQ on completion
//
// FSM:
// DP_IDLE
//    -> DP_READ
//    -> DP_ACCUM
//    -> DP_READ ... repeated
//    -> DP_DONE
//
// Error:
// - LENGTH == 0
// - SRC_ADDR + LENGTH > SRAM_DEPTH
//============================================================

`include "common_types.svh"
// dut.vc have +incdir+common,
// so don't need: `include "../common/common_types.svh"

module data_processor (

    input  logic         clk,
    input  logic         rst_n,

    //--------------------------------------------------------
    // Configuration / Control
    //--------------------------------------------------------
    input  logic         start,
    input  logic [7:0]   src_addr,
    input  logic [15:0]  length,
    input  logic         irq_clear,

    //--------------------------------------------------------
    // SRAM Read Interface
    //--------------------------------------------------------
    output logic [7:0]   sram_raddr,
    input  logic [31:0]  sram_rdata,

    //--------------------------------------------------------
    // Status / Result
    //--------------------------------------------------------
    output logic         busy,
    output logic         done,
    output logic         error,
    output logic [31:0]  result,
    output logic         irq

);

    //========================================================
    // FSM
    //========================================================

    dp_state_t current_state;
    dp_state_t next_state;

    //========================================================
    // Internal Registers
    //========================================================

    logic [7:0]  src_ptr;
    logic [15:0] process_count;

    logic [31:0] accumulator;

    //========================================================
    // State Name
    //========================================================

    function string state_name(dp_state_t state);

        case (state)

            DP_IDLE_STATE: state_name  = "DP_IDLE_STATE";
            DP_READ_STATE: state_name  = "DP_READ_STATE";
            DP_ACCUM_STATE: state_name = "DP_ACCUM_STATE";
            DP_DONE_STATE: state_name  = "DP_DONE_STATE";
            DP_ERROR_STATE: state_name = "DP_ERROR_STATE";
            default: state_name = "UNKNOWN_STATE";

        endcase

    endfunction

    //========================================================
    // FSM Sequential
    //========================================================

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
          current_state <= DP_IDLE_STATE;
        end

        else begin
          if (current_state != next_state)
            $display("[DP][FSM] TIME=%0t %s -> %s", $time, state_name(current_state), state_name(next_state));
          current_state <= next_state;
        end

    end

    //========================================================
    // FSM Next-State Logic
    //========================================================

    always_comb begin

      next_state = current_state;

      case (current_state)

        DP_IDLE_STATE: begin
          if (start) begin
            if ((length == 0) || ((int'(src_addr) + int'(length))  > `SRAM_DEPTH))
              next_state = DP_ERROR_STATE;
            else
              next_state = DP_READ_STATE;
          end
        end

        DP_READ_STATE: next_state = DP_ACCUM_STATE;

        DP_ACCUM_STATE: begin
          if (process_count == (length - 1))
            next_state = DP_DONE_STATE;
          else
            next_state = DP_READ_STATE;
        end

        DP_DONE_STATE: begin
          if (irq_clear)
            next_state = DP_IDLE_STATE;
        end

        DP_ERROR_STATE: begin
          if (irq_clear)
            next_state = DP_IDLE_STATE;
        end

        default: next_state = DP_IDLE_STATE;

      endcase

    end

    //========================================================
    // Processing Logic
    //========================================================

    always_ff @(posedge clk or negedge rst_n) begin

      if (!rst_n) begin

        src_ptr       <= '0;
        process_count <= '0;

        accumulator   <= '0;
        result        <= '0;

        busy          <= 1'b0;
        done          <= 1'b0;
        error         <= 1'b0;
        irq           <= 1'b0;

        sram_raddr    <= '0;

      end

      else begin

        case (current_state)

          DP_IDLE_STATE: begin

            busy  <= 1'b0;
            done  <= 1'b0;
            error <= 1'b0;
            irq   <= 1'b0;

            if (start) begin

              src_ptr       <= src_addr;
              process_count <= 0;

              accumulator   <= 0;
              result        <= 0;

              busy          <= 1'b1;

              $display("");
              $display("[DP] =============================");
              $display("[DP] Starting Data Processing");
              $display("[DP] SRC_ADDR = %0d", src_addr);
              $display("[DP] LENGTH   = %0d", length);
              $display("[DP] =============================");
              $display("");

            end

          end

          DP_READ_STATE: begin
            sram_raddr <= src_ptr;
            $display("[DP][READ] TIME=%0t ADDR=0x%0h DATA=0x%08h", $time, src_ptr, sram_rdata);
          end

          DP_ACCUM_STATE: begin
            accumulator <= accumulator + sram_rdata;
            $display("[DP][ACCUM] TIME=%0t DATA=0x%08h ACCUM=0x%08h", $time, sram_rdata, accumulator + sram_rdata);
            src_ptr       <= src_ptr + 1;
            process_count <= process_count + 1;

            if (process_count == (length - 1))
              result <= accumulator + sram_rdata;

          end

          DP_DONE_STATE: begin

            busy <= 1'b0;
            done <= 1'b1;
            irq  <= 1'b1;

            $display("");
            $display("[DP] =============================");
            $display("[DP] Processing Completed");
            $display("[DP] RESULT = 0x%08h", result);
            $display("[DP] IRQ Asserted");
            $display("[DP] =============================");
            $display("");

            if (irq_clear) begin
              done <= 1'b0;
              irq  <= 1'b0;
            end

          end

          DP_ERROR_STATE: begin

            busy  <= 1'b0;
            error <= 1'b1;
            irq   <= 1'b1;

            $display("");
            $display("[DP][ERROR] Invalid Configuration");
            $display("[DP][ERROR] SRC_ADDR = %0d", src_addr);
            $display("[DP][ERROR] LENGTH   = %0d", length);
            $display("");

            if (irq_clear) begin
              error <= 1'b0;
              irq   <= 1'b0;
            end

          end

          default: ;

        endcase

      end

    end

endmodule
