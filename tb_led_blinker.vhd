library ieee;
use ieee.std_logic_1164.all;

entity tb_led_blinker is
end tb_led_blinker;


architecture behavioral of tb_led_blinker is

    signal clk     : std_logic := '0';
    signal enable  : std_logic := '0';
    signal restart : std_logic := '0';
    signal led     : std_logic := '0';

    -- Clock definition: 100 MHz
    constant hp        : time := 5 ns;       -- half-period
    constant period    : time := 2 * hp;     -- 10 ns period
    constant obs_delay : time := hp / 5;     -- observation delay after clock edge

    -- Reduced value for simulation
    constant C_COUNT_MAX_SIM : natural := 10;


    component led_blinker
        generic (
            G_COUNT_MAX : natural := 200_000_000
        );
        port (
            clk     : in  std_logic;
            enable  : in  std_logic;
            restart : in  std_logic;
            led     : out std_logic
        );
    end component;


begin

    -- Unit Under Test
    uut : led_blinker
        generic map (
            G_COUNT_MAX => C_COUNT_MAX_SIM
        )
        port map (
            clk     => clk,
            enable  => enable,
            restart => restart,
            led     => led
        );


    -- Clock generation
    process
    begin
        wait for hp;
        clk <= not clk;
    end process;


    -- Test sequence
    process
    begin

        -- Initial state: design disabled and restart active
        enable  <= '0';
        restart <= '1';
        wait for 5 * period;

        -- Release restart
        restart <= '0';
        wait for obs_delay;

        -- Enable design
        enable <= '1';


        -- First counting period: LED must toggle from 0 to 1
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        -- One extra clock cycle is required because led_reg toggles
        -- after end_flag has been generated
        wait until rising_edge(clk);
        wait for obs_delay;

        assert led = '1'
            report "ERROR: led should be ON after the first counting period"
            severity error;


        -- Second counting period: LED must toggle from 1 to 0
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert led = '0'
            report "ERROR: led should be OFF after the second counting period"
            severity error;


        -- Third counting period: LED must toggle from 0 to 1 again
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert led = '1'
            report "ERROR: led should be ON after the third counting period"
            severity error;


        -- Restart test: LED must be forced to 0
        restart <= '1';

        for i in 1 to 3 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert led = '0'
            report "ERROR: led should be OFF during restart"
            severity error;


        -- Release restart
        restart <= '0';
        wait for obs_delay;


        -- After restart, LED must toggle from 0 to 1 after one counting period
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        wait until rising_edge(clk);
        wait for obs_delay;

        assert led = '1'
            report "ERROR: led should be ON after restart and one counting period"
            severity error;


        -- Disable design: LED must keep its current state
        enable <= '0';

        for i in 1 to 5 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert led = '1'
            report "ERROR: led should keep its state when enable is 0"
            severity error;


        -- End of simulation
        assert false
            report "Simulation end"
            severity warning;

        wait;

    end process;


end behavioral;