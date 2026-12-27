----------------------------------------------------------------------------------
-- Project Name: Ascensor FPGA
-- Company: Equipo Paquetes
-- Engineer: Álvaro Pérez
-- 
-- File Name: FSM_CABINA
-- Create Date: 27/12/2026
-- Target Devices: Xilinx Artix-7 Nexys 4 DDR
-- Tool Version: Vivado 2026.1
-- Description: Máquina de estados de Moore que controla la puerta de la cabina
--              (CERRADA, ABRIENDO, ABIERTA, CERRANDO). Obedece las órdenes de
--              abrir y cerrar de FSM_ASCENSOR, mantiene su estado si no recibe
--              ninguna e invierte el movimiento si la orden cambia a mitad de
--              recorrido. Activa el strobe y fija el sentido del contador de
--              puerta, y avisa de puerta cerrada o abierta al ascensor.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_cabina is
  Port (
    CLK            : in  std_logic;
    RESET          : in  std_logic;   -- activo a '1', como en fsm_ascensor

    ORDEN_ABRIR    : in  std_logic;   -- de fsm_ascensor
    ORDEN_CERRAR   : in  std_logic;   -- de fsm_ascensor
    POS_MIN        : in  std_logic;   -- del contador: puerta en posición 0
    POS_MAX        : in  std_logic;   -- del contador: puerta en posición máxima

    PUERTA_CERRADA : out std_logic;   -- a fsm_ascensor
    PUERTA_ABIERTA : out std_logic;   -- a fsm_ascensor y salida "puerta"
    MOVIMIENTO     : out std_logic;   -- al run del strobe_gen
    SENTIDO_ABRIR  : out std_logic    -- al up del contador
  );
end fsm_cabina;

architecture Behavioral of fsm_cabina is
    type STATES is (CERRADA, ABRIENDO, ABIERTA, CERRANDO);
    signal estado_actual    : STATES := CERRADA;
    signal siguiente_estado : STATES;
begin

    state_register: process (CLK)
    begin
        if rising_edge(CLK) then
            if RESET = '1' then
                estado_actual <= CERRADA;
            else
                estado_actual <= siguiente_estado;
            end if;
        end if;
    end process;

    nextstate_decod: process (estado_actual, ORDEN_ABRIR, ORDEN_CERRAR, POS_MIN, POS_MAX)
    begin
        siguiente_estado <= estado_actual;
        case estado_actual is
            when CERRADA =>
                if ORDEN_ABRIR = '1' then
                    siguiente_estado <= ABRIENDO;
                end if;
            when ABRIENDO =>
                if ORDEN_CERRAR = '1' then          -- marcha atrás
                    siguiente_estado <= CERRANDO;
                elsif POS_MAX = '1' then
                    siguiente_estado <= ABIERTA;
                end if;
            when ABIERTA =>
                if ORDEN_CERRAR = '1' then
                    siguiente_estado <= CERRANDO;
                end if;
            when CERRANDO =>
                if ORDEN_ABRIR = '1' then           -- marcha atrás
                    siguiente_estado <= ABRIENDO;
                elsif POS_MIN = '1' then
                    siguiente_estado <= CERRADA;
                end if;
        end case;
    end process;

    output_decod: process (estado_actual)
    begin
        PUERTA_CERRADA <= '0';
        PUERTA_ABIERTA <= '0';
        MOVIMIENTO     <= '0';
        SENTIDO_ABRIR  <= '0';
        case estado_actual is
            when CERRADA  => PUERTA_CERRADA <= '1';
            when ABRIENDO => MOVIMIENTO <= '1'; SENTIDO_ABRIR <= '1';
            when ABIERTA  => PUERTA_ABIERTA <= '1';
            when CERRANDO => MOVIMIENTO <= '1';
        end case;
    end process;
end Behavioral;