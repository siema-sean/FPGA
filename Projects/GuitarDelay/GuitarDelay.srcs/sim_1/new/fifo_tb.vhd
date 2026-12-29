-------------------------------------------------------------------------------
-- File Downloaded from http://www.nandland.com
-------------------------------------------------------------------------------
 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo_tb is
end fifo_tb;

architecture behave of fifo_tb is

    constant c_DEPTH : integer := 4;
    constant c_WIDTH : integer := 8;

    signal r_RESET   : std_logic := '0';
    signal r_CLOCK   : std_logic := '0';
    signal r_WR_EN   : std_logic := '0';
    signal r_WR_DATA : std_logic_vector(c_WIDTH-1 downto 0) := (others => '0');
    signal w_FULL    : std_logic;
    signal r_RD_EN   : std_logic := '0';
    signal w_RD_DATA : std_logic_vector(c_WIDTH-1 downto 0);
    signal w_EMPTY   : std_logic;

begin

    -- FIFO instantiation
    MODULE_FIFO_REGS_NO_FLAGS_INST : entity work.fifo(rtl)
        generic map (
            g_WIDTH => c_WIDTH,
            g_DEPTH => c_DEPTH
        )
        port map (
            i_rst_sync => r_RESET,
            i_clk      => r_CLOCK,
            i_wr_en    => r_WR_EN,
            i_wr_data  => r_WR_DATA,
            o_full     => w_FULL,
            i_rd_en    => r_RD_EN,
            o_rd_data  => w_RD_DATA,
            o_empty    => w_EMPTY
        );

    -- 10 ns clock period (100 MHz)
    r_CLOCK <= not r_CLOCK after 5 ns;

    -- Test process
    p_TEST : process
    begin

        -- Reset FIFO
        r_RESET <= '1';
        wait until rising_edge(r_CLOCK);
        wait until rising_edge(r_CLOCK);
        r_RESET <= '0';

        wait until rising_edge(r_CLOCK);

        -- Write four different bytes
        r_WR_EN <= '1';

        r_WR_DATA <= x"41";
        wait until rising_edge(r_CLOCK);

        r_WR_DATA <= x"42";
        wait until rising_edge(r_CLOCK);

        r_WR_DATA <= x"43";
        wait until rising_edge(r_CLOCK);

        r_WR_DATA <= x"44";
        wait until rising_edge(r_CLOCK);

        -- Stop writing
        r_WR_EN <= '0';

        wait until rising_edge(r_CLOCK);

        -- Read four bytes
        r_RD_EN <= '1';

        wait until rising_edge(r_CLOCK);
        wait until rising_edge(r_CLOCK);
        wait until rising_edge(r_CLOCK);
        wait until rising_edge(r_CLOCK);

        -- Stop reading
        r_RD_EN <= '0';

        wait;

    end process;

end behave;
