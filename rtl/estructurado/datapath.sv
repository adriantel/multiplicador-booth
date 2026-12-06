module datapath(CLOCK, RESET, A, B, S, load_M, load_LO, load_HI, clr_HI, ctrl_sum, m_2m, shift, clr_X, en_X, qi_sum_one, qi, qi_sub_one);
parameter tamano=8;


input CLOCK, RESET;

input logic [tamano-1:0] A, B;

output logic [2*tamano-1:0] S; 

input logic load_M, load_LO, load_HI, clr_HI, ctrl_sum, m_2m, shift, clr_X, en_X;	

output logic  qi_sum_one, qi, qi_sub_one; 


logic [tamano+1:0] M_out;		
logic [tamano+1:0] HI_out;
logic [tamano-1:0] LO_out;
logic X_out;

logic [tamano+1:0] HI_in;	





registro_M #(.N(tamano)) rM (

    .CLOCK(CLOCK),
    .RESET(RESET),
    .en_out(load_M),
    .in(B),
    .out(M_out)

    );


sum_sub #(.N(tamano)) ss (
    
    .in_m(M_out), 
    .in_h(HI_out), 
    .out(HI_in), 
    .ctrl_sum(ctrl_sum),
    .m_2m(m_2m) 

    );


shifter_HI #(.N(tamano)) sHI (

    .CLOCK(CLOCK),
    .RESET(RESET),
    .en_out(load_HI),
    .in(HI_in), 
    .out(HI_out),
    .shift(shift), 
    .clr(clr_HI) 
    
    );
    

shifter_LO #(.N(tamano)) sLO (

    .CLOCK(CLOCK),
    .RESET(RESET),
    .en_out(load_LO),
    .in_a(A), 
    .out(LO_out), 
    .in_b(HI_out[1:0]),
    .shift(shift) 
    
    );
    

registro_X rx (

    .CLOCK(CLOCK),
    .RESET(RESET),
    .in(LO_out[1]), 
    .en_out(en_X),
    .out(X_out), 
    .clr(clr_X) 
    
    );

      
assign S = {HI_out[tamano-1:0],LO_out};

assign qi_sum_one = LO_out[1];
assign qi = LO_out[0];
assign qi_sub_one = X_out;

endmodule 