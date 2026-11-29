
module data_sys_tb_top;

    import uvm_pkg::*;
    import data_sys_tb_pkg::*;

    //--------------------------------------------------------
    // Clock Generation
    //--------------------------------------------------------
    logic pclk;

    initial begin
      pclk = 1'b0;
      forever #5 pclk = ~pclk;
    end

    //--------------------------------------------------------
    // Physical APB Interface Creation
    //--------------------------------------------------------
    apb_if apb_vif(pclk);

    //--------------------------------------------------------
    // Connects APB interface to DUT
    //--------------------------------------------------------
    data_sys_top dut (

      .pclk      (pclk),
      .preset_n  (apb_vif.preset_n),

      .psel      (apb_vif.psel),
      .penable   (apb_vif.penable),
      .pwrite    (apb_vif.pwrite),
      .paddr     (apb_vif.paddr),
      .pwdata    (apb_vif.pwdata),

      .prdata    (apb_vif.prdata),
      .pready    (apb_vif.pready),
      .pslverr   (apb_vif.pslverr),

      .dc_irq    (apb_vif.dc_irq),
      .dp_irq    (apb_vif.dp_irq)

    );

    //--------------------------------------------------------
    // Reset Logic
    //--------------------------------------------------------
    initial begin
      apb_vif.preset_n = 1'b0;
      `uvm_info("DATA_SYS_TB_TOP", $sformatf("Reset asserted at %0t", $time), UVM_LOW)

      repeat (5)
        @(posedge pclk);
      apb_vif.preset_n = 1'b1;
      `uvm_info("DATA_SYS_TB_TOP", $sformatf("Reset deasserted at %0t", $time), UVM_LOW)
    end

    //--------------------------------------------------------
    // UVM - puts virtual interface into config_db
    //--------------------------------------------------------
    initial begin
      uvm_config_db#(virtual apb_if)::set(null,"*", "vif", apb_vif);
      `uvm_info("DATA_SYS_TB_TOP", "APB virtual interface set into UVM config_db", UVM_LOW)
    end

    //--------------------------------------------------------
    // calls run_test()
    //--------------------------------------------------------
    initial begin
      run_test();    // starts the UVM test selected by +UVM_TESTNAME=<test_name>
    end

    //--------------------------------------------------------
    // FSDB Waveform Dump
    //--------------------------------------------------------
    initial begin

      string fsdb_file;

      // Enable waveform dumping only when +WAVES is provided
      if ($test$plusargs("WAVES")) begin

        if (!$value$plusargs("FSDB_FILE=%s", fsdb_file))
            fsdb_file = "waves/data_system.fsdb";

        `uvm_info("DATA_SYS_TB_TOP", "Wave dumping ENABLED", UVM_LOW)
        `uvm_info("DATA_SYS_TB_TOP", $sformatf("FSDB file = %s", fsdb_file), UVM_LOW)

        $fsdbDumpfile(fsdb_file);
        $fsdbDumpvars(0, data_sys_tb_top);

      end
      else begin
        `uvm_info("DATA_SYS_TB_TOP", "Wave dumping DISABLED", UVM_LOW)
      end

    end

endmodule
