library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_unit is
    generic (
        -- Nombre de coups d'horloge a compter.
        -- 200 000 000 correspondent a 2 s pour une horloge de 100 MHz.
        G_COUNT_MAX : positive := 200_000_000
    );
    port (
        clk         : in  std_logic;
        resetn      : in  std_logic;
        end_counter : out std_logic
    );
end entity counter_unit;

architecture behavioral of counter_unit is

    -- 28 bits permettent de representer les valeurs de 0 a 268 435 455.
    constant C_COUNTER_WIDTH : positive := 28;

    -- Le compteur commence a 0 : la derniere valeur atteinte est G_COUNT_MAX - 1.
    constant C_COUNT_LIMIT : unsigned(C_COUNTER_WIDTH - 1 downto 0) :=
        to_unsigned(G_COUNT_MAX - 1, C_COUNTER_WIDTH);

    -- Registre interne du compteur.
    signal counter : unsigned(C_COUNTER_WIDTH - 1 downto 0);

begin

    process(clk, resetn)
    begin
        -- Reset general asynchrone, actif a l'etat bas.
        if resetn = '0' then
            counter     <= (others => '0');
            end_counter <= '0';

        elsif rising_edge(clk) then
            -- Fin de comptage : retour a zero et impulsion d'un cycle.
            if counter = C_COUNT_LIMIT then
                counter     <= (others => '0');
                end_counter <= '1';
            else
                counter     <= counter + 1;
                end_counter <= '0';
            end if;
        end if;
    end process;

end architecture behavioral;
