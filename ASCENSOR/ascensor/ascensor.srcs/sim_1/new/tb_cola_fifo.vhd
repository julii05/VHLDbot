library ieee;
use ieee.std_logic_1164.all;

entity tb_cola_fifo is
end tb_cola_fifo;

architecture tb of tb_cola_fifo is

    component cola_fifo
        port (CLK          : in  std_logic;
              RESET        : in  std_logic;
              PUSH         : in  std_logic;
              PISO_IN      : in  std_logic_vector (1 downto 0);
              PISO_ACTUAL  : in  std_logic_vector (1 downto 0);
              POP          : in  std_logic;
              PISO_DESTINO : out std_logic_vector (1 downto 0);
              COLA_VACIA   : out std_logic;
              COLA_LLENA   : out std_logic);
    end component;

    signal CLK          : std_logic;
    signal RESET        : std_logic;
    signal PUSH         : std_logic;
    signal PISO_IN      : std_logic_vector (1 downto 0);
    signal PISO_ACTUAL  : std_logic_vector (1 downto 0);
    signal POP          : std_logic;
    signal PISO_DESTINO : std_logic_vector (1 downto 0);
    signal COLA_VACIA   : std_logic;
    signal COLA_LLENA   : std_logic;

    constant TbPeriod : time := 10 ns;
    signal TbClock    : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : cola_fifo
    port map (CLK          => CLK,
              RESET        => RESET,
              PUSH         => PUSH,
              PISO_IN      => PISO_IN,
              PISO_ACTUAL  => PISO_ACTUAL,
              POP          => POP,
              PISO_DESTINO => PISO_DESTINO,
              COLA_VACIA   => COLA_VACIA,
              COLA_LLENA   => COLA_LLENA);

    -- Generacion de reloj
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';
    CLK <= TbClock;

    stimuli : process

        -- Pulso de PUSH de un ciclo con el piso indicado
        procedure push_piso(p : in std_logic_vector(1 downto 0)) is
        begin
            wait until falling_edge(CLK);
            PISO_IN <= p;
            PUSH    <= '1';
            wait until falling_edge(CLK);
            PUSH    <= '0';
        end procedure;

        -- Pulso de POP de un ciclo
        procedure pop_cola is
        begin
            wait until falling_edge(CLK);
            POP <= '1';
            wait until falling_edge(CLK);
            POP <= '0';
        end procedure;

    begin
        -- Inicializacion
        PUSH        <= '0';
        POP         <= '0';
        PISO_IN     <= "00";
        PISO_ACTUAL <= "00";

        -- Reset inicial
        RESET <= '1';
        wait for 100 ns;
        RESET <= '0';
        wait until falling_edge(CLK);

        -- TEST 1: tras reset esta vacia
        assert COLA_VACIA = '1' and COLA_LLENA = '0'
            report "T1: tras reset debe estar vacia" severity error;

        -- TEST 2: no encola el piso actual si esta vacia
        PISO_ACTUAL <= "00";
        push_piso("00");
        wait until falling_edge(CLK);
        assert COLA_VACIA = '1'
            report "T2: no debe encolar el piso actual con cola vacia" severity error;

        -- TEST 3: push de un piso valido
        push_piso("10");
        wait until falling_edge(CLK);
        assert COLA_VACIA = '0' and PISO_DESTINO = "10"
            report "T3: debe quedar 10 en cabeza" severity error;

        -- TEST 4: orden FIFO (primero en entrar, primero en salir)
        push_piso("01");
        push_piso("11");
        pop_cola;
        wait until falling_edge(CLK);
        assert PISO_DESTINO = "01"
            report "T4a: tras pop debe salir 01" severity error;
        pop_cola;
        wait until falling_edge(CLK);
        assert PISO_DESTINO = "11"
            report "T4b: tras pop debe salir 11" severity error;

        -- TEST 5: vaciar la cola
        pop_cola;
        wait until falling_edge(CLK);
        assert COLA_VACIA = '1'
            report "T5: debe quedar vacia" severity error;

        -- TEST 6: pop con la cola vacia no debe hacer nada
        pop_cola;
        wait until falling_edge(CLK);
        assert COLA_VACIA = '1' and COLA_LLENA = '0'
            report "T6: pop en vacia no debe alterar nada" severity error;

        -- TEST 7: llenar la cola (pisos alternados para evitar el filtro de repetidos)
        PISO_ACTUAL <= "00";
        push_piso("01");
        push_piso("10");
        push_piso("01");
        push_piso("10");
        wait until falling_edge(CLK);
        assert COLA_LLENA = '1'
            report "T7: debe estar llena" severity error;

        -- TEST 8: push con la cola llena se ignora
        push_piso("11");
        wait until falling_edge(CLK);
        assert COLA_LLENA = '1' and PISO_DESTINO = "01"
            report "T8: push con cola llena debe ignorarse" severity error;

        -- TEST 9: wrap-around (vaciar y volver a llenar con los punteros dando la vuelta)
        pop_cola; pop_cola; pop_cola; pop_cola;
        wait until falling_edge(CLK);
        assert COLA_VACIA = '1'
            report "T9a: debe vaciarse" severity error;
        push_piso("11");
        push_piso("01");
        wait until falling_edge(CLK);
        assert PISO_DESTINO = "11"
            report "T9b: wrap-around fallido" severity error;

        -- TEST 10: reset con datos dentro
        RESET <= '1';
        wait for 20 ns;
        RESET <= '0';
        wait until falling_edge(CLK);
        assert COLA_VACIA = '1'
            report "T10: reset debe vaciar la cola" severity error;

        report "FIN DE SIMULACION" severity note;
        TbSimEnded <= '1';
        wait;
    end process;

end tb;

configuration cfg_tb_cola_fifo of tb_cola_fifo is
    for tb
    end for;
end cfg_tb_cola_fifo;
