module registro_M(CLOCK, RESET, en_out, in, out);
parameter N=8;

input logic CLOCK, RESET, en_out;
input logic [N-1:0] in;
output logic [N+1:0] out;


always @(posedge CLOCK, negedge RESET)

if (RESET == 0)
	begin
	out <= '0;
	end
	
else if (en_out == 1)
	begin
	out <= {in[N-1],in[N-1],in};
	end
 	
				
		
endmodule 
		
		