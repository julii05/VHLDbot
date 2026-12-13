----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.12.2026 17:56:01
-- Design Name: 
-- Module Name: comparador_pisos - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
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
