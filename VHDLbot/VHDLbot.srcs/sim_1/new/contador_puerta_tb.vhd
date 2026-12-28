library ieee;
use ieee.std_logic_1164.all;

entity contador_puerta_tb is
end entity contador_puerta_tb;

architecture Behavorial of contador_puerta_tb is
    constant CLK_PERIOD : time     := 10 ns;
    constant PASOS_SIM  : positive := 4;

    signal clk            : std_logic := '0';
    signal reset          : std_logic := '0';
    signal strobe_puerta  : std_logic := '0';
    signal abriendo       : std_logic := '0';
    signal cerrando       : std_logic := '0';
    signal estado_puerta  : integer range 0 to PASOS_SIM;
    signal puerta_abierta : std_logic;
    signal puerta_cerrada : std_logic;

    procedure dar_strobe(signal s : out std_logic) is
    begin
        s <= '1';
        wait for CLK_PERIOD;
        s <= '0';
        wait for 2 * CLK_PERIOD;
    end procedure;
begin
    clk <= not clk after CLK_PERIOD / 2;

    uut : entity work.contador_puerta
        generic map (
            PASOS_MAX => PASOS_SIM
        )
        port map (
            clk            => clk,
            reset          => reset,
            strobe_puerta  => strobe_puerta,
            abriendo       => abriendo,
            cerrando       => cerrando,
            estado_puerta  => estado_puerta,
            puerta_abierta => puerta_abierta,
            puerta_cerrada => puerta_cerrada
        );

    stim : process
    begin
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        reset <= '0';
        wait for 2 * CLK_PERIOD;

        -- Cerrar puerta (0 -> 4) y comprobar saturación
        cerrando <= '1';
        abriendo <= '0';
        for i in 1 to 6 loop
            dar_strobe(strobe_puerta);
        end loop;

        -- Abrir puerta (4 -> 0) y comprobar saturación
        cerrando <= '0';
        abriendo <= '1';
        for i in 1 to 6 loop
            dar_strobe(strobe_puerta);
        end loop;

        -- Reset
        cerrando <= '1';
        abriendo <= '0';
        dar_strobe(strobe_puerta);
        reset <= '1';
        wait for 2 * CLK_PERIOD;
        reset <= '0';
        wait for 2 * CLK_PERIOD;

        assert false report "Fin de tb_contador_puerta" severity note;
        wait;
     end process;
end architecture Behavorial;