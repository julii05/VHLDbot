----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Juliana Rodríguez
-- 
-- File Name: EDGEDTCTR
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

entity EDGEDTCTR is
    Port ( 
           CLK : in std_logic;
           SYNC_IN : in STD_LOGIC;
           EDGE : out STD_LOGIC);
end EDGEDTCTR;

architecture Behavioral of EDGEDTCTR is
    signal sreg : std_logic_vector(2 downto 0); 

begin
   process (CLK) 
    begin 
        if rising_edge(CLK) then 
            sreg <= sreg(1 downto 0) & SYNC_IN; 
        end if; 
    end process; 
    
    with sreg select 
        EDGE <= '1' when "011", 
            '0' when others; 

end Behavioral;