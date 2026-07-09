library ieee;
use ieee.std_logic_1164.all;


entity led_blinker is
    generic (
        G_COUNT_MAX : natural := 200_000_000
    );
    port (
        clk     : in  std_logic;
        enable  : in  std_logic;
        restart : in  std_logic;
        led     : out std_logic
    );
end led_blinker;


architecture behavioral of led_blinker is

    -- Signal interne issu du compteur
    signal end_flag : std_logic := '0';

    -- Registre de controle de la LED
    signal led_reg  : std_logic := '0';

    -- Declaration du module compteur independant
    component counter_unit
        generic (
            G_COUNT_MAX : natural := 200_000_000
        );
        port (
            clk      : in  std_logic;
            enable   : in  std_logic;
            restart  : in  std_logic;
            end_flag : out std_logic
        );
    end component;

begin

    -- Instanciation du compteur de temporisation
    counter_unit_inst : counter_unit
        generic map (
            G_COUNT_MAX => G_COUNT_MAX
        )
        port map (
            clk      => clk,
            enable   => enable,
            restart  => restart,
            end_flag => end_flag
        );


    -- Controle de la LED
    process(clk)
    begin
        if rising_edge(clk) then

            if restart = '1' then
                led_reg <= '0';

            elsif enable = '1' then

                if end_flag = '1' then
                    led_reg <= not led_reg;
                end if;

            end if;

        end if;
    end process;


    -- Affectation de la sortie
    led <= led_reg;


end behavioral;