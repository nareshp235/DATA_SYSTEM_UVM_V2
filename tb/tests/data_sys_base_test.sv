//============================================================
// File Name   : data_sys_base_test.sv
// Description : Base test
//
// Purpose:
// - Creates the environment
// - Gets virtual APB interface
// - Provides common reset synchronization
// - Base class for all derived tests
//============================================================

class data_sys_base_test extends uvm_test;

    `uvm_component_utils(data_sys_base_test)

    data_sys_env env;

    virtual apb_if vif;

    function new(string name = "data_sys_base_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

      super.build_phase(phase);

      env = data_sys_env::type_id::create("env", this);

      if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
        `uvm_fatal("DATA_SYS_BASE_TEST", "Unable to get virtual APB interface")

    endfunction

    task wait_for_reset_release();

      `uvm_info("DATA_SYS_BASE_TEST", "Waiting for reset deassertion...", UVM_LOW)

      wait (vif.preset_n == 1'b1);

      repeat (2)
        @(posedge vif.pclk);
      `uvm_info("DATA_SYS_BASE_TEST", "Reset released - test stimulus can start", UVM_LOW)

    endtask

endclass
