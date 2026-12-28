
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_q15_rx_tb is
end uart_q15_rx_tb;

architecture Behavioral of uart_q15_rx_tb is

    component uart_q15_rx
        generic (
            ALIGNMENT_HIGH_BYTE : std_logic_vector(7 downto 0) := x"FF";
            ALIGNMENT_LOW_BYTE  : std_logic_vector(7 downto 0) := x"AA"
        );
        Port (
            clk         : in std_logic;
            rst         : in std_logic;

            byte_valid : in std_logic;
            byte_in    : in std_logic_vector(7 downto 0);

            q15_out    : out signed(15 downto 0);
            q15_valid  : out std_logic;
            packet_done : out std_logic
        );
    end component;

    signal clk : std_logic := '0';
    signal rst : std_logic := '0';

    signal byte_valid : std_logic := '0';
    signal byte_in : std_logic_vector(7 downto 0) := (others => '0');

    signal q15_out : signed(15 downto 0) := (others => '0');
    signal q15_valid : std_logic := '0';
    signal packet_done : std_logic := '0';

    constant CLK_PERIOD : time := 1 us;

begin

    -- DUT
    uut : uart_q15_rx
        port map (
            clk => clk,
            rst => rst,
            byte_valid => byte_valid,
            byte_in => byte_in,
            q15_out => q15_out,
            q15_valid => q15_valid,
            packet_done => packet_done
        );

    -- Clock generation
    clk <= not clk after CLK_PERIOD/2;


    -- Stimulus
    process

        -- Procedure to transmit one byte
        procedure send_byte (
            constant data : in std_logic_vector(7 downto 0)
        ) is
        begin
            wait until falling_edge(clk);

            byte_in <= data;
            byte_valid <= '1';

            wait until falling_edge(clk);

            byte_valid <= '0';

            -- Allow time between bytes
            wait for 5 * CLK_PERIOD;
        end procedure;

    begin

        -- Reset
        rst <= '1';

        wait for 5 * CLK_PERIOD;

        wait until falling_edge(clk);
        rst <= '0';

        wait for 5 * CLK_PERIOD;


        -- HEADER
        send_byte(x"FF");
        send_byte(x"AA");


        -- SAMPLE COUNT = 3
        send_byte(x"00");
        send_byte(x"03");


        -- SAMPLE 1 = 0x6000
        send_byte(x"60");
        send_byte(x"00");


        -- SAMPLE 2 = 0x2000
        send_byte(x"20");
        send_byte(x"00");


        -- SAMPLE 3 = 0xE000
        send_byte(x"E0");
        send_byte(x"00");


        wait;
    end process;

end Behavioral;
