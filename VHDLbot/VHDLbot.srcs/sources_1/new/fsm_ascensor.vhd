----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.12.2026 10:35:31
-- Design Name: 
-- Module Name: fsm_ascensor - Behavioral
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

entity fsm_ascensor is
  Port ( 
    ACCION_SUBIR: in std_logic;
    ACCION_BAJAR: in std_logic;
    ACCION_QUIETO: in std_logic;
    PUERTA_ABIERTA: in std_logic;     -- puerta cerrada y abierta no van en la misma variable porque cuando se está abiendo y cerrando la puerta, no se sabría
    PUERTA_CERRADA: in std_logic; 
    
    
    ORDEN_CERRAR: out std_logic;
    ORDEN_ABRIR: out std_logic;
    ORDEN_SUBIR: out std_logic;
    ORDEN_BAJAR: out std_logic
  );
end fsm_ascensor;

architecture Behavioral of fsm_ascensor is

begin


end Behavioral;
