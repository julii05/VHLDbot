library ieee;
use ieee.std_logic_1164.all;

entity contador_strobes_tb is
end entity contador_strobes_tb;

architecture Behavorial of contador_strobes_tb is
    constant CLK_PERIOD : time     := 10 ns; -- 100 MHz
    constant MAX_SIM    : positive := 5;

    signal clk    : std_logic := '0';
    signal reset  : std_logic := '0';
    signal enable : std_logic := '0';
    signal strobe : std_logic;
begin
    clk <= not clk after CLK_PERIOD / 2;

    uut : entity work.contador_strobes
        generic map (
            MAX_CUENTA => MAX_SIM
        )
        port map (
            clk    => clk,
            reset  => reset,
            enable => enable,
            strobe => strobe
        );

    stim : process
    begin
        -- Reset inicial
        reset  <= '1';
        enable <= '0';
        wait for 3 * CLK_PERIOD;
        reset  <= '0';
        wait for 2 * CLK_PERIOD;

        -- Habilitar y esperar 2 strobes completos
        enable <= '1';
        wait for (MAX_SIM * 2 + 2) * CLK_PERIOD;

        -- Cortar enable a mitad de cuenta (debe reiniciar a 0)
        enable <= '0';
        wait for (MAX_SIM / 2) * CLK_PERIOD;

        -- Volver a habilitar: debe tardar MAX_SIM ciclos exactos desde 0
        enable <= '1';
        wait for (MAX_SIM + 2) * CLK_PERIOD;

        -- Reset en marcha
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        reset <= '0';
        wait for 4 * CLK_PERIOD;

        assert false report "Fin de tb_contador_strobes" severity note;
        wait;
    end process;
end architecture Behavorial;
