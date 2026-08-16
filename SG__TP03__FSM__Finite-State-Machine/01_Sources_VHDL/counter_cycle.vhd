library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_cycle is
    generic (
        -- Valeur transmise au module counter_unit.
        G_COUNT_MAX : positive := 200_000_000
    );
    port (
        clk       : in  std_logic;
        resetn    : in  std_logic;

        -- Commandes du compteur de cycles.
        cpt_raz   : in  std_logic;
        cpt_hold  : in  std_logic;
        cpt_count : in  std_logic;

        -- Sorties.
        nb_cycle  : out std_logic_vector(1 downto 0);
        led_drive : out std_logic
    );
end entity counter_cycle;

architecture behavioral of counter_cycle is

    -- Impulsion de fin de temporisation fournie par counter_unit.
    signal end_counter : std_logic;

    -- Registres internes.
    signal nb_cycle_reg  : unsigned(1 downto 0);
    signal led_drive_reg : std_logic;

begin

    -- Reutilisation du compteur de temporisation de la question 1.
    u_counter_unit : entity work.counter_unit(behavioral)
        generic map (
            G_COUNT_MAX => G_COUNT_MAX
        )
        port map (
            clk         => clk,
            resetn      => resetn,
            end_counter => end_counter
        );

    process(clk, resetn)
    begin
        -- Reset general asynchrone, actif a l'etat bas.
        if resetn = '0' then
            nb_cycle_reg  <= (others => '0');
            led_drive_reg <= '0';

        elsif rising_edge(clk) then
            -- La LED change d'etat ON/OFF a chaque fin de temporisation.
            if end_counter = '1' then
                led_drive_reg <= not led_drive_reg;
            end if;

            -- Priorite des commandes : RAZ > HOLD > COUNT.
            if cpt_raz = '1' then
                nb_cycle_reg <= (others => '0');

            elsif cpt_hold = '1' then
                null; -- maintien de la valeur courante

            elsif cpt_count = '1'
              and end_counter = '1'
              and led_drive_reg = '1' then

                -- led_drive_reg est lu avant son basculement.
                -- Le compteur s'incremente a la fin de la phase ON :
                -- une fois par clignotement complet.
                nb_cycle_reg <= nb_cycle_reg + 1;
            end if;
        end if;
    end process;

    -- Affectation des sorties.
    nb_cycle  <= std_logic_vector(nb_cycle_reg);
    led_drive <= led_drive_reg;

end architecture behavioral;
