`default_nettype none

// Integrated clock gate: the enable is latched while the root clock is low.
module clock_gate(input wire clk,input wire enable,output wire gated_clk);
`ifdef SYNTHESIS
    gf180mcu_fd_sc_mcu7t5v0__icgtp_1 gate_cell(.CLK(clk),.E(enable),.TE(1'b0),.Q(gated_clk));
`else
    /* verilator lint_off LATCH */
    reg armed;
    always @* if(!clk) armed=enable;
    assign gated_clk=clk && armed;
    /* verilator lint_on LATCH */
`endif
endmodule
