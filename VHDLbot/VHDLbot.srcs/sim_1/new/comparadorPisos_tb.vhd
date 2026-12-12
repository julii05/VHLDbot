library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity comparadorPisos_tb is
end comparadorPisos_tb;

architecture Behavioral of comparadorPisos_tb is
    component comparador_pisos is
    Port ( pisoActual : in STD_LOGIC_VECTOR (1 downto 0);
           pisoDeseado : in STD_LOGIC_VECTOR (1 downto 0);
           accion : out STD_LOGIC_VECTOR (1 downto 0)); --00 quieto, 01 bajar, 10 subir
    end component;
    
    --señales internas
    signal pisoActual_tb : std_logic_vector(1 downto 0);
    signal pisoDeseado_tb : std_logic_vector(1 downto 0);
    signal accion_tb : std_logic_vector(1 downto 0);

begin
    uut: comparador_pisos PORT MAP(
        pisoActual => pisoActual_tb,
        pisoDeseado => pisoDeseado_tb,
        accion => accion_tb
    );
    
    comparador : process
    begin
    --caso subir
    pisoActual_tb <= "00";
    pisoDeseado_tb <= "11"; 
    wait for 20 ns;
        
    --caso bajar
    pisoActual_tb <= "10";
    pisoDeseado_tb <= "01"; 
    wait for 20 ns;
    
    --caso quieto
    pisoActual_tb <= "11";
    pisoDeseado_tb <= "11"; 
    wait for 20 ns;
    
    wait;
    end process;
    

end Behavioral;
