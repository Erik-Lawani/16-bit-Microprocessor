//==============================================================================
// Control Unit for PUnC LC3 Processor
//==============================================================================

`include "Defines.v"

module PUnCControl(
	// External Inputs
	input  wire        clk,            // Clock
	input  wire        rst,            // Reset
	
	// Input Signals from Datapath
   input [15:0]           ir,
   input                  rf_p_zero,
   input wire             BR_branch_conditional,
   
	// Memory Controls 
	output reg  [1:0]      mem_r_addr_sel,
	output reg             mem_w_addr_sel,
    output reg             d_wr,


	// Register File Controls
	output reg             rf_w_wr,
    output reg             rf_p_addr_sel,
    output reg             rf_q_addr_sel,
    output reg      [1:0]  rf_w_data_sel,
    output reg [1:0]       pc_src_sel,
    output reg             rf_w_addr_sel,


	// Instruction Register Controls
	output reg             ir_ld,

	// Program Counter Controls
	 output reg             pc_ld,
     output reg             pc_clr,


	 // ALU Controls
   output reg      [1:0] alu_s,
   output reg [1:0]           alu_sel_0,
   output reg [2:0]           alu_sel_1

);

	
	
	// FSM States
	localparam STATE_INIT      = 3'b000;
    localparam STATE_FETCH     = 3'b001;
    localparam STATE_DECODE    = 3'b010;
    localparam STATE_EXECUTE   = 3'b011;
    localparam STATE_EXECUTE_I = 3'b100;
    localparam STATE_HALT      = 3'b101;

	// State, Next State
	reg [2:0] state, next_state;

	
	// Output Combinational Logic
	always @( * ) begin
		
	  // Set default values for outputs here (prevents implicit latching)
      d_wr           = 1'd0;
      rf_w_wr        = 1'd0;
      rf_p_addr_sel  = 1'd0;
      rf_w_data_sel  = 2'd0;
      ir_ld          = 1'd0;
      pc_ld          = 1'd0;
      pc_clr         = 1'd0;
      alu_s          = 2'd0;

		
		
		//case (state)
	   
		case (state)
         STATE_INIT: begin
//            pc_clr     = 1'd1;
         end
         STATE_FETCH: begin
            mem_r_addr_sel = `MEM_R_ADDR_SEL_PC;               
            ir_ld          = 1'd1;          
              
        end
        
         STATE_DECODE: begin
         pc_ld          = 1'd1;
         pc_src_sel     = `PC_SRC_SEL_INC;
         
         end
         
         STATE_EXECUTE: begin
         
            
            
            case (ir[`OC])
               `OC_ADD: begin
                 
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_8_6;
                  rf_q_addr_sel  = `RF_R_ADDR_1_SEL_2_0;
                  rf_w_data_sel  = `RF_W_DATA_SEL_ALU;
                 
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_REG_0;
                  alu_sel_1      = (ir[5] == 0) ? `ALU_SRC_1_SEL_REG_1 : `ALU_SRC_1_SEL_SXT_5;
                   rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                   rf_w_wr        = 1'd1;
               end
               
               `OC_AND: begin
                  rf_w_wr        =  1'd1;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_8_6;
                  rf_q_addr_sel  = `RF_R_ADDR_1_SEL_2_0;
                  rf_w_data_sel  = `RF_W_DATA_SEL_ALU;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  alu_s          = `ALU_FN_AND;
                  alu_sel_0      = `ALU_SRC_0_SEL_REG_0;
                  alu_sel_1      = (ir[5] == 0) ? `ALU_SRC_1_SEL_REG_1 : `ALU_SRC_1_SEL_SXT_5;
               end
               
              `OC_BR: begin
                     alu_s       = `ALU_FN_ADD;
                     alu_sel_0   = `ALU_SRC_0_SEL_PC;
                     alu_sel_1   = `ALU_SRC_1_SEL_SXT_9;
                     pc_ld       = BR_branch_conditional;
                     pc_src_sel  = `PC_SRC_SEL_ALU; 
               end
               
              `OC_JMP: begin
                  pc_ld         = 1'd1;
                  pc_src_sel    = `PC_SRC_SEL_REG;
                  rf_p_addr_sel = `RF_R_ADDR_0_SEL_8_6;
               end
               
               `OC_JSR: begin
               
                  rf_w_wr       = 1'b1;
                  rf_w_data_sel = `RF_W_DATA_SEL_PC;
                  rf_w_addr_sel = `RF_W_ADDR_SEL_7_CN;
                  pc_ld         =  1'b1;
                  alu_s         = `ALU_FN_ADD;
                  alu_sel_0     = `ALU_SRC_0_SEL_PC;
                  alu_sel_1     = `ALU_SRC_1_SEL_SXT_11;
                     
                  rf_p_addr_sel = `RF_R_ADDR_0_SEL_8_6;
                  pc_src_sel  = ir[`JSR_BIT_NUM] ? `PC_SRC_SEL_ALU : `PC_SRC_SEL_REG;
                  
               end
               
               `OC_LD: begin
                  rf_w_wr        = 1'd1;
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_PC;
                  rf_w_data_sel  = `RF_W_DATA_SEL_MEM;
                  alu_sel_1      = `ALU_SRC_1_SEL_SXT_9;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  mem_r_addr_sel = `MEM_R_ADDR_SEL_ALU;
                end
                  
               
               `OC_LDR: begin
                  rf_w_wr        = 1'd1;
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_REG_0;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_8_6;
                  rf_w_data_sel  = `RF_W_DATA_SEL_MEM;
                  alu_sel_1      = `ALU_SRC_1_SEL_SXT_6;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  mem_r_addr_sel = `MEM_R_ADDR_SEL_ALU;
                end      
                
                `OC_NOT: begin
                  rf_w_wr        = 1'd1;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_8_6;
    
                  rf_w_data_sel  = `RF_W_DATA_SEL_ALU;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  alu_s          = `ALU_FN_NOT;
                  alu_sel_0      = `ALU_SRC_0_SEL_REG_0;
                 end    
                 
                 `OC_ST: begin
                 
                  d_wr           = 1'd1;
                  mem_w_addr_sel = `MEM_W_ADDR_SEL_ALU;
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_PC;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_11_9;
                  alu_sel_1      = `ALU_SRC_1_SEL_SXT_9;

                  
                 end   
                 
                 `OC_LEA: begin
                  rf_w_wr        = 1'd1;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_8_6;
                  rf_q_addr_sel  = `RF_R_ADDR_1_SEL_2_0;
                  rf_w_data_sel  = `RF_W_DATA_SEL_ALU;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_PC;
                  alu_sel_1      = `ALU_SRC_1_SEL_SXT_9;
                 end
                 
                 `OC_STR: begin
                  d_wr           = 1'd1;
                  mem_w_addr_sel = `MEM_W_ADDR_SEL_ALU;
                  alu_s          = `ALU_FN_ADD;
                  alu_sel_0      = `ALU_SRC_0_SEL_REG_1;
                  
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_11_9;
                  rf_q_addr_sel  = `RF_R_ADDR_1_SEL_8_6;
                  alu_sel_1      = `ALU_SRC_1_SEL_SXT_6;
                  
                 end
                 
                 `OC_LDI: begin
                    alu_s          = `ALU_FN_ADD;
                    alu_sel_0      = `ALU_SRC_0_SEL_PC;
                    alu_sel_1      = `ALU_SRC_1_SEL_SXT_9;
                    mem_r_addr_sel = `MEM_R_ADDR_SEL_ALU;

                  end
                  
                  `OC_STI: begin
                    alu_s          = `ALU_FN_ADD;
                    alu_sel_0      = `ALU_SRC_0_SEL_PC;
                    alu_sel_1      = `ALU_SRC_1_SEL_SXT_9;
                    mem_r_addr_sel = `MEM_R_ADDR_SEL_ALU;
                  end
                 
                `OC_HLT: begin
                 state = STATE_HALT;
                 end
              
               default: begin

               end
            endcase
         end
         
         STATE_EXECUTE_I: begin
            case (ir[`OC])
               
                
               `OC_LDI: begin
                  rf_w_wr        = 1'd1;
                  
                  rf_w_data_sel  = `RF_W_DATA_SEL_MEM;
                  rf_w_addr_sel  = `RF_W_ADDR_SEL_11_9;
                  mem_r_addr_sel = `MEM_R_ADDR_SEL_IND;
               end
               
               `OC_STI: begin
                  d_wr           = 1'd1;
                  mem_w_addr_sel = `MEM_W_ADDR_SEL_IND;
                  rf_p_addr_sel  = `RF_R_ADDR_0_SEL_11_9;
                  

               end
               
               default: begin
                 pc_ld       = 1'b0;
               end
            endcase
         end
        
         default: begin

         end
      endcase
	end

	// Next State Combinational Logic
	always @( * ) begin
		next_state = state;

      
      case (state)
      
     
         STATE_INIT: begin
         next_state = STATE_FETCH;
         end
         STATE_FETCH: begin
           
             next_state = STATE_DECODE;
             
         end
         
         STATE_DECODE: begin
              next_state = STATE_EXECUTE;
         end
         
         STATE_EXECUTE: begin
         
           
            if (ir[`OC] == `OC_BR) begin
               if (BR_branch_conditional) begin
                  next_state = STATE_EXECUTE_I;
               end
               
               
               
               else begin
                  next_state = STATE_FETCH;
               end
            end
            
            else if (ir[`OC] == `OC_LDI) begin
               next_state = STATE_EXECUTE_I;
            end
               
             else if (ir[`OC] == `OC_STI) begin
               next_state = STATE_EXECUTE_I;
            end
            
            else begin
               next_state = STATE_FETCH;
            end
         end
         STATE_EXECUTE_I: begin
            next_state = STATE_FETCH;
         end
         
         STATE_HALT: begin
            next_state = STATE_HALT;
         end
      endcase
	end

	// State Update Sequential Logic
	always @(posedge clk) begin
		if (rst) begin
			// Add your initial state here
			state <= STATE_INIT;
		end
		else begin
			// Add your next state here
			state <= next_state;
		end
	end

endmodule
