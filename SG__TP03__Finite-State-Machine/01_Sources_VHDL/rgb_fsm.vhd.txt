library ieee;
use ieee.std_logic_1164.all;

entity rgb_fsm is
    port (
        clk        : in  std_logic;
        resetn     : in  std_logic;
        restart    : in  std_logic;
        end_count3 : in  std_logic;

        color_r    : out std_logic;
        color_g    : out std_logic;
        color_b    : out std_logic
    );
end entity rgb_fsm;

architecture behavioral of rgb_fsm is

    -- Etats de la machine : blanc, rouge, bleu et vert.
    type state_t is (
        state_white,
        state_red,
        state_blue,
        state_green
    );

    signal curr_state : state_t;
    signal next_state : state_t;

begin

    -- Registre d'etat.
    process(clk, resetn)
    begin
        -- Reset general asynchrone : retour a l'etat blanc.
        if resetn = '0' then
            curr_state <= state_white;

        elsif rising_edge(clk) then
            -- restart est synchrone et prioritaire sur la transition normale.
            if restart = '1' then
                curr_state <= state_white;
            else
                curr_state <= next_state;
            end if;
        end if;
    end process;

    -- Calcul de l'etat suivant et des sorties couleur.
    process(curr_state, end_count3)
    begin
        -- Valeurs par defaut : maintien de l'etat et sorties eteintes.
        next_state <= curr_state;
        color_r    <= '0';
        color_g    <= '0';
        color_b    <= '0';

        case curr_state is

            when state_white =>
                color_r <= '1';
                color_g <= '1';
                color_b <= '1';

                if end_count3 = '1' then
                    next_state <= state_red;
                end if;

            when state_red =>
                color_r <= '1';

                if end_count3 = '1' then
                    next_state <= state_blue;
                end if;

            when state_blue =>
                color_b <= '1';

                if end_count3 = '1' then
                    next_state <= state_green;
                end if;

            when state_green =>
                color_g <= '1';

                if end_count3 = '1' then
                    next_state <= state_red;
                end if;

        end case;
    end process;

end architecture behavioral;
