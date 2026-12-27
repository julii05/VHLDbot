----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Juliana Rodríguez
-- 
-- File Name: FMS_ASCENSOR
-- Create Date: 19/12/2026
-- Target Devices: Xilinx Artix-7 Nexys 4 DDR
-- Tool Version: Vivado 2026.1
-- Description:  
--              
--              
--              
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm_ascensor is
  Port ( 
    ACCION_SUBIR   : in std_logic;
    ACCION_BAJAR   : in std_logic;
    ACCION_QUIETO  : in std_logic;
    PUERTA_ABIERTA : in std_logic;
    PUERTA_CERRADA : in std_logic; 
    RESET          : in std_logic;
    CLK            : in std_logic; 

    ORDEN_CERRAR   : out std_logic;
    ORDEN_ABRIR    : out std_logic;
    ORDEN_SUBIR    : out std_logic;
    ORDEN_BAJAR    : out std_logic
  );
end fsm_ascensor;

architecture Behavioral of fsm_ascensor is
    type STATES is (S0, S1, S2, S3, S4); -- abrir, cerrar, subir, bajar, espera intermedia
    signal estado_actual    : STATES := S0; 
    signal siguiente_estado : STATES;
begin

    state_register: process (CLK, RESET)
    begin
        if RESET = '1' then
            estado_actual <= S0;
        elsif rising_edge(CLK) then
            estado_actual <= siguiente_estado;
        end if;
    end process;
    
    nextstate_decod: process (estado_actual, ACCION_SUBIR, ACCION_BAJAR, ACCION_QUIETO, PUERTA_ABIERTA, PUERTA_CERRADA)
    begin
        siguiente_estado <= estado_actual; -- por defecto se mantiene mismo estado 
        
        case estado_actual is 
            -- S0: reposo / abrir puerta (salida 0100, orden abrir)
            when S0 => 
                -- transicion 100x0 o 010x0 -> pasa a S4
                if ((ACCION_SUBIR = '1' or ACCION_BAJAR = '1') and PUERTA_CERRADA = '0') then       
                    siguiente_estado <= S4; 
                end if; 
            
            -- S4: espera intermedia (salida 0100, orden abrir, en el futuro se comunicara con fifo para que de la siguiente peticion)
            when S4 => 
                -- transicion 100x0 o 010x0 -> pasa a S1
                if ((ACCION_SUBIR = '1' or ACCION_BAJAR = '1') and PUERTA_CERRADA = '0') then       
                    siguiente_estado <= S1; 
                end if; 

            -- S1: cerrar puerta (salida 1000, orden cerrar)
            when S1 =>  
                if (PUERTA_CERRADA = '1' and PUERTA_ABIERTA = '0') then
                    if (ACCION_SUBIR = '1') then       -- 10001
                        siguiente_estado <= S2;
                    elsif (ACCION_BAJAR = '1') then    -- 01001
                        siguiente_estado <= S3;
                    elsif (ACCION_QUIETO = '1') then   -- 00101
                        siguiente_estado <= S0;
                    end if;
                end if;

            -- S2: subiendo (salida 0010, orden subir)
            when S2 =>  
                -- transicion 00101 -> ya llegó al piso, vuelve a S0
                if (ACCION_QUIETO = '1' and PUERTA_ABIERTA = '0' and PUERTA_CERRADA = '1') then       
                    siguiente_estado <= S0; 
                end if; 

            -- S3: bajando (salida 0001, orden bajar) lo mismo que s2
            when S3 =>  
                -- Transición 00101 -> llegó al piso, vuelve a S0
                if (ACCION_QUIETO = '1' and PUERTA_ABIERTA = '0' and PUERTA_CERRADA = '1') then       
                    siguiente_estado <= S0; 
                end if; 

            when others => 
                siguiente_estado <= S0; 
        end case; 
    end process;

    output_decod: process (estado_actual)
    begin
        ORDEN_CERRAR <= '0';
        ORDEN_ABRIR  <= '0';
        ORDEN_SUBIR  <= '0';
        ORDEN_BAJAR  <= '0';

        case estado_actual is
            when S0 => -- 0100
                ORDEN_ABRIR  <= '1';
            when S4 => -- 0100
                ORDEN_ABRIR  <= '1';
            when S1 => -- 1000
                ORDEN_CERRAR <= '1';
            when S2 => -- 0010
                ORDEN_SUBIR  <= '1';
            when S3 => -- 0001
                ORDEN_BAJAR  <= '1';
        end case;
    end process;
    
end Behavioral;
