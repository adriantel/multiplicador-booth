parameter tamano = 8;   
// Límites derivados de tamano (usados en los bins de cobertura)
localparam logic signed [tamano-1:0]   MINV = {1'b1, {(tamano-1){1'b0}}};  // p.ej. -128 con 8 bits
localparam logic signed [tamano-1:0]   MAXV = {1'b0, {(tamano-1){1'b1}}};  // p.ej.  127 con 8 bits
localparam logic signed [2*tamano-1:0] SMAX = MINV * MINV;                 // (-128)*(-128) =  16384
localparam logic signed [2*tamano-1:0] SMIN = MINV * MAXV;                 // (-128)*( 127) = -16256

class Bus;
  randc logic [tamano-1:0] valor,valor2;
  constraint pos_pos {{valor[tamano-1],valor2[tamano-1]} == 2'b00;};
  constraint neg_pos {{valor[tamano-1],valor2[tamano-1]} == 2'b10;};
  constraint pos_neg {{valor[tamano-1],valor2[tamano-1]} == 2'b01;};
  constraint neg_neg {{valor[tamano-1],valor2[tamano-1]} == 2'b11;};

  // Control con pesos
  rand int unsigned espera;   
  rand bit reset_antes;       
  constraint c_start { espera dist {0 := 55, 1 := 20, 2 := 15, 3 := 10}; }
  constraint c_reset { reset_antes dist {0 := 98, 1 := 2}; }


endclass

 
`timescale 1ns/100ps
module multipli_tb ();
  localparam T = 20;

  // DUV instanc

  logic CLOCK, RESET, END_MULT, START;
  logic signed [tamano-1:0] A, B;
  logic signed [2*tamano-1:0] S;
  logic signed [2*tamano-1:0] esperado;

  assign esperado = A*B;

    // ---------------- COBERTURA FUNCIONAL ----------------
  covergroup cg_mult;

    // Valores de A: extremos, cero y rangos
    cp_A: coverpoint A {
      bins min_val   = {MINV};
      bins neg_alto  = {[MINV+1:MINV/2]};
      bins neg_bajo  = {[MINV/2+1:-2]};
      bins menos_uno = {-1};
      bins cero      = {0};
      bins uno       = {1};
      bins pos_bajo  = {[2:MAXV/2]};
      bins pos_alto  = {[MAXV/2+1:MAXV-1]};
      bins max_val   = {MAXV};
    }

    // Mismos bins para B
    cp_B: coverpoint B {
      bins min_val   = {MINV};
      bins neg_alto  = {[MINV+1:MINV/2]};
      bins neg_bajo  = {[MINV/2+1:-2]};
      bins menos_uno = {-1};
      bins cero      = {0};
      bins uno       = {1};
      bins pos_bajo  = {[2:MAXV/2]};
      bins pos_alto  = {[MAXV/2+1:MAXV-1]};
      bins max_val   = {MAXV};
    }

    // Combinaciones de signo 
    cp_signo_A: coverpoint A[tamano-1] { bins pos = {0}; bins neg = {1}; }
    cp_signo_B: coverpoint B[tamano-1] { bins pos = {0}; bins neg = {1}; }
    cx_signos : cross cp_signo_A, cp_signo_B;

    // Cruce de rangos de A x B
    cx_AxB: cross cp_A, cp_B;

    // Resultado
    cp_S: coverpoint S {
      bins maximo_pos = {SMAX};          // MINV*MINV
      bins maximo_neg = {SMIN};          // MINV*MAXV
      bins cero       = {0};
      bins negativo   = {[SMIN+1:-1]};
      bins positivo   = {[1:SMAX-1]};
    }
  endgroup
  cg_mult cg;


  multipli #(.tamano(tamano)) mul (
             .CLOCK(CLOCK),
             .RESET(RESET),
             .START(START),
             .END_MULT(END_MULT),
             .A(A),
             .B(B),
             .S(S)
           );
  Bus busint;

  always
  begin
    #(T/2) CLOCK = ~CLOCK;
  end


  initial


  begin


    busint = new;
    cg = new();  


//------------- TB BASICO ---------------------
    CLOCK = 0;
    START = 1'b0;
    RESET = 0;
    A = 0;
    B = 0;
    repeat(5) @(negedge CLOCK);
    RESET = 1;

    multi(35,-128,1);
    multi(-4,-128,2);
    multi(4,-128,3);

    repeat(10) multi($random,$random,4);

//------------- TB INTERMEDIO ---------------------
    
    // --- FASE 1: NEGATIVO - NEGATIVO (hasta 15%) ---
    while (cg.get_coverage() < 15)
    begin
      begin
        busint.pos_pos.constraint_mode(0);
        busint.pos_neg.constraint_mode(0);
        busint.neg_pos.constraint_mode(0);
        busint.neg_neg.constraint_mode(1);


        assert (busint.randomize()) else
                 $fatal("randomization failed");

        A = busint.valor;
        B = busint.valor2;
        lanza_start();
        @(negedge END_MULT);
        repeat(2) @(negedge CLOCK);

        assert (S == esperado) else
                $error("Test NEG NEG ERROR -> A: %0d, B: %0d | Obtenido S: %0d | Esperado: %0d", A, B, S, esperado);
        cg.sample();

				



      end

    end

    // --- FASE 2: POSITIVO - NEGATIVO (hasta 30%) ---
    while (cg.get_coverage() < 30)
    begin
      begin
        busint.pos_pos.constraint_mode(0);
        busint.pos_neg.constraint_mode(0);
        busint.neg_pos.constraint_mode(1);
        busint.neg_neg.constraint_mode(0);



        assert (busint.randomize()) else
                 $fatal("randomization failed");
        A = busint.valor;
        B = busint.valor2;

        lanza_start();
        @(negedge END_MULT);
        repeat(2) @(negedge CLOCK);
        ;

        assert (S == esperado) else
                 $error("Test NEG POS ERROR -> A: %0d, B: %0d | Obtenido S: %0d | Esperado: %0d", A, B, S, esperado);
        cg.sample();
      end

    end

    // --- FASE 3: NEGATIVO - POSITIVO (hasta 45%) ---
    while (cg.get_coverage() < 45)
    begin
      begin
        busint.pos_pos.constraint_mode(0);
        busint.pos_neg.constraint_mode(1);
        busint.neg_pos.constraint_mode(0);
        busint.neg_neg.constraint_mode(0);



        assert (busint.randomize()) else
                 $fatal("randomization failed");

        A = busint.valor;
        B = busint.valor2;
        lanza_start();
        @(negedge END_MULT);
        repeat(2) @(negedge CLOCK);

        assert (S == esperado) else
                 $error("Test POS NEG ERROR -> A: %0d, B: %0d | Obtenido S: %0d | Esperado: %0d", A, B, S, esperado);
        cg.sample();
      end

    end


    // --- FASE 4: POSITIVO - POSITIVO (hasta 60%) ---
    while (cg.get_coverage() < 60)
    begin
      begin
        busint.pos_pos.constraint_mode(1);
        busint.pos_neg.constraint_mode(0);
        busint.neg_pos.constraint_mode(0);
        busint.neg_neg.constraint_mode(0);



        assert (busint.randomize()) else
                 $fatal("randomization failed");
        A = busint.valor;
        B = busint.valor2;
        lanza_start();
        @(negedge END_MULT);
        repeat(2) @(negedge CLOCK);

        assert (S == esperado) else
                 $error("Test POS POS ERROR -> A: %0d, B: %0d | Obtenido S: %0d | Esperado: %0d", A, B, S, esperado);
        cg.sample();
      end

    end

//------------- FASE 5: ALEATORIO LIBRE (hasta 90%) ---------------------
    multi(MINV, MINV, 5);   // cubre maximo_pos
    multi(MINV, MAXV, 6);   // cubre maximo_neg

    while (cg.get_coverage() < 90)
    begin
      begin
        busint.pos_pos.constraint_mode(0);
        busint.pos_neg.constraint_mode(0);
        busint.neg_pos.constraint_mode(0);
        busint.neg_neg.constraint_mode(0);

        assert (busint.randomize()) else
                 $fatal("randomization failed");

        A = busint.valor;
        B = busint.valor2;
        lanza_start();
        @(negedge END_MULT);
        repeat(2) @(negedge CLOCK);

        assert (S == esperado) else
                 $error("Test LIBRE ERROR -> A: %0d, B: %0d | Obtenido S: %0d | Esperado: %0d", A, B, S, esperado);
        cg.sample();
      end

    end

    $stop;


  end

  // Lanza una operacion usando los pesos de busint
  task automatic lanza_start();
    begin
      if (busint.reset_antes) begin
        @(negedge CLOCK) RESET <= 1'b0;
        @(negedge CLOCK) RESET <= 1'b1;
      end
      repeat(busint.espera) @(negedge CLOCK);
      @(negedge CLOCK) START <= 1'b1;
      @(negedge CLOCK) START <= 1'b0;
    end
  endtask

  task multi(
      input [tamano-1:0] A_in, B_in, N_test
    );
    begin
      busint.pos_pos.constraint_mode(0);
      busint.pos_neg.constraint_mode(0);
      busint.neg_pos.constraint_mode(0);
      busint.neg_neg.constraint_mode(0);


      @(negedge CLOCK);
      A = A_in;
      B = B_in;
      lanza_start();
      @(posedge END_MULT);
      @(negedge CLOCK);
      if (S != esperado) $error("task",N_test,"ERROR");
      cg.sample();

    end
  endtask


endmodule
