----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Álvaro Pérez
-- 
-- File Name: SINCRONIZADOR
-- Create Date: 19/12/2026
-- Target Devices: Xilinx Artix-7 Nexys 4 DDR
-- Tool Version: Vivado 2026.1
-- Description: Sincronizador genérico de doble flip-flop por entrada para
--              adaptar señales externas asíncronas al reloj de 100 MHz y
--              reducir el riesgo de metaestabilidad antes del antirrebote y
--              el detector de flanco.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity sincronizador is
    Port ( ASYNC_IN : in STD_LOGIC;
           clk : in STD_LOGIC;
           SYNC_OUT : out STD_LOGIC);
end sincronizador;

architecture Behavioral of sincronizador is
    signal sreg : std_logic_vector(1 downto 0); 
begin
process (CLK) 
    begin 
        if rising_edge(CLK) then   
            sync_out <= sreg(1); 
            sreg <= sreg(0) & async_in; 
        end if; 
    end process;

end Behavioral;
