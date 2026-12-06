module shifter_HI(CLOCK, RESET, en_out, in, out, shift, clr);
parameter N=8;


input logic CLOCK, RESET, en_out, shift, clr;
input logic [N+1:0] in;
output logic [N+1:0] out;


always @(posedge CLOCK, negedge RESET)
	
	begin
	
	if (RESET == 0)
		begin
		out <= '0;
		end
	
	else if (clr == 1)
		begin
		out <= '0;
		end
	
	else if (en_out == 1)
		begin
		out <= in;
		end
		
	else if (shift == 1)
		begin
		out <= {out[N+1], out[N+1], out[N+1:2]};
		end
		
	end
	

endmodule

