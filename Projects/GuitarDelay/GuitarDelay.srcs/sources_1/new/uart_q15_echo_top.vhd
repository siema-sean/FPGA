----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 15:53:15
-- Design Name: 
-- Module Name: uart_q15_echo_top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
-- Made to test the UART logic including the process encoding and decoding q15 numbers
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_q15_echo_top is
    Port (
    
    CLK : in std_logic;
    
    BTNC : in std_logic;
    
    UART_TXD : in std_logic;
    UART_RXD : out std_logic
    
     );
end uart_q15_echo_top;

architecture Behavioral of uart_q15_echo_top is

    -- RX signals
    signal data_in : std_logic_vector(7 downto 0) := (others => '0');
    signal valid : std_logic := '0';
    signal error : std_logic := '0';
    signal valid_clean : std_logic := '0';

    -- Q15 encoder signals
    signal q15_data_in : signed(15 downto 0) := (others => '0');
    signal q15_valid : std_logic := '0';
    signal packet_done : std_logic := '0';

    -- FIFO signals
    signal fifo_full : std_logic;
    signal fifo_empty : std_logic;
    signal fifo_wr_en : std_logic := '0';
    signal fifo_rd_en : std_logic := '0';
    signal fifo_rd_data : std_logic_vector(15 downto 0);

    -- Q15 decoder signals
    signal decoder_q15_in : std_logic_vector(15 downto 0) := (others => '0');
    signal decoder_valid : std_logic := '0';
    signal decoder_busy : std_logic := '0';
    signal decoder_done : std_logic := '0';

    -- TX signals
    signal tx_data : std_logic_vector(7 downto 0) := (others => '0');
    signal tx_start : std_logic := '0';
    signal tx_busy : std_logic := '0';
    signal tx_done : std_logic := '0';

    -- FIFO controller
    type state_type is (IDLE, WAIT_DONE);
    signal state : state_type := IDLE;

begin

samples_in : entity work.uart_rx
    port map (
        clk => CLK,
        rst => BTNC,
        rx_in => UART_TXD,
        rx_data => data_in,
        rx_valid => valid,
        rx_error => error
    );
    
valid_clean <= valid and not error;
    
encode_samples : entity work.uart_q15_rx
    port map (
        clk => CLK,
        rst => BTNC,
        byte_valid => valid_clean,
        byte_in => data_in,
        q15_out => q15_data_in,
        q15_valid => q15_valid,
        packet_done => packet_done
    );
    
fifo_wr_en <= q15_valid and not fifo_full;
    
samples_fifo : entity work.fifo
        generic map (
            g_WIDTH => 16,
            g_DEPTH => 32
        )
        port map (
            i_rst_sync => BTNC,
            i_clk => CLK,

            i_wr_en => fifo_wr_en,
            i_wr_data => std_logic_vector(q15_data_in),
            o_full => fifo_full,

            i_rd_en => fifo_rd_en,
            o_rd_data => fifo_rd_data,
            o_empty => fifo_empty
        );

process(CLK)
begin
    if rising_edge(CLK) then

        if BTNC = '1' then
            state <= IDLE;
            fifo_rd_en <= '0';
            decoder_valid <= '0';
            decoder_q15_in <= (others => '0');

        else

            -- Default pulse signals
            fifo_rd_en <= '0';
            decoder_valid <= '0';

            case state is

                when IDLE =>

                    -- Only send a sample when decoder is ready
                    if fifo_empty = '0' and decoder_busy = '0' then

                        decoder_q15_in <= fifo_rd_data;
                        decoder_valid <= '1';
                        fifo_rd_en <= '1';

                        state <= WAIT_DONE;

                    end if;

                when WAIT_DONE =>

                    -- Wait until both bytes have been transmitted
                    if decoder_done = '1' then
                        state <= IDLE;
                    end if;

            end case;

        end if;
    end if;
end process;

decode_samples : entity work.uart_q15_tx
    port map (
        clk => CLK,
        rst => BTNC,
        q15_in => decoder_q15_in,
        q15_valid => decoder_valid,
        byte_out => tx_data,
        tx_start => tx_start,
        tx_done => tx_done,
        busy => decoder_busy,
        q15_done => decoder_done
    );
    
samples_out : entity work.uart_tx
    port map (
        clk => CLK,
        rst => BTNC,
        tx_start => tx_start,
        tx_data => tx_data,
        tx_out => UART_RXD,
        tx_busy => tx_busy,
        tx_done => tx_done
    );

end Behavioral;
