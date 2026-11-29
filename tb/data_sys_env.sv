//============================================================
// File Name   : data_sys_env.sv
// Description : UVM environment
//
// Purpose:
// - Instantiates APB agent
// - Instantiates IRQ monitor
// - Instantiates scoreboard
// - Connects monitor analysis ports to scoreboard
//============================================================

class data_sys_env extends uvm_env;

    `uvm_component_utils(data_sys_env)

    apb_agent    apb_agt;     // Active Agent
    irq_monitor  irq_mon; // PAssive Monitor
    data_sys_scb sys_scb;      // Scoreboard

    function new(string name = "data_sys_env", uvm_component parent = null);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);

      apb_agt  = apb_agent::type_id::create("apb_agt", this);
      irq_mon  = irq_monitor::type_id::create("irq_mon", this);
      sys_scb  = data_sys_scb::type_id::create("sys_scb", this);

    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);

      apb_agt.mon.ap.connect(sys_scb.apb_imp);
      irq_mon.dc_irq_ap.connect(sys_scb.dc_irq_imp);
      irq_mon.dp_irq_ap.connect(sys_scb.dp_irq_imp);

    endfunction

endclass
