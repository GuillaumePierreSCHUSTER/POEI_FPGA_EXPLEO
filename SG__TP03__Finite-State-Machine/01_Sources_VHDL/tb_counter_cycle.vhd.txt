library ieee;
use ieee.std_logic_1164.all;

entity tb_counter_cycle is
end tb_counter_cycle;


architecture behavioral of tb_counter_cycle is

    signal clk       : std_logic := '0';
    signal resetn    : std_logic := '0';
    signal cpt_raz   : std_logic := '0';
    signal cpt_hold  : std_logic := '0';
    signal cpt_count : std_logic := '0';

    signal nb_cycle  : std_logic_vector(1 downto 0);
    signal led_drive : std_logic;

    -- Horloge 100 MHz
    constant hp        : time := 5 ns;
    constant period    : time := 2 * hp;
    constant obs_delay : time := 1 ns;

    -- Valeur reduite pour accelerer la simulation
    constant C_COUNT_MAX_SIM : positive := 4;


    component counter_cycle
        generic (
            G_COUNT_MAX : positive := 200_000_000
        );
        port (
            clk       : in  std_logic;
            resetn    : in  std_logic;
            cpt_raz   : in  std_logic;
            cpt_hold  : in  std_logic;
            cpt_count : in  std_logic;
            nb_cycle  : out std_logic_vector(1 downto 0);
            led_drive : out std_logic
        );
    end component;


begin

    -- Unit Under Test
    uut : counter_cycle
        generic map (
            G_COUNT_MAX => C_COUNT_MAX_SIM
        )
        port map (
            clk       => clk,
            resetn    => resetn,
            cpt_raz   => cpt_raz,
            cpt_hold  => cpt_hold,
            cpt_count => cpt_count,
            nb_cycle  => nb_cycle,
            led_drive => led_drive
        );


    -- Horloge
    process
    begin
        wait for hp;
        clk <= not clk;
    end process;


    -- Sequence de test
    process
    begin

        -- Scenario 1 : reset general
        resetn    <= '0';
        cpt_raz   <= '0';
        cpt_hold  <= '0';
        cpt_count <= '0';

        wait for 2 * period + obs_delay;

        assert nb_cycle = "00" and led_drive = '0'
            report "ERREUR : resetn doit remettre nb_cycle et led_drive a 0"
            severity error;


        -- Scenario 2 : led_drive alterne meme si le comptage est desactive
        resetn <= '1';

        wait until led_drive = '1';
        wait for obs_delay;

        assert nb_cycle = "00"
            report "ERREUR : nb_cycle ne doit pas compter si cpt_count = 0"
            severity error;

        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "00"
            report "ERREUR : nb_cycle doit rester a 0 si cpt_count = 0"
            severity error;


        -- Scenario 3 : comptage des clignotements complets
        cpt_count <= '1';

        -- Premier clignotement : ON puis OFF
        wait until led_drive = '1';
        wait for obs_delay;

        assert nb_cycle = "00"
            report "ERREUR : nb_cycle ne doit pas incrementer au debut de la phase ON"
            severity error;

        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "01"
            report "ERREUR : nb_cycle doit valoir 1 apres un clignotement complet"
            severity error;

        -- Deuxieme clignotement
        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "10"
            report "ERREUR : nb_cycle doit valoir 2 apres deux clignotements"
            severity error;

        -- Troisieme clignotement
        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "11"
            report "ERREUR : nb_cycle doit valoir 3 apres trois clignotements"
            severity error;


        -- Scenario 4 : maintien du compteur
        cpt_hold <= '1';

        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "11"
            report "ERREUR : cpt_hold doit maintenir nb_cycle a 3"
            severity error;


        -- Scenario 5 : cpt_raz est synchrone et prioritaire sur cpt_hold
        cpt_raz <= '1';

        -- Avant le prochain front montant, la valeur doit etre conservee
        wait for hp - obs_delay;

        assert nb_cycle = "11"
            report "ERREUR : cpt_raz ne doit pas modifier nb_cycle avant le front d'horloge"
            severity error;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert nb_cycle = "00"
            report "ERREUR : cpt_raz doit remettre nb_cycle a 0"
            severity error;

        -- cpt_hold reste actif apres la remise a zero
        cpt_raz <= '0';

        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "00"
            report "ERREUR : cpt_hold doit rester prioritaire sur cpt_count"
            severity error;


        -- Scenario 6 : reprise du comptage apres hold
        cpt_hold <= '0';

        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "01"
            report "ERREUR : le comptage doit reprendre apres cpt_hold"
            severity error;


        -- Scenario 7 : arret du comptage avec cpt_count = 0
        cpt_count <= '0';

        wait until led_drive = '1';
        wait until led_drive = '0';
        wait for obs_delay;

        assert nb_cycle = "01"
            report "ERREUR : nb_cycle doit etre maintenu si cpt_count = 0"
            severity error;


        -- Scenario 8 : resetn asynchrone pendant une phase ON
        wait until led_drive = '1';
        wait for hp / 2;

        resetn <= '0';
        wait for obs_delay;

        assert nb_cycle = "00" and led_drive = '0'
            report "ERREUR : resetn doit remettre immediatement nb_cycle et led_drive a 0"
            severity error;


        report "Fin du testbench tb_counter_cycle" severity note;

        assert false
            report "Simulation terminee"
            severity warning;

        wait;

    end process;

end behavioral;
