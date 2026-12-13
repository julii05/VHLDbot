library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_ascensor_tb is
end fsm_ascensor_tb;

architecture Behavioral of fsm_ascensor_tb is
    component fsm_ascensor is
        Port ( 
            ACCION_SUBIR   : in  std_logic;
            ACCION_BAJAR   : in  std_logic;
            ACCION_QUIETO  : in  std_logic;
            PUERTA_ABIERTA : in  std_logic;
            PUERTA_CERRADA : in  std_logic; 
            RESET          : in  std_logic;
            CLK            : in  std_logic; 
        
            ORDEN_CERRAR   : out std_logic;
            ORDEN_ABRIR    : out std_logic;
            ORDEN_SUBIR    : out std_logic;
            ORDEN_BAJAR    : out std_logic
        );
    end component;
     
    signal ACCION_SUBIR_tb   : std_logic := '0';
    signal ACCION_BAJAR_tb   : std_logic := '0';
    signal ACCION_QUIETO_tb  : std_logic := '1';
    signal PUERTA_ABIERTA_tb : std_logic := '1';
    signal PUERTA_CERRADA_tb : std_logic := '0'; 
    signal RESET_tb          : std_logic := '1';
    signal CLK_tb            : std_logic := '0';

    signal ORDEN_CERRAR_tb   : std_logic;
    signal ORDEN_ABRIR_tb    : std_logic;
    signal ORDEN_SUBIR_tb    : std_logic;
    signal ORDEN_BAJAR_tb    : std_logic;

begin
    uut: fsm_ascensor PORT MAP(
        ACCION_SUBIR   => ACCION_SUBIR_tb,
        ACCION_BAJAR   => ACCION_BAJAR_tb,
        ACCION_QUIETO  => ACCION_QUIETO_tb,
        PUERTA_ABIERTA => PUERTA_ABIERTA_tb,
        PUERTA_CERRADA => PUERTA_CERRADA_tb,
        RESET          => RESET_tb,
        CLK            => CLK_tb,
        ORDEN_CERRAR   => ORDEN_CERRAR_tb,
        ORDEN_ABRIR    => ORDEN_ABRIR_tb,
        ORDEN_SUBIR    => ORDEN_SUBIR_tb,
        ORDEN_BAJAR    => ORDEN_BAJAR_tb
    );
    
    clk_proceso : process
    begin
        CLK_tb <= '0';
        wait for 10 ns;
        CLK_tb <= '1';
        wait for 10 ns;
    end process;
    
    fsm_proceso: process
    begin
        -- reset, pasa a S0 (ORDEN_ABRIR = 1)
        RESET_tb <= '1';
        wait for 40 ns;
        RESET_tb <= '0';
        wait for 20 ns;

        -- petición subir con puerta abierta, pasa a S1 (ORDEN_CERRAR = 1)
        ACCION_QUIETO_tb <= '0';
        ACCION_SUBIR_tb  <= '1';
        wait for 40 ns;

        -- puerta a medio cerrar, sigue en S1
        PUERTA_ABIERTA_tb <= '0';
        PUERTA_CERRADA_tb <= '0';
        wait for 40 ns;

        -- puerta cerrada, a S2 (ORDEN_SUBIR = 1)
        PUERTA_CERRADA_tb <= '1';
        wait for 60 ns;

        -- llega a piso deseado, a S0 
        ACCION_SUBIR_tb  <= '0';
        ACCION_QUIETO_tb <= '1';
        wait for 40 ns;

        -- puerta se abre por completo, en S0
        PUERTA_CERRADA_tb <= '0';
        PUERTA_ABIERTA_tb <= '1';
        wait for 40 ns;

        -- petición bajar, a S1 (ORDEN_CERRAR = 1)
        ACCION_QUIETO_tb <= '0';
        ACCION_BAJAR_tb  <= '1';
        wait for 40 ns;

        -- puerta cerrada, a S3 (ORDEN_BAJAR = 1)
        PUERTA_ABIERTA_tb <= '0';
        PUERTA_CERRADA_tb <= '1';
        wait for 60 ns;

        -- llega a piso deseado, a S0 
        ACCION_BAJAR_tb  <= '0';
        ACCION_QUIETO_tb <= '1';
        wait for 40 ns;

        PUERTA_CERRADA_tb <= '0';
        PUERTA_ABIERTA_tb <= '1';
        wait;
    end process;

end Behavioral;
