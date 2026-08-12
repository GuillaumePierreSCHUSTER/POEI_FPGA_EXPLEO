library ieee;
use ieee.std_logic_1164.all;

entity tb_rgb_fsm is
end entity tb_rgb_fsm;

architecture behavioral of tb_rgb_fsm is

    signal clk        : std_logic := '0';
    signal resetn     : std_logic := '0';
    signal restart    : std_logic := '0';
    signal end_count3 : std_logic := '0';

    signal color_r    : std_logic;
    signal color_g    : std_logic;
    signal color_b    : std_logic;

    -- Horloge de 100 MHz.
    constant hp        : time := 5 ns;
    constant period    : time := 2 * hp;
    constant obs_delay : time := 1 ns;

begin

    uut : entity work.rgb_fsm(behavioral)
        port map (
            clk        => clk,
            resetn     => resetn,
            restart    => restart,
            end_count3 => end_count3,
            color_r    => color_r,
            color_g    => color_g,
            color_b    => color_b
        );

    -- Generation de l'horloge.
    process
    begin
        wait for hp;
        clk <= not clk;
    end process;

    -- Sequence de test.
    process

        procedure check_color (
            constant exp_r : in std_logic;
            constant exp_g : in std_logic;
            constant exp_b : in std_logic;
            constant name  : in string
        ) is
        begin
            assert color_r = exp_r and color_g = exp_g and color_b = exp_b
                report "ERREUR : couleur incorrecte pour l'etat " & name
                severity error;
        end procedure;

        procedure pulse_end_count3 is
        begin
            end_count3 <= '1';
            wait until rising_edge(clk);
            wait for obs_delay;
            end_count3 <= '0';
        end procedure;

    begin

        ------------------------------------------------------------
        -- Scenario 1 : reset asynchrone
        ------------------------------------------------------------
        resetn <= '0';
        wait for period + obs_delay;
        check_color('1', '1', '1', "state_white pendant reset");

        ------------------------------------------------------------
        -- Scenario 2 : maintien de l'etat sans end_count3
        ------------------------------------------------------------
        resetn <= '1';
        wait for 3 * period;
        check_color('1', '1', '1', "state_white");

        ------------------------------------------------------------
        -- Scenario 3 : sequence normale
        ------------------------------------------------------------
        pulse_end_count3;
        check_color('1', '0', '0', "state_red");

        pulse_end_count3;
        check_color('0', '0', '1', "state_blue");

        pulse_end_count3;
        check_color('0', '1', '0', "state_green");

        pulse_end_count3;
        check_color('1', '0', '0', "retour state_red");

        ------------------------------------------------------------
        -- Scenario 4 : restart synchrone
        ------------------------------------------------------------
        wait until falling_edge(clk);
        restart <= '1';
        wait for obs_delay;

        -- Avant le prochain front montant, l'etat ne doit pas changer.
        check_color('1', '0', '0', "restart avant front montant");

        wait until rising_edge(clk);
        wait for obs_delay;
        check_color('1', '1', '1', "state_white apres restart");
        restart <= '0';

        ------------------------------------------------------------
        -- Scenario 5 : reset asynchrone pendant un autre etat
        ------------------------------------------------------------
        pulse_end_count3;
        check_color('1', '0', '0', "state_red avant reset");

        pulse_end_count3;
        check_color('0', '0', '1', "state_blue avant reset");

        wait for hp / 2;
        resetn <= '0';
        wait for obs_delay;
        check_color('1', '1', '1', "state_white apres reset asynchrone");

        report "Fin du testbench tb_rgb_fsm" severity note;
        wait;

    end process;

end architecture behavioral;
