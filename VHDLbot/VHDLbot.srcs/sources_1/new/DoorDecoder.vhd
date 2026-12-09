library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.elevator_pkg.all;

entity door_decoder is
    generic (N_LEDS : positive := 16);
    port (
        pos  : in  std_logic_vector(clog2(N_LEDS/2+1)-1 downto 0);
        leds : out std_logic_vector(N_LEDS-1 downto 0)
    );
end door_decoder;

architecture dataflow of door_decoder is
begin
    process (pos)
        variable d : integer;
    begin
        for i in 0 to N_LEDS-1 loop
            if i < N_LEDS/2 then
                d := N_LEDS/2 - 1 - i;     -- distancia al centro (0 = LEDs centrales)
            else
                d := i - N_LEDS/2;
            end if;
            if d >= to_integer(unsigned(pos)) then
                leds(i) <= '1';
            else
                leds(i) <= '0';
            end if;
        end loop;
    end process;
end dataflow;