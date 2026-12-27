----------------------------------------------------------------------------------
-- Testbench autoverificable de fsm_cabina (FSM de Moore de la puerta)
--
-- El contador de puerta NO se instancia: POS_MIN y POS_MAX se manejan a mano para
-- probar cada transición por separado. Convención de tiempos:
--   las entradas cambian en el flanco de BAJADA y las salidas se comprueban en el
--   siguiente flanco de bajada, es decir, tras un flanco de subida (1 ciclo de reloj).
--
-- Escenarios:
--   1. Reset y reposo en CERRADA
--   2. Abrir hasta ABIERTA, manteniendo el estado sin órdenes
--   3. Cerrar hasta CERRADA
--   4. Marcha atrás a mitad de apertura y a mitad de cierre
--   5. Prioridad de la orden sobre el fin de recorrido
--   6. Reset desde un estado intermedio
-- Más una comprobación continua de coherencia de las salidas.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_cabina_tb is
end fsm_cabina_tb;

architecture Behavioral of fsm_cabina_tb is

    signal CLK, RESET                   : std_logic := '0';
    signal ORDEN_ABRIR, ORDEN_CERRAR    : std_logic := '0';
    signal POS_MIN, POS_MAX             : std_logic := '1';  -- arranca cerrada: pos = 0
    signal PUERTA_CERRADA, PUERTA_ABIERTA, MOVIMIENTO, SENTIDO_ABRIR : std_logic;

    constant T_CLK : time := 10 ns;
    signal fin : boolean := false;

begin

    uut : entity work.fsm_cabina
        port map (
            CLK => CLK, RESET => RESET,
            ORDEN_ABRIR => ORDEN_ABRIR, ORDEN_CERRAR => ORDEN_CERRAR,
            POS_MIN => POS_MIN, POS_MAX => POS_MAX,
            PUERTA_CERRADA => PUERTA_CERRADA, PUERTA_ABIERTA => PUERTA_ABIERTA,
            MOVIMIENTO => MOVIMIENTO, SENTIDO_ABRIR => SENTIDO_ABRIR
        );

    -- Reloj (se detiene al terminar el test)
    clk_gen : process
    begin
        while not fin loop
            CLK <= '0'; wait for T_CLK/2;
            CLK <= '1'; wait for T_CLK/2;
        end loop;
        wait;
    end process;

    -- Coherencia de salidas en todo momento
    monitor : process (PUERTA_CERRADA, PUERTA_ABIERTA, MOVIMIENTO, SENTIDO_ABRIR)
    begin
        assert not (PUERTA_CERRADA = '1' and PUERTA_ABIERTA = '1')
            report "ERROR: puerta cerrada y abierta a la vez" severity error;
        assert not ((PUERTA_CERRADA = '1' or PUERTA_ABIERTA = '1') and MOVIMIENTO = '1')
            report "ERROR: MOVIMIENTO activo con la puerta parada" severity error;
        assert not (SENTIDO_ABRIR = '1' and MOVIMIENTO = '0')
            report "ERROR: SENTIDO_ABRIR activo sin movimiento" severity error;
    end process;

    -- Estímulos y comprobaciones
    stim : process
        variable n_err : integer := 0;

        -- avanza n ciclos de reloj (de flanco de bajada a flanco de bajada)
        procedure ciclo(n : integer := 1) is
        begin
            for i in 1 to n loop
                wait until falling_edge(CLK);
            end loop;
        end procedure;

        -- comprueba las 4 salidas: cerrada, abierta, movimiento, sentido_abrir
        procedure espera(c, a, m, s : std_logic; nombre : string) is
        begin
            if PUERTA_CERRADA /= c or PUERTA_ABIERTA /= a or
               MOVIMIENTO /= m or SENTIDO_ABRIR /= s then
                report "FALLO en [" & nombre & "]: salidas (cerr,abier,mov,sent) = " &
                       std_logic'image(PUERTA_CERRADA) & std_logic'image(PUERTA_ABIERTA) &
                       std_logic'image(MOVIMIENTO) & std_logic'image(SENTIDO_ABRIR) &
                       ", esperadas " &
                       std_logic'image(c) & std_logic'image(a) &
                       std_logic'image(m) & std_logic'image(s)
                    severity error;
                n_err := n_err + 1;
            end if;
        end procedure;

        -- fija las 4 entradas: abrir, cerrar, pos_min, pos_max
        procedure entradas(ab, ce, pmin, pmax : std_logic) is
        begin
            ORDEN_ABRIR <= ab; ORDEN_CERRAR <= ce;
            POS_MIN <= pmin;   POS_MAX <= pmax;
        end procedure;

    begin
        ---------------------------------------------------------------- 1. Reset y reposo
        wait until falling_edge(CLK);
        RESET <= '1';
        ciclo(2);
        espera('1','0','0','0', "1.1 reset -> CERRADA");
        RESET <= '0';
        ciclo(3);
        espera('1','0','0','0', "1.2 reposo sin ordenes sigue CERRADA");

        ---------------------------------------------------------------- 2. Abrir
        entradas('1','0','1','0');                  -- orden de abrir
        ciclo;
        espera('0','0','1','1', "2.1 CERRADA -> ABRIENDO");
        entradas('1','0','0','0');                  -- la puerta ya se ha despegado de pos 0
        ciclo(3);
        espera('0','0','1','1', "2.2 sigue ABRIENDO mientras no llegue a POS_MAX");
        entradas('0','0','0','0');                  -- el ascensor retira la orden
        ciclo(2);
        espera('0','0','1','1', "2.3 sin orden, ABRIENDO termina el recorrido");
        entradas('0','0','0','1');                  -- llega al tope
        ciclo;
        espera('0','1','0','0', "2.4 ABRIENDO -> ABIERTA con POS_MAX");
        ciclo(3);
        espera('0','1','0','0', "2.5 ABIERTA se mantiene sin ordenes");
        entradas('1','0','0','1');                  -- abrir estando abierta: nada
        ciclo(2);
        espera('0','1','0','0', "2.6 ABIERTA ignora ORDEN_ABRIR");

        ---------------------------------------------------------------- 3. Cerrar
        entradas('0','1','0','0');                  -- orden de cerrar (POS_MAX ya cae)
        ciclo;
        espera('0','0','1','0', "3.1 ABIERTA -> CERRANDO");
        entradas('0','0','0','0');                  -- orden retirada: sigue cerrando
        ciclo(3);
        espera('0','0','1','0', "3.2 sin orden, CERRANDO continua");
        entradas('0','0','1','0');                  -- llega a pos 0
        ciclo;
        espera('1','0','0','0', "3.3 CERRANDO -> CERRADA con POS_MIN");
        entradas('0','1','1','0');                  -- cerrar estando cerrada: nada
        ciclo(2);
        espera('1','0','0','0', "3.4 CERRADA ignora ORDEN_CERRAR");

        ---------------------------------------------------------------- 4. Marcha atrás
        entradas('1','0','1','0');
        ciclo;
        espera('0','0','1','1', "4.1 CERRADA -> ABRIENDO");
        entradas('0','1','0','0');                  -- cambia de idea a mitad de apertura
        ciclo;
        espera('0','0','1','0', "4.2 ABRIENDO + ORDEN_CERRAR -> CERRANDO");
        entradas('1','0','0','0');                  -- y otra vez a mitad de cierre
        ciclo;
        espera('0','0','1','1', "4.3 CERRANDO + ORDEN_ABRIR -> ABRIENDO");
        entradas('0','0','0','1');
        ciclo;
        espera('0','1','0','0', "4.4 ABRIENDO -> ABIERTA");

        ---------------------------------------------------------------- 5. Prioridad de la orden
        entradas('0','1','0','0');
        ciclo(1);                                   -- CERRANDO
        entradas('1','0','0','0');
        ciclo(1);                                   -- ABRIENDO
        entradas('0','1','0','1');                  -- orden de cerrar y tope a la vez
        ciclo;
        espera('0','0','1','0', "5.1 ABRIENDO: ORDEN_CERRAR gana a POS_MAX");
        entradas('1','0','1','0');                  -- orden de abrir y pos 0 a la vez
        ciclo;
        espera('0','0','1','1', "5.2 CERRANDO: ORDEN_ABRIR gana a POS_MIN");

        ---------------------------------------------------------------- 6. Reset intermedio
        RESET <= '1';
        entradas('0','0','0','0');
        ciclo;
        espera('1','0','0','0', "6.1 reset a mitad de movimiento -> CERRADA");
        RESET <= '0';
        entradas('0','0','1','0');
        ciclo(2);
        espera('1','0','0','0', "6.2 tras el reset sigue CERRADA");

        ---------------------------------------------------------------- Resultado
        if n_err = 0 then
            report "Simulacion finalizada. Test superado." severity note;
        else
            report "Simulacion finalizada con " & integer'image(n_err) & " fallos."
                severity failure;
        end if;
        fin <= true;
        wait;
    end process;

end Behavioral;