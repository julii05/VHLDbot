----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Álvaro Pérez
-- 
-- File Name: DOOR_DECODER
-- Create Date: 9/12/2026
-- Target Devices: Xilinx Artix-7 Nexys 4 DDR
-- Tool Version: Vivado 2026.1
-- Description:  
--              Decodificador combinacional que convierte la posición de la puerta
--              (salida del contador de la cabina) en la fila de LEDs de la placa.
--              Posición 0 = puerta cerrada: todos los LEDs encendidos.
--              Cada paso de apertura apaga una pareja de LEDs, empezando por los
--              dos centrales y avanzando hacia los extremos.
--              Posición N_LEDS/2 = puerta abierta: todos los LEDs apagados.
--              Al cerrar, el recorrido es el inverso.
--              Genérico N_LEDS (par): permite cambiar el número de LEDs sin
--              modificar el código. Con 16 LEDs hay 8 pasos de apertura.
----------------------------------------------------------------------------------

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