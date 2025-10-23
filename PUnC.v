//==============================================================================
// Module for PUnC LC3 Processor
//==============================================================================

module PUnC(
	// External Inputs
	input  wire        clk,           
	input  wire        rst,          

	// Debug Signals
	input  wire [15:0] mem_debug_addr,
	input  wire [2:0]  rf_debug_addr,
	output wire [15:0] mem_debug_data,
	output wire [15:0] rf_debug_data,
	output wire [15:0] pc_debug_data
);

	//----------------------------------------------------------------------
	// Interconnect Wires
	//----------------------------------------------------------------------

	// Wires connecting the Control Module and Datapath Module
	wire [1:0]  mem_r_addr_sel;
	wire        mem_w_addr_sel;
	wire        d_wr;
	wire        rf_w_wr;
	wire        rf_p_addr_sel;
	wire        rf_q_addr_sel;
	wire [1:0]  rf_w_data_sel;
	wire        rf_w_addr_sel;
	wire        ir_ld;
	wire        pc_ld;
	wire        pc_clr;
	wire [1:0]  pc_src_sel;
	wire [1:0]  alu_s;
	wire [1:0]      alu_sel_0;
	wire [2:0]      alu_sel_1;
	

	// Outputs from the Datapath to the Control Module
	wire [15:0] ir;
	wire        rf_p_zero;
	wire        BR_branch_conditional;

	//----------------------------------------------------------------------
	// Control Module
	//----------------------------------------------------------------------
	PUnCControl ctrl(
		.clk                 (clk),
		.rst                 (rst),
		
		// Inputs from Datapath
		.ir                  (ir),
		.rf_p_zero           (rf_p_zero),
		.BR_branch_conditional (BR_branch_conditional),
		
		// Outputs to Datapath
		.mem_r_addr_sel      (mem_r_addr_sel),
		.mem_w_addr_sel      (mem_w_addr_sel),
		.d_wr                (d_wr),
		.rf_w_wr             (rf_w_wr),
		.rf_p_addr_sel       (rf_p_addr_sel),
		.rf_q_addr_sel       (rf_q_addr_sel),
		.rf_w_data_sel       (rf_w_data_sel),
		.rf_w_addr_sel       (rf_w_addr_sel),
		.ir_ld               (ir_ld),
		.pc_ld               (pc_ld),
		.pc_clr              (pc_clr),
		.pc_src_sel          (pc_src_sel),
		.alu_s               (alu_s),
		.alu_sel_0           (alu_sel_0),
		.alu_sel_1           (alu_sel_1)
	);

	//----------------------------------------------------------------------
	// Datapath Module
	//----------------------------------------------------------------------
	PUnCDatapath dpath(
		.clk                 (clk),
		.rst                 (rst),

		.mem_debug_addr      (mem_debug_addr),
		.rf_debug_addr       (rf_debug_addr),
		.mem_debug_data      (mem_debug_data),
		.rf_debug_data       (rf_debug_data),
		.pc_debug_data       (pc_debug_data),
		
		// Inputs from Control
		.d_wr                (d_wr),
		.mem_r_addr_sel      (mem_r_addr_sel),
		.mem_w_addr_sel      (mem_w_addr_sel),
		.rf_w_wr             (rf_w_wr),
		.rf_p_addr_sel       (rf_p_addr_sel),
		.rf_q_addr_sel       (rf_q_addr_sel),
		.rf_w_data_sel       (rf_w_data_sel),
		.rf_w_addr_sel       (rf_w_addr_sel),
		.ir_ld               (ir_ld),
		.pc_ld               (pc_ld),
		.pc_clr              (pc_clr),
		.pc_src_sel          (pc_src_sel),
		.alu_s               (alu_s),
		.alu_sel_0           (alu_sel_0),
		.alu_sel_1           (alu_sel_1),

		// Outputs to Control
		.ir                  (ir),
		.rf_p_zero           (rf_p_zero),
		.BR_branch_conditional (BR_branch_conditional)
	);

endmodule
