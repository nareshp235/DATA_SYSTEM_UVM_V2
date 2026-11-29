//=======================================
// File Name   : dut_types.svh
// Description : Common typedefs/enums
//=======================================

`ifndef COMMON_TYPES_SVH
`define COMMON_TYPES_SVH

//========================================
// Data Controller FSM
//========================================

typedef enum logic [2:0] {

    DC_IDLE_STATE,
    DC_READ_STATE,
    DC_WRITE_STATE,
    DC_DONE_STATE,
    DC_ERROR_STATE

} dc_state_t;

//============================================
// Data Processor FSM
//============================================

typedef enum logic [2:0] {

    DP_IDLE_STATE,
    DP_READ_STATE,
    DP_ACCUM_STATE,
    DP_DONE_STATE,
    DP_ERROR_STATE

} dp_state_t;

`endif
