module registro_X(CLOCK, RESET, en_out, in, out, clr);

input logic CLOCK, RESET, in, en_out, clr;
output logic out;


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
	
end

endmodule

