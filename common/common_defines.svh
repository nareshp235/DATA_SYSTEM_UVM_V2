//============================================================
// File Name   : dut_defines.svh
// Description : Common project defines
//
// V2 Enhancements:
// - Retains all V1 DPU register definitions
// - Adds Data Processor register definitions
// - Shared SRAM parameters remain common
//============================================================

`ifndef COMMON_DEFINES_SVH
`define COMMON_DEFINES_SVH

//------------------------------------------------------------
// Common Parameters
//------------------------------------------------------------

`define ADDR_WIDTH 8
`define DATA_WIDTH 32
`define SRAM_DEPTH 256

//============================================================
// DC Register Addresses
//============================================================

`define DC_SRC_REG_ADDR              16'h0000
`define DC_DST_REG_ADDR              16'h0004
`define DC_LENGTH_REG_ADDR           16'h0008
`define DC_CTRL_REG_ADDR             16'h000c
`define DC_STATUS_REG_ADDR           16'h0010
`define DC_IRQ_STATUS_REG_ADDR       16'h0014
`define DC_IRQ_CLEAR_REG_ADDR        16'h0018

//============================================================
// DP Register Addresses
//============================================================

`define DP_SRC_REG_ADDR              16'h0020
`define DP_LENGTH_REG_ADDR           16'h0024
`define DP_CTRL_REG_ADDR             16'h0028
`define DP_STATUS_REG_ADDR           16'h002c
`define DP_RESULT_REG_ADDR           16'h0030
`define DP_IRQ_STATUS_REG_ADDR       16'h0034
`define DP_IRQ_CLEAR_REG_ADDR        16'h0038

//============================================================
// Register Bit Definitions
//============================================================

//------------------------------------------------------------
// CTRL BIT
//------------------------------------------------------------
`define DC_CTRL_START_BIT        0
`define DP_CTRL_START_BIT        0

//------------------------------------------------------------
// STATUS BITS
//------------------------------------------------------------
`define DC_STATUS_BUSY_BIT       0
`define DC_STATUS_DONE_BIT       1
`define DC_STATUS_ERROR_BIT      2

`define DP_STATUS_BUSY_BIT       0
`define DP_STATUS_DONE_BIT       1
`define DP_STATUS_ERROR_BIT      2

//------------------------------------------------------------
// IRQ Registers
//------------------------------------------------------------
`define DC_IRQ_STATUS_BIT        0
`define DC_IRQ_CLEAR_BIT         0

`define DP_IRQ_STATUS_BIT        0
`define DP_IRQ_CLEAR_BIT         0

`endif
