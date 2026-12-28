library ieee;
use ieee.std_logic_1164.all;

entity contador_piso_tb is
end entity contador_piso_tb;

architecture Behavorial of contador_piso_tb is
    constant CLK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal reset       : std_logic := '0';
    signal strobe_cab  : std_logic := '0';
    signal subiendo    : std_logic := '0';
    signal bajando     : std_logic := '0';
    signal piso_actual : std_logic_vector(1 downto 0);

    procedure dar_strobe(signal s : out std_logic) is
    begin
        s <= '1';
        wait for CLK_PERIOD;
        s <= '0';
        wait for 3 * CLK_PERIOD; -- ciclos sin strobe (no debe cambiar)
    end procedure;
begin
    clk <= not clk after CLK_PERIOD / 2;

    uut : entity work.contador_piso
        generic map (
            PISO_INICIAL => 0
        )
        port map (
            clk         => clk,
            reset       => reset,
            strobe_cab  => strobe_cab,
            subiendo    => subiendo,
            bajando     => bajando,
            piso_actual => piso_actual
        );

    stim : process
    begin
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        reset <= '0';
        wait for 2 * CLK_PERIOD;

        -- Subir de 0 a 3 y forzar saturación en 3
        subiendo <= '1';
        bajando  <= '0';
        for i in 1 to 5 loop
            dar_strobe(strobe_cab);
        end loop;

        -- Bajar de 3 a 0 y forzar saturación en 0
        subiendo <= '0';
        bajando  <= '1';
        for i in 1 to 5 loop
            dar_strobe(strobe_cab);
        end loop;

        -- Reset vuelve a PISO_INICIAL (0)
        subiendo <= '1';
        bajando  <= '0';
        dar_strobe(strobe_cab);
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        reset <= '0';
        wait for 2 * CLK_PERIOD;

        assert false report "Fin de tb_contador_piso" severity note;
        wait;
    end process;
end architecture Behavorial;