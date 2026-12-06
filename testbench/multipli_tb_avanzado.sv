parameter tamano = 8; 


// Límites derivados de tamano (usados en los bins de cobertura)
localparam logic signed [tamano-1:0]   MINV = {1'b1, {(tamano-1){1'b0}}};  // p.ej. -128 con 8 bits
localparam logic signed [tamano-1:0]   MAXV = {1'b0, {(tamano-1){1'b1}}};  // p.ej.  127 con 8 bits
localparam logic signed [2*tamano-1:0] SMAX = MINV * MINV;                 // (-128)*(-128) =  16384
localparam logic signed [2*tamano-1:0] SMIN = MINV * MAXV;                 // (-128)*( 127) = -16256

//------------------CLASES-----------------------------

class Scoreboard;
        logic [2*tamano-1:0] cola_esperados [$];
        virtual mult_interface.monitor mports;

        function new(virtual mult_interface.monitor mpuertos);
            this.mports = mpuertos;
        endfunction

        task monitor_input();
            logic [2*tamano-1:0] esperado;
            begin
                while (1)
                    begin
                        @(mports.monitor_cb);
                        if (mports.monitor_cb.START == 1'b1)   
                            begin
                                esperado = $signed(mports.monitor_cb.A) * $signed(mports.monitor_cb.B);
                                cola_esperados.push_back(esperado);
                            end
                    end
            end
        endtask

        task monitor_output();
            logic [2*tamano-1:0] esperado;
            begin
                while (1)
                    begin
                        @(mports.monitor_cb);
                        if (mports.monitor_cb.END_MULT == 1'b1)   
                            begin
                                if (cola_esperados.size() > 0) begin
                                    esperado = cola_esperados.pop_front();
                                    assert (mports.monitor_cb.S == esperado) else $fatal("Error: Resultado incorrecto. Esperado: %0d, Obtenido: %0d", esperado, mports.monitor_cb.S);
                                end else begin
                                    $fatal("Error: Se recibió un END_MULT sin un resultado esperado en la cola.");
                                end
                            end
                    end
            end
        endtask
endclass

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

class Medidor_cobertura;
    virtual mult_interface.monitor mon;
    covergroup cg_mult;

        // Valores de A
        cp_A: coverpoint $signed(mon.monitor_cb.A) {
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
        cp_B: coverpoint $signed(mon.monitor_cb.B) {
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
        cp_signo_A: coverpoint mon.monitor_cb.A[tamano-1] { bins pos = {0}; bins neg = {1}; }
        cp_signo_B: coverpoint mon.monitor_cb.B[tamano-1] { bins pos = {0}; bins neg = {1}; }
        cx_signos : cross cp_signo_A, cp_signo_B;

        // Cruce de rangos de A x B
        cx_AxB: cross cp_A, cp_B;

        // Resultado
        cp_S: coverpoint $signed(mon.monitor_cb.S) {
        bins maximo_pos = {SMAX};          // MINV*MINV
        bins maximo_neg = {SMIN};          // MINV*MAXV
        bins cero       = {0};
        bins negativo   = {[SMIN+1:-1]};
        bins positivo   = {[1:SMAX-1]};
        }
    endgroup

    function new(virtual mult_interface.monitor mon_inst);
        this.mon = mon_inst;
        cg_mult = new;
    endfunction

    function void muestrear();
        cg_mult.sample();
    endfunction


endclass


//-------------------INTERFACE-----------------------------

interface mult_interface (input bit clk);
    logic RESET, END_MULT, START;
    logic [tamano-1:0] A, B;
    logic [2*tamano-1:0] S;

    clocking cb @(posedge clk);

        default input #1ns output #1ns;

        output RESET, START, A, B;
        input S, END_MULT;

    endclocking

    clocking monitor_cb @(posedge clk);
        
        default input #1ns output #1ns;

        input RESET, START, A, B, S, END_MULT;

    endclocking

    modport test (clocking cb);
    modport dut (input RESET, START, A, B, output S, END_MULT); 
    modport monitor (clocking monitor_cb);

endinterface

//-------------------------PROGRAM--------------------------------------------

program test_cont (mult_interface.test mif, mult_interface.monitor mon);

    logic [2*tamano-1:0] esperado;
    assign esperado = $signed(mon.monitor_cb.A) * $signed(mon.monitor_cb.B);

    Bus busint;
    Medidor_cobertura cg;
    Scoreboard sb;

    initial begin
        busint = new;
        cg = new(mon);
        sb = new(mon);

        fork
            sb.monitor_input();
            sb.monitor_output();
        join_none 

        // Inicialización
        mif.cb.RESET <= 0;
        mif.cb.START <= 0;
        mif.cb.A <= 0;
        mif.cb.B <= 0;
       
        repeat(5) @(mif.cb); 

        mif.cb.RESET <= 1;

        // --- FASE 1: POSITIVO - POSITIVO ---
        while (cg.cg_mult.get_coverage() < 15) begin
            busint.pos_pos.constraint_mode(1);
            busint.pos_neg.constraint_mode(0);
            busint.neg_pos.constraint_mode(0);
            busint.neg_neg.constraint_mode(0);

            assert (busint.randomize()) else $fatal("randomization failed");

            mif.cb.A <= busint.valor;
            mif.cb.B <= busint.valor2;
            
            lanza_start(); 

            mif.cb.A <= '1;
            mif.cb.B <= '1;
            
            wait (mif.cb.END_MULT == 1'b1);            
            repeat(2) @(mif.cb);

            cg.muestrear();
        end

        // --- FASE 2: POSITIVO - NEGATIVO ---
        while (cg.cg_mult.get_coverage() < 30) begin
            busint.pos_pos.constraint_mode(0);
            busint.pos_neg.constraint_mode(1);
            busint.neg_pos.constraint_mode(0);
            busint.neg_neg.constraint_mode(0);

            assert (busint.randomize()) else $fatal("randomization failed");

            mif.cb.A <= busint.valor;
            mif.cb.B <= busint.valor2;

            lanza_start(); 
            
            wait (mif.cb.END_MULT == 1'b1);            
            repeat(2) @(mif.cb); 


            cg.muestrear();
        end

        // --- FASE 3: NEGATIVO - POSITIVO ---
        while (cg.cg_mult.get_coverage() < 45) begin
            busint.pos_pos.constraint_mode(0);
            busint.pos_neg.constraint_mode(0);
            busint.neg_pos.constraint_mode(1);
            busint.neg_neg.constraint_mode(0);

            assert (busint.randomize()) else $fatal("randomization failed");

            mif.cb.A <= busint.valor;
            mif.cb.B <= busint.valor2;

            lanza_start(); 
            
            wait (mif.cb.END_MULT == 1'b1);            
            repeat(2) @(mif.cb); 

            cg.muestrear();
        end

        // --- FASE 4: NEGATIVO - NEGATIVO ---
        while (cg.cg_mult.get_coverage() < 60) begin
            busint.pos_pos.constraint_mode(0);
            busint.pos_neg.constraint_mode(0);
            busint.neg_pos.constraint_mode(0);
            busint.neg_neg.constraint_mode(1);

            assert (busint.randomize()) else $fatal("randomization failed");

            mif.cb.A <= busint.valor;
            mif.cb.B <= busint.valor2;
            
            lanza_start(); 
            
            wait (mif.cb.END_MULT == 1'b1);            
            repeat(2) @(mif.cb); 

            cg.muestrear();
        end

        // --- FASE 5: ALEATORIO LIBRE ---
        while (cg.cg_mult.get_coverage() < 90) begin
            busint.pos_pos.constraint_mode(0);
            busint.pos_neg.constraint_mode(0);
            busint.neg_pos.constraint_mode(0);
            busint.neg_neg.constraint_mode(0);

            assert (busint.randomize()) else $fatal("randomization failed");

            mif.cb.A <= busint.valor;
            mif.cb.B <= busint.valor2;
            
            lanza_start(); 
            
            wait (mif.cb.END_MULT == 1'b1);            
            repeat(2) @(mif.cb);

            cg.muestrear();
        end

        $display("Iniciando inyección continua para llenar la cola...");

        $display("VERIFICACION COMPLETADA. COBERTURA ALCANZADA: %0.2f%%", cg.cg_mult.get_coverage());
        $stop;
    end

    task automatic lanza_start();
    begin
        if (busint.reset_antes) begin
            @(mif.cb); mif.cb.RESET <= 1'b0;
            @(mif.cb); mif.cb.RESET <= 1'b1;
        end
        
        
        repeat(busint.espera) @(mif.cb);
        
        @(mif.cb); mif.cb.START <= 1'b1;
        @(mif.cb); mif.cb.START <= 1'b0;

        repeat(2) @(mif.cb); 
    
    end
    endtask




endprogram


//-------------------------TOP--------------------------------------------

module top_tb;

    bit clk;
    always #5 clk = ~clk;

    mult_interface cif (.clk(clk));


    multipli #(.tamano(tamano)) dut (
        .CLOCK(clk),
        .RESET(cif.RESET),
        .END_MULT(cif.END_MULT),
        .A(cif.A),
        .B(cif.B),
        .S(cif.S),
        .START(cif.START)
    );


    test_cont tb (.mif(cif.test), .mon(cif.monitor));
endmodule