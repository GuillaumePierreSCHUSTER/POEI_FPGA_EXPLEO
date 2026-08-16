library ieee;
use ieee.std_logic_1164.all;

entity tb_counter_unit is
end tb_counter_unit;


architecture behavioral of tb_counter_unit is

    signal clk         : std_logic := '0';
    signal resetn      : std_logic := '0';
    signal end_counter : std_logic;

    -- Horloge 100 MHz
    constant hp        : time := 5 ns;
    constant period    : time := 2 * hp;
    constant obs_delay : time := 1 ns;

    -- Valeur reduite pour accelerer la simulation
    constant C_COUNT_MAX_SIM : positive := 4;


    component counter_unit
        generic (
            G_COUNT_MAX : positive := 200_000_000
        );
        port (
            clk         : in  std_logic;
            resetn      : in  std_logic;
            end_counter : out std_logic
        );
    end component;


begin

    -- Unit Under Test
    uut : counter_unit
        generic map (
            G_COUNT_MAX => C_COUNT_MAX_SIM
        )
        port map (
            clk         => clk,
            resetn      => resetn,
            end_counter => end_counter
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

        -- Scenario 1 : reset actif
        resetn <= '0';
        wait for 2 * period + obs_delay;

        assert end_counter = '0'
            report "ERREUR : end_counter doit etre a 0 pendant le reset"
            severity error;


        -- Scenario 2 : comptage avant la valeur limite
        resetn <= '1';

        for i in 1 to C_COUNT_MAX_SIM - 1 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_counter = '0'
            report "ERREUR : end_counter passe a 1 trop tot"
            severity error;


        -- Scenario 3 : fin de comptage
        wait until rising_edge(clk);
        wait for obs_delay;

        assert end_counter = '1'
            report "ERREUR : end_counter doit passer a 1 en fin de comptage"
            severity error;


        -- Scenario 4 : end_counter reste actif pendant un cycle d'horloge
        wait for period - 2 * obs_delay;

        assert end_counter = '1'
            report "ERREUR : l'impulsion end_counter est trop courte"
            severity error;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert end_counter = '0'
            report "ERREUR : end_counter doit revenir a 0 apres un cycle"
            severity error;


        -- Scenario 5 : reset asynchrone pendant le comptage
        wait until rising_edge(clk);
        wait for hp / 2;

        resetn <= '0';
        wait for obs_delay;

        assert end_counter = '0'
            report "ERREUR : end_counter doit etre remis a 0 par resetn"
            severity error;

        -- Relache du reset entre deux fronts d'horloge
        wait for hp / 2;
        resetn <= '1';


        -- Scenario 6 : le comptage repart de zero apres reset
        for i in 1 to C_COUNT_MAX_SIM - 1 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_counter = '0'
            report "ERREUR : le compteur n'a pas redemarre correctement apres reset"
            severity error;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert end_counter = '1'
            report "ERREUR : end_counter doit repasser a 1 apres un comptage complet"
            severity error;


        report "Fin du testbench tb_counter_unit" severity note;

        assert false
            report "Simulation terminee"
            severity warning;

        wait;

    end process;

end behavioral;
