library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cola_fifo is
    Port (
        CLK          : in  STD_LOGIC;
        RESET        : in  STD_LOGIC;
        -- Entradas desde codificador_botones
        PUSH         : in  STD_LOGIC;
        PISO_IN      : in  STD_LOGIC_VECTOR (1 downto 0);
        -- Entrada desde cabina (para no encolar el piso donde ya está si está vacía)
        PISO_ACTUAL  : in  STD_LOGIC_VECTOR (1 downto 0);
        -- Entrada desde fsm_ascensor (señal POP del estado S4)
        POP          : in  STD_LOGIC;
        -- Salidas hacia comparador_pisos y fsm_ascensor
        PISO_DESTINO : out STD_LOGIC_VECTOR (1 downto 0);
        COLA_VACIA   : out STD_LOGIC;
        COLA_LLENA   : out STD_LOGIC
    );
end cola_fifo;

architecture Behavioral of cola_fifo is
    type t_memoria is array (0 to 3) of STD_LOGIC_VECTOR(1 downto 0);
    signal mem : t_memoria := (others => "00");

    signal wr_ptr      : unsigned(1 downto 0) := (others => '0');
    signal rd_ptr      : unsigned(1 downto 0) := (others => '0');
    signal contador    : unsigned(2 downto 0) := (others => '0');
    signal ultimo_piso : STD_LOGIC_VECTOR(1 downto 0) := "00";

    signal vacia_i     : STD_LOGIC;
    signal llena_i     : STD_LOGIC;
    signal push_valido : STD_LOGIC;
    signal pop_valido  : STD_LOGIC;
begin

    vacia_i <= '1' when contador = 0 else '0';
    llena_i <= '1' when contador = 4 else '0';

    -- Evita guardar pulsaciones repetidas seguidas o el piso actual si está vacía
    push_valido <= '1' when (PUSH = '1' and llena_i = '0') and
                            ((vacia_i = '1' and PISO_IN /= PISO_ACTUAL) or
                             (vacia_i = '0' and PISO_IN /= ultimo_piso))
                   else '0';

    pop_valido  <= '1' when (POP = '1' and vacia_i = '0') else '0';

    process(CLK, RESET)
    begin
        if RESET = '1' then
            mem         <= (others => "00");
            wr_ptr      <= (others => '0');
            rd_ptr      <= (others => '0');
            contador    <= (others => '0');
            ultimo_piso <= "00";
        elsif rising_edge(CLK) then
            if push_valido = '1' then
                mem(to_integer(wr_ptr)) <= PISO_IN;
                wr_ptr      <= wr_ptr + 1;
                ultimo_piso <= PISO_IN;
            end if;

            if pop_valido = '1' then
                rd_ptr <= rd_ptr + 1;
            end if;

            if push_valido = '1' and pop_valido = '0' then
                contador <= contador + 1;
            elsif push_valido = '0' and pop_valido = '1' then
                contador <= contador - 1;
            end if;
        end if;
    end process;

    PISO_DESTINO <= mem(to_integer(rd_ptr));
    COLA_VACIA   <= vacia_i;
    COLA_LLENA   <= llena_i;

end Behavioral;