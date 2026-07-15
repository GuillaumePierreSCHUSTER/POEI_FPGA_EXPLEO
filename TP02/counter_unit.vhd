library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity counter_unit is
    generic (
        G_COUNT_MAX : natural := 200_000_000
    );
    port ( 
        clk      : in  std_logic;
        enable   : in  std_logic;
        restart  : in  std_logic;
        end_flag : out std_logic
    );
end counter_unit;


architecture behavioral of counter_unit is

    -- Declaration des signaux internes
    constant Count_Max : unsigned(27 downto 0) := to_unsigned(G_COUNT_MAX, 28);

    signal counter      : unsigned(27 downto 0) := (others => '0');
    signal counter_next : unsigned(27 downto 0) := (others => '0');

    signal end_counter  : std_logic := '0';

begin

    -- Partie sequentielle
    process(clk)
    begin
        if rising_edge(clk) then

            if restart = '1' then
                counter     <= (others => '0');
                end_counter <= '0';

            elsif enable = '1' then

                if counter_next = Count_Max then
                    counter     <= (others => '0');
                    end_counter <= '1';

                else
                    counter     <= counter_next;
                    end_counter <= '0';

                end if;

            else
                end_counter <= '0';

            end if;

        end if;
    end process;


    -- Partie combinatoire
    counter_next <= counter + 1 when enable = '1'
                    else counter;


    -- Sortie du module
    end_flag <= end_counter;


end behavioral;