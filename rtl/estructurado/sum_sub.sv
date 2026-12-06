module sum_sub(in_m, in_h, out, ctrl_sum, m_2m);

parameter N=8;

input logic ctrl_sum, m_2m ;			

input logic [N+1:0] in_m; 		
input logic [N+1:0] in_h;  		

output logic [N+1:0] out;


always_comb begin
    if (ctrl_sum == 1) begin
        if (m_2m == 1)
            out = $signed(in_h) - $signed(in_m); 
        else
            out = $signed(in_h) - ($signed(in_m) <<< 1);
    end else begin
        if (m_2m == 1)
            out = $signed(in_h) + $signed(in_m); 
        else
            out = $signed(in_h) + ($signed(in_m) <<< 1);
    end
end	

	
endmodule 

