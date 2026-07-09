library ieee;
use ieee.std_logic_1164.all;

entity tb_counter_unit is
end tb_counter_unit;


architecture behavioral of tb_counter_unit is

    signal clk      : std_logic := '0';
    signal enable   : std_logic := '0';
    signal restart  : std_logic := '0';
    signal end_flag : std_logic := '0';

    -- Clock definition: 100 MHz
    constant hp        : time := 5 ns;       -- half-period
    constant period    : time := 2 * hp;     -- 10 ns period
    constant obs_delay : time := hp / 5;     -- observation delay after clock edge

    -- Reduced value for simulation
    constant C_COUNT_MAX_SIM : natural := 10;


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

    -- Unit Under Test
    uut : counter_unit
        generic map (
            G_COUNT_MAX => C_COUNT_MAX_SIM
        )
        port map (
            clk      => clk,
            enable   => enable,
            restart  => restart,
            end_flag => end_flag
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

        -- Initial state: counter disabled and reset active
        enable  <= '0';
        restart <= '1';
        wait for 5 * period;

        -- Release restart
        restart <= '0';
        wait for obs_delay;

        -- Enable counter
        enable <= '1';

        -- Wait for one complete counting period
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_flag = '1'
            report "ERROR: end_flag should be 1 when the counter reaches Count_Max"
            severity error;


        -- end_flag must return to 0 after one clock cycle
        wait until rising_edge(clk);
        wait for obs_delay;

        assert end_flag = '0'
            report "ERROR: end_flag should return to 0 after one clock cycle"
            severity error;


        -- Wait a few cycles before restart test
        for i in 1 to 5 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;


        -- Restart during operation
        restart <= '1';

        for i in 1 to 3 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_flag = '0'
            report "ERROR: end_flag should remain 0 during restart"
            severity error;


        -- Release restart
        restart <= '0';
        wait for obs_delay;


        -- Counter restarts from 0
        for i in 1 to C_COUNT_MAX_SIM loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_flag = '1'
            report "ERROR: end_flag should be 1 after restart and a complete counting period"
            severity error;


        -- end_flag must return to 0 after one clock cycle
        wait until rising_edge(clk);
        wait for obs_delay;

        assert end_flag = '0'
            report "ERROR: end_flag should return to 0 after restart counting cycle"
            severity error;


        -- Disable counter
        enable <= '0';

        for i in 1 to 3 loop
            wait until rising_edge(clk);
        end loop;

        wait for obs_delay;

        assert end_flag = '0'
            report "ERROR: end_flag should remain 0 when enable is 0"
            severity error;


        -- End of simulation
        assert false
            report "Simulation end"
            severity warning;

        wait;

    end process;


end behavioral;