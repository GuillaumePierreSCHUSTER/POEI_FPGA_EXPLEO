library ieee;
use ieee.std_logic_1164.all;

entity tb_top_fsm is
end entity tb_top_fsm;

architecture behavioral of tb_top_fsm is

    signal clk     : std_logic := '0';
    signal reset   : std_logic := '1';
    signal restart : std_logic := '0';

    signal led_r   : std_logic;
    signal led_g   : std_logic;
    signal led_b   : std_logic;

    -- Horloge de 100 MHz.
    constant hp        : time := 5 ns;
    constant period    : time := 2 * hp;
    constant obs_delay : time := 1 ns;

    -- Valeur reduite pour accelerer la simulation.
    constant C_COUNT_MAX_SIM : positive := 4;

begin

    uut : entity work.top_fsm(behavioral)
        generic map (
            G_COUNT_MAX => C_COUNT_MAX_SIM
        )
        port map (
            clk     => clk,
            reset   => reset,
            restart => restart,
            led_r   => led_r,
            led_g   => led_g,
            led_b   => led_b
        );

    -- Generation de l'horloge.
    process
    begin
        wait for hp;
        clk <= not clk;
    end process;

    -- Sequence de test.
    process

        procedure check_blinks (
            constant exp_r       : in std_logic;
            constant exp_g       : in std_logic;
            constant exp_b       : in std_logic;
            constant blink_count : in positive;
            constant color_name  : in string
        ) is
        begin
            for i in 1 to blink_count loop
                -- Phase ON de la couleur attendue.
                wait until led_r = exp_r and led_g = exp_g and led_b = exp_b;
                wait for obs_delay;

                assert led_r = exp_r and led_g = exp_g and led_b = exp_b
                    report "ERREUR : phase ON incorrecte pour " & color_name
                    severity error;

                -- Phase OFF commune a toutes les couleurs.
                wait until led_r = '0' and led_g = '0' and led_b = '0';
                wait for obs_delay;

                assert led_r = '0' and led_g = '0' and led_b = '0'
                    report "ERREUR : phase OFF incorrecte pour " & color_name
                    severity error;
            end loop;
        end procedure;

    begin

        ------------------------------------------------------------
        -- Scenario 1 : reset general
        ------------------------------------------------------------
        reset   <= '1';
        restart <= '0';
        wait for 2 * period + obs_delay;

        assert led_r = '0' and led_g = '0' and led_b = '0'
            report "ERREUR : les LED doivent etre eteintes pendant reset"
            severity error;

        ------------------------------------------------------------
        -- Scenario 2 : sequence normale
        ------------------------------------------------------------
        reset <= '0';

        check_blinks('1', '1', '1', 3, "blanc");
        check_blinks('1', '0', '0', 3, "rouge");
        check_blinks('0', '0', '1', 3, "bleu");
        check_blinks('0', '1', '0', 3, "vert");
        check_blinks('1', '0', '0', 1, "rouge apres bouclage");

        ------------------------------------------------------------
        -- Scenario 3 : restart synchrone depuis la phase bleue ON
        ------------------------------------------------------------
        wait until led_r = '0' and led_g = '0' and led_b = '1';
        wait for hp / 2;
        restart <= '1';

        wait until rising_edge(clk);
        wait for obs_delay;

        assert led_r = '1' and led_g = '1' and led_b = '1'
            report "ERREUR : restart doit ramener la couleur a blanc"
            severity error;

        -- Attendre la fin de la phase ON avant de relacher restart.
        wait until led_r = '0' and led_g = '0' and led_b = '0';
        restart <= '0';

        check_blinks('1', '1', '1', 3, "blanc apres restart");

        ------------------------------------------------------------
        -- Scenario 4 : reset asynchrone pendant une phase rouge ON
        ------------------------------------------------------------
        wait until led_r = '1' and led_g = '0' and led_b = '0';
        wait for hp / 2;
        reset <= '1';
        wait for obs_delay;

        assert led_r = '0' and led_g = '0' and led_b = '0'
            report "ERREUR : reset doit eteindre immediatement les LED"
            severity error;

        report "Fin du testbench tb_top_fsm" severity note;
        wait;

    end process;

end architecture behavioral;
