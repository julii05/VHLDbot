----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Juliana Rodríguez
-- 
-- File Name: FMS_ASCENSOR
-- Create Date: 13/12/2026
-- Target Devices: Xilinx Artix-7 Nexys 4 DDR
-- Tool Version: Vivado 2026.1
-- Description:  
--              
--              
--              
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity comparador_pisos is
    Port ( pisoActual : in STD_LOGIC_VECTOR (1 downto 0);
           pisoDeseado : in STD_LOGIC_VECTOR (1 downto 0);
           accion : out STD_LOGIC_VECTOR (1 downto 0)); --00 quieto, 01 bajar, 10 subir
end comparador_pisos;

architecture Behavioral of comparador_pisos is

begin
    process(pisoActual, pisoDeseado)
    begin
        if pisoActual = pisoDeseado then
            accion <= "00";
        elsif pisoActual <pisoDeseado then
            accion <= "10";
        elsif pisoActual > pisoDeseado then
            accion <= "01";     
        end if;
        
    end process;

end Behavioral;
