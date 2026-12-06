module multipli(CLOCK, RESET, END_MULT, A, B, S, START);
  parameter tamano=8;

  input CLOCK, RESET;
  input logic START;
  input logic [tamano-1:0] A, B;
  output logic [2*tamano-1:0] S;
  output logic END_MULT;

  logic [$clog2(tamano+1):0] count;

  logic [tamano+1:0] accu;
  logic [tamano-1:0] LO;
  logic [tamano+1:0] M;
  logic X;
  logic qi_sum_one, qi, qi_sub_one;



  assign S = {accu[tamano-1:0], LO};
  assign qi_sum_one = LO[1];
  assign qi = LO[0];
  assign qi_sub_one = X;


  reg [2:0] state;

  localparam init    = 3'b000;
  localparam idle    = 3'b001;
  localparam op      = 3'b010;
  localparam shift_s = 3'b011;
  localparam notify  = 3'b100;

  always_ff @(posedge CLOCK or negedge RESET)
  begin
    if (RESET == 0)
    begin
      state <= idle;
      accu <= '0;
      LO <= '0;
      M <= '0;
      X <= '0;
      count <= '0;
    end
    else
    begin
      case (state)
        idle:
        begin
          if (START == 1)
            state <= init;
          else
            state <= idle;
        end

        init:
        begin
          accu <= '0;
          LO <= A;

          M <= {B[tamano-1],B[tamano-1],B};

          X <= '0;
          count <= '0;
          state <= op;
        end

        op:
        begin
          count <= count + 2;

          if ({qi_sum_one, qi, qi_sub_one} == 3'b000 || {qi_sum_one, qi, qi_sub_one} == 3'b111)
          begin
          end
          else if ((qi ^ qi_sub_one) == 1'b1)
          begin
            if (qi_sum_one == 1'b1)
              accu <= accu - M;
            else
              accu <= accu + M;
          end
          else
          begin
            if (qi_sum_one == 1'b1)
              accu <= accu - 2 * M;
            else
              accu <= accu + 2 * M;
          end

          state <= shift_s;
        end

        shift_s:
        begin
          {accu,LO,X} <= {accu[tamano+1],accu[tamano+1],accu,LO[tamano-1:1]};

          if (count == tamano)
            state <= notify;
          else
            state <= op;
        end

        notify:
        begin
          if (START == 1)
            state <= notify;
          else
            state <= idle;
        end

        default:
          state <= idle;
      endcase
    end
  end

  always_comb
  begin
    if (state == notify)
      END_MULT = 1'b1;
    else
      END_MULT = 1'b0;
  end




endmodule
