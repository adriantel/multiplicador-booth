module multipli(CLOCK, RESET, END_MULT, A, B, S, START);
parameter tamano=8;

input CLOCK, RESET;
input logic START;
input logic [tamano-1:0] A, B;
output logic [2*tamano-1:0] S;
output logic END_MULT;

logic qi_sum_one, qi, qi_sub_one, load_M, load_LO, load_HI, clr_HI, ctrl_sum, m_2m, shift, clr_X, en_X;



controlpath #(.tamano(tamano)) cp (

		.CLOCK(CLOCK), 
		.RESET(RESET), 
		.END_MULT(END_MULT), 
		.START(START), 
		.qi_sum_one(qi_sum_one), 
		.qi(qi), 
		.qi_sub_one(qi_sub_one), 
		.load_M(load_M), 
		.load_LO(load_LO), 
		.load_HI(load_HI), 
		.clr_HI(clr_HI), 
		.ctrl_sum(ctrl_sum), 
		.m_2m(m_2m), 
		.shift(shift), 
		.clr_X(clr_X),
		.en_X(en_X)
		
);


datapath #(.tamano(tamano)) dp (

		.CLOCK(CLOCK), 
		.RESET(RESET), 
		.A(A), 
		.B(B), 
		.S(S), 
		.load_M(load_M), 
		.load_LO(load_LO), 
		.load_HI(load_HI), 
		.clr_HI(clr_HI), 
		.ctrl_sum(ctrl_sum), 
		.m_2m(m_2m), 
		.shift(shift), 
		.clr_X(clr_X), 
		.en_X(en_X), 
		.qi_sum_one(qi_sum_one),
		.qi(qi),
		.qi_sub_one(qi_sub_one)
		
);




endmodule