

module controlpath (CLOCK, RESET, END_MULT, START, qi_sum_one, qi, qi_sub_one, load_M, load_LO, load_HI, clr_HI, ctrl_sum, m_2m, shift, clr_X, en_X); 


parameter tamano = 8;

logic [(tamano/2)-1:0] count;
input logic CLOCK,RESET,START, qi_sum_one, qi, qi_sub_one; 
output logic load_M, load_LO, load_HI, clr_HI, ctrl_sum, m_2m, shift, clr_X, en_X;
output logic END_MULT;

reg [2:0] state, next_state;

localparam init = 3'b000;
localparam idle = 3'b001;
localparam op = 3'b010;
localparam shift_s = 3'b011;
localparam notify = 3'b100;

always @(posedge CLOCK or negedge RESET) begin
    if (RESET == 0)
        state <= idle;
    else
        state <= next_state;
end
		
		

always @(posedge CLOCK or negedge RESET) begin
    if (RESET == 0)
        count <= 0;
    else if (state == init)
        count <= 0;
    else if (state == op)
        count <= count + 2;
end

		
always @(state or count or START)

case(state)
	init: next_state = op ;
	op: next_state = shift_s;
	shift_s: if(count == tamano) next_state = notify; else next_state = op;
	notify: if(START == 1) next_state = notify; else next_state = idle;
	idle: if(START == 1) next_state = init; else next_state = idle;
	
	default: next_state =idle;
	
endcase 

always @(state, qi_sum_one, qi, qi_sub_one)
case (state)
	idle: begin
			END_MULT = 0;
			load_M = 0;
			load_LO = 0;
			load_HI = 0;
			clr_HI = 0;
			ctrl_sum = 0;
			m_2m = 0;
			shift = 0;
			clr_X = 0;
			en_X = 0;
			end
	
	notify: begin
           END_MULT = 1;
			  load_M = 0;
			  load_LO = 0;
			  load_HI = 0;
			  clr_HI = 0;
			  ctrl_sum = 0;
			  m_2m = 0;
			  shift = 0;
			  clr_X = 0;
			  en_X = 0;
	        end
	
	init: begin
			 END_MULT = 0;
			  load_M = 1;
			  load_LO = 1;
			  load_HI = 0;
			  clr_HI = 1;
			  ctrl_sum = 0;
			  m_2m = 0;
			  shift = 0;
			  clr_X = 1;
			  en_X = 0;
			end
	
	op: begin
    END_MULT = 1'b0;
    load_M   = 1'b0;
    load_LO  = 1'b0;
    load_HI  = 1'b0;
    clr_HI   = 1'b0;
    shift    = 1'b0;
    clr_X    = 1'b0;
    en_X     = 1'b0;

    if ({qi_sum_one, qi, qi_sub_one} == 3'b000 || {qi_sum_one, qi, qi_sub_one} == 3'b111) begin
        load_HI  = 1'b0;
        ctrl_sum = 1'b0;
        m_2m     = 1'b0;
    end 
    else if ((qi ^ qi_sub_one) == 1'b1) begin
        load_HI = 1'b1;
        if (qi_sum_one == 1'b1) begin
            ctrl_sum = 1'b1;
            m_2m     = 1'b1;
        end else begin
            ctrl_sum = 1'b0;
            m_2m     = 1'b1;
        end
    end 
    else if (qi_sum_one == 1'b1) begin
        load_HI  = 1'b1;
        ctrl_sum = 1'b1;
        m_2m     = 1'b0;
    end 
    else begin
        load_HI  = 1'b1;
        ctrl_sum = 1'b0;
        m_2m     = 1'b0;
    end
end
		 
	shift_s: begin
			 END_MULT = 0;
			 load_M = 0;
			 load_LO = 0;
			 load_HI = 0;
			 clr_HI = 0;
			 shift = 1;
			 clr_X = 0;
			 en_X = 1;
			 ctrl_sum = 0;
	       m_2m = 0;
			  
			 end
	

	default: begin
			
		 end
endcase




endmodule


