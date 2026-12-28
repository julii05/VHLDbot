library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador_puerta is
    generic (
        PASOS_MAX : positive := 4  -- ej. 4 pasos para 8 LEDs por parejas
    );
    port (
        clk            : in  std_logic;
        reset          : in  std_logic;
        strobe_puerta  : in  std_logic;                     -- pulso de ritmo de puerta
        abriendo       : in  std_logic;                     -- desde fsm_puertas
        cerrando       : in  std_logic;                     -- desde fsm_puertas
        estado_puerta  : out integer range 0 to PASOS_MAX;  -- 0=abierta, PASOS_MAX=cerrada
        puerta_abierta : out std_logic;
        puerta_cerrada : out std_logic
    );
end entity contador_puerta;

architecture rtl of contador_puerta is
    signal pos : integer range 0 to PASOS_MAX := 0; -- arranca abierta (0)
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pos <= 0;
            elsif strobe_puerta = '1' then
                if cerrando = '1' and pos < PASOS_MAX then
                    pos <= pos + 1;
                elsif abriendo = '1' and pos > 0 then
                    pos <= pos - 1;
                end if;
            end if;
        end if;
    end process;

    estado_puerta  <= pos;
    puerta_abierta <= '1' when pos = 0 else '0';
    puerta_cerrada <= '1' when pos = PASOS_MAX else '0';
end architecture rtl;