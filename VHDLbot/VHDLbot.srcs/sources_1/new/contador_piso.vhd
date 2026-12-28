library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador_piso is
    generic (
        PISO_INICIAL : integer range 0 to 3 := 0
    );
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        strobe_cab  : in  std_logic;                     -- pulso de avance de cabina
        subiendo    : in  std_logic;                     -- desde fsm_ascensor
        bajando     : in  std_logic;                     -- desde fsm_ascensor
        piso_actual : out std_logic_vector(1 downto 0) -- 00=P0, 01=P1, 10=P2, 11=P3
    );
end entity contador_piso;

architecture rtl of contador_piso is
    signal piso : integer range 0 to 3 := PISO_INICIAL;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                piso <= PISO_INICIAL;
            elsif strobe_cab = '1' then
                if subiendo = '1' and piso < 3 then
                    piso <= piso + 1;
                elsif bajando = '1' and piso > 0 then
                    piso <= piso - 1;
                end if;
            end if;
        end if;
    end process;

    piso_actual <= std_logic_vector(to_unsigned(piso, 2));
end architecture rtl;