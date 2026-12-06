module shifter_LO(CLOCK, RESET, en_out, in_a, in_b, out, shift);
parameter N=8;

input logic CLOCK, RESET, en_out, shift;

input logic [N-1:0] in_a; 		
input logic [1:0] in_b;  		

output logic [N-1:0] out;

always @(posedge CLOCK, negedge RESET)
	
	begin
	
	if (RESET == 0)
		begin
		out <= '0;
		end
	
	else if (en_out == 1)
		begin
		out <= in_a;
		end
		
	else if (shift == 1)
		begin
		out <= {in_b[1:0], out[N-1:2]};
		end
		
	end
	

endmodule


	

