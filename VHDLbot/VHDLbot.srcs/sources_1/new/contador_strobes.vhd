library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador_strobes is
    generic (
        MAX_CUENTA : positive := 100_000_000  -- 1 s a 100 MHz por defecto
    );
    port (
        clk    : in  std_logic;
        reset  : in  std_logic;                     -- síncrono, activo a '1'
        enable : in  std_logic;                     -- '1' mientras se mide tiempo
        strobe : out std_logic                      -- pulso de 1 ciclo al llegar al límite
    );
end entity contador_strobes;

architecture rtl of contador_strobes is
    signal cuenta : integer range 0 to MAX_CUENTA - 1 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            strobe <= '0';  -- por defecto dura exactamente 1 ciclo

            if reset = '1' then
                cuenta <= 0;
            elsif enable = '1' then
                if cuenta = MAX_CUENTA - 1 then
                    cuenta <= 0;
                    strobe <= '1';
                else
                    cuenta <= cuenta + 1;
                end if;
            else
                cuenta <= 0;  -- reinicio al parar para no dejar tiempos a medias
            end if;
        end if;
    end process;
end architecture rtl;