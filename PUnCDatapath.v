//==============================================================================
// Datapath for PUnC LC3 Processor
//==============================================================================

`include "/home/el7043/PUnC/Defines.v"

module PUnCDatapath(
	// External Inputs
	input  wire        clk,           
	input  wire        rst,            

	// DEBUG Signals
	input  wire [15:0] mem_debug_addr,
	input  wire [2:0]  rf_debug_addr,
	output wire [15:0] mem_debug_data,
	output wire [15:0] rf_debug_data,
	output wire [15:0] pc_debug_data,

	
   // Memory Controls
   input  wire        d_wr,
   input  wire [1:0]  mem_r_addr_sel,
   input  wire        mem_w_addr_sel,
  
    // Register File Controls
   input  wire        rf_w_wr,
   input  wire        rf_p_addr_sel,
   input  wire        rf_q_addr_sel,
   input  wire        rf_w_addr_sel,
   input  wire [1:0]  rf_w_data_sel,
   
   // Instruction Register Controls
   input  wire        ir_ld,

   // Program Counter Controls
   input  wire        pc_ld,
   input  wire        pc_clr,
   input  wire [1:0]  pc_src_sel,
   
   // ALU Controls
   input  wire [1:0]  alu_s,
   input wire  [1:0]       alu_sel_0,
   input wire  [2:0]       alu_sel_1,

   // Output Signals to Control
   output reg [15:0]  ir,
   output wire        rf_p_zero,
   output wire BR_branch_conditional
);

	// Local Registers
	reg  [15:0] pc;
	reg  [15:0] ir;
	
    // Condition Flags
   reg N, Z, P; 
   
   //indirect register
   reg[15:0] indirect;
   
   // Extract branch condition bits
   wire branch_n = ir[`BR_N];  
   wire branch_z = ir[`BR_Z];  
   wire branch_p = ir[`BR_P];   
   
   
   // Memory Read/Write Channels
   wire [15:0]  d_w_addr;
   wire [15:0]  d_r_addr;
   wire [15:0] d_w_data;
   wire [15:0] d_r_data;

   // Register File Read/Write Channels
   wire [3:0]  rf_w_addr;
   wire [3:0]  rf_p_addr;
   wire [3:0]  rf_q_addr;
   wire [15:0] rf_w_data;
   wire [15:0] rf_p_data;
   wire [15:0] rf_q_data;
   
   //ALU wires
   wire[15:0] alu_out;
   wire[15:0] alu_first_port;
   wire[15:0] alu_second_port;


	// Assign PC debug net
	assign pc_debug_data = pc;


	//----------------------------------------------------------------------
	// Memory Module
	//----------------------------------------------------------------------

	assign d_r_addr = (mem_r_addr_sel == `MEM_R_ADDR_SEL_ALU) ? alu_out :
                      (mem_r_addr_sel == `MEM_R_ADDR_SEL_PC) ? pc :
                      (mem_r_addr_sel == `MEM_R_ADDR_SEL_IND) ?   indirect  : 16'b0;
    
    assign d_w_addr = (mem_w_addr_sel == `MEM_W_ADDR_SEL_ALU ) ? alu_out :
                      (mem_w_addr_sel == `MEM_W_ADDR_SEL_IND) ? indirect : 16'b0;
                      
   
    assign d_w_data = rf_p_data;
    
	// 1024-entry 16-bit memory (connect other ports)
	Memory mem(
		.clk      (clk),
		.rst      (rst),
		.r_addr_0 (d_r_addr),
		.r_addr_1 (mem_debug_addr),
		.w_addr   (d_w_addr),
		.w_data   (d_w_data),
		.w_en     (d_wr),
		.r_data_0 (d_r_data),
		.r_data_1 (mem_debug_data)
	);

  always @(posedge clk) begin
    if (rst) begin
        ir <= 16'b0; 
    end 
    else if (ir_ld) begin
        ir <= d_r_data; 
    end
    
    indirect <= d_r_data;
   end

	//----------------------------------------------------------------------
	// Register File Module
	//----------------------------------------------------------------------
	
   assign rf_p_addr = (rf_p_addr_sel == `RF_R_ADDR_0_SEL_11_9) ? ir[11:9] :
                      (rf_p_addr_sel == `RF_R_ADDR_0_SEL_8_6) ? ir[8:6] : ir[2:0];

   assign rf_q_addr = (rf_q_addr_sel == `RF_R_ADDR_1_SEL_2_0) ? ir[2:0] :
                      (rf_q_addr_sel == `RF_R_ADDR_1_SEL_8_6) ? ir[8:6] : ir[2:0];


   assign rf_w_data = (rf_w_data_sel == `RF_W_DATA_SEL_ALU) ? alu_out  :
                      (rf_w_data_sel == `RF_W_DATA_SEL_MEM) ? d_r_data :
                      (rf_w_data_sel == `RF_W_DATA_SEL_PC)  ? pc : 16'd0;

   // HINT: {{8{1'b0}}, ir[CONSTANT]} pads the most significant bits with zeros
   // You can use this syntax to sign-extend.

   assign rf_w_addr = (rf_w_addr_sel == `RF_W_ADDR_SEL_11_9) ? ir[11:9] :
                      (rf_w_addr_sel == `RF_W_ADDR_SEL_7_CN) ? 3'b111 : ir[2:0];

	// 8-entry 16-bit register file (connect other ports)
	RegisterFile rfile(
		.clk      (clk),
		.rst      (rst),
		.r_addr_0 (rf_p_addr),
		.r_addr_1 (rf_q_addr),
		.r_addr_2 (rf_debug_addr),
		.w_addr   (rf_w_addr),
		.w_data   (rf_w_data),
		.w_en     (rf_w_wr),
		.r_data_0 (rf_p_data),
		.r_data_1 (rf_q_data),
		.r_data_2 (rf_debug_data)
	);

	
	//----------------------------------------------------------------------
   // Program Counter
   //----------------------------------------------------------------------
   always @(posedge clk) begin
    if (rst) begin
        pc <= 16'd0;
    end else if (pc_clr) begin
        pc <= 16'd0;
    end 
    
    else if (pc_ld) begin
        case (pc_src_sel)
            `PC_SRC_SEL_INC:     pc <= pc + 16'd1;
            `PC_SRC_SEL_REG:     pc <= rf_p_data;          
            `PC_SRC_SEL_ALU:     pc <= alu_out;             
            default:             pc <= pc;
        endcase
    end
end
   
   //----------------------------------------------------------------------
   // Conditions flags
   //----------------------------------------------------------------------
   always @(posedge clk) begin
      if (rst) begin
         N <= 1'b0;
         Z <= 1'b0;
         P <= 1'b0;
      end 
      
      else if (rf_w_wr) begin
         
         if (rf_w_data == 16'd0) begin
            N <= 1'b0;
            Z <= 1'b1;
            P <= 1'b0;
         end 
         
         else if (rf_w_data[15] == 1'b1) begin 
            N <= 1'b1;
            Z <= 1'b0;
            P <= 1'b0;
         end 
         
         else begin 
            N <= 1'b0;
            Z <= 1'b0;
            P <= 1'b1;
         end
      end
   end
   
   //BR BRANCH CONDITIONAL LOGIC
   assign BR_branch_conditional = (branch_n & N) | (branch_z & Z) |  (branch_p & P);
   
   
   
   //----------------------------------------------------------------------
   // ALU
   //----------------------------------------------------------------------

   
   assign alu_first_port = (alu_sel_0 == `ALU_SRC_0_SEL_REG_0) ? rf_p_data :
                           (alu_sel_0 == `ALU_SRC_0_SEL_REG_1) ? rf_q_data:
                           (alu_sel_0 == `ALU_SRC_0_SEL_PC) ? pc : 16'b0;
   
   
   assign alu_second_port = (alu_sel_1 == `ALU_SRC_1_SEL_REG_1) ? rf_q_data :
                            (alu_sel_1 == `ALU_SRC_1_SEL_SXT_5) ? {{11{ir[4]}}, ir[4:0]} : 
                            (alu_sel_1 == `ALU_SRC_1_SEL_SXT_6) ? {{10{ir[5]}}, ir[5:0]} : 
                            (alu_sel_1 == `ALU_SRC_1_SEL_SXT_9) ? {{7{ir[8]}}, ir[8:0]} :  
                            (alu_sel_1 == `ALU_SRC_1_SEL_SXT_11) ? {{5{ir[10]}}, ir[10:0]} : 
                            16'b0;
                            
   
   assign alu_out = (alu_s == `ALU_FN_ADD)     ? (alu_first_port + alu_second_port) :
                    (alu_s == `ALU_FN_AND)   ? (alu_first_port & alu_second_port) : ~ alu_first_port;
                   

endmodule
