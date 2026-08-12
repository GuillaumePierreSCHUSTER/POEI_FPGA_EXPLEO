library ieee;
use ieee.std_logic_1164.all;

entity top_fsm is
    generic (
        -- 200 000 000 correspondent a 2 s a 100 MHz.
        -- Avec l'horloge physique de 125 MHz de la Cora Z7,
        -- utiliser 250 000 000 pour conserver une duree de 2 s.
        G_COUNT_MAX : positive := 200_000_000
    );
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        restart : in  std_logic;

        led_r   : out std_logic;
        led_g   : out std_logic;
        led_b   : out std_logic
    );
end entity top_fsm;

architecture behavioral of top_fsm is

    -- Reset interne actif bas utilise par les sous-modules.
    signal resetn : std_logic;

    -- Signaux du compteur de cycles.
    signal nb_cycle  : std_logic_vector(1 downto 0);
    signal led_drive : std_logic;
    signal cpt_raz   : std_logic;

    -- Signal de transition de la FSM.
    signal end_count3 : std_logic;

    -- Couleur selectionnee par la FSM.
    signal color_r : std_logic;
    signal color_g : std_logic;
    signal color_b : std_logic;

begin

    -- Les boutons de la carte sont utilises en logique active a l'etat haut.
    resetn <= not reset;

    -- Detection des trois clignotements.
    end_count3 <= '1' when nb_cycle = "11" else '0';

    -- Le compteur de cycles est remis a zero apres trois clignotements
    -- ou lors d'une demande de restart.
    cpt_raz <= end_count3 or restart;

    u_counter_cycle : entity work.counter_cycle(behavioral)
        generic map (
            G_COUNT_MAX => G_COUNT_MAX
        )
        port map (
            clk       => clk,
            resetn    => resetn,
            cpt_raz   => cpt_raz,
            cpt_hold  => '0',
            cpt_count => '1',
            nb_cycle  => nb_cycle,
            led_drive => led_drive
        );

    u_rgb_fsm : entity work.rgb_fsm(behavioral)
        port map (
            clk        => clk,
            resetn     => resetn,
            restart    => restart,
            end_count3 => end_count3,
            color_r    => color_r,
            color_g    => color_g,
            color_b    => color_b
        );

    -- La FSM choisit la couleur ; counter_cycle gere l'etat ON/OFF.
    led_r <= led_drive and color_r;
    led_g <= led_drive and color_g;
    led_b <= led_drive and color_b;

end architecture behavioral;
