----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 13:57:25
-- Design Name: 
-- Module Name: uart_echo_top - Behavioral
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
-- This an echo test to see if the FPGA 
-- can send and recieve information from Python
-- in its most simple implementation
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_echo_top is
    Port (
    
    CLK : in std_logic;
    
    BTNC : in std_logic;
    
    UART_TXD : in std_logic;
    UART_RXD : out std_logic
    
     );
end uart_echo_top;

architecture Behavioral of uart_echo_top is

-- RX Signals
signal data : std_logic_vector(7 downto 0) := (others => '0');
signal valid : std_logic := '0';
signal error : std_logic := '0';

-- TX signals
signal tx_data : std_logic_vector(7 downto 0) := (others => '0');
signal tx_start : std_logic := '0';
signal tx_busy : std_logic := '0';
signal tx_done : std_logic := '0';

-- FIFO signals
signal fifo_full    : std_logic;
signal fifo_empty   : std_logic;
signal fifo_wr_en   : std_logic := '0';
signal fifo_rd_en   : std_logic := '0';
signal fifo_rd_data : std_logic_vector(7 downto 0);

type state_type is (IDLE, SEND, WAIT_DONE);
signal state : state_type := IDLE;

begin

process(CLK)
begin
    if rising_edge(CLK) then

        if BTNC = '1' then
            state       <= IDLE;
            tx_data     <= (others => '0');
            tx_start    <= '0';
            fifo_rd_en  <= '0';

        else

            -- Default values
            tx_start   <= '0';
            fifo_rd_en <= '0';

            case state is

                when IDLE =>

                    -- Check whether data is available
                    if fifo_empty = '0' and tx_busy = '0' then

                        -- Retrieve next byte
                        tx_data <= fifo_rd_data;
                        fifo_rd_en <= '1';

                        state <= SEND;

                    end if;

                when SEND =>

                    if tx_busy = '0' then
                        tx_start <= '1';
                        state <= WAIT_DONE;
                    end if;

                when WAIT_DONE =>

                    if tx_done = '1' then
                        state <= IDLE;
                    end if;

            end case;

        end if;
    end if;
end process;

samples_in : entity work.uart_rx
    port map (
        clk => clk,
        rst => BTNC,
        rx_in => UART_TXD,
        rx_data => data,
        rx_valid => valid,
        rx_error => error
    );
    
samples_out : entity work.uart_tx
    port map (
        clk => clk,
        rst => BTNC,
        tx_start => tx_start,
        tx_data => tx_data,
        tx_out => UART_RXD,
        tx_busy => tx_busy,
        tx_done => tx_done
    );
    
fifo_wr_en <= valid and not error and not fifo_full;
    
samples_fifo : entity work.fifo
    generic map (
        g_WIDTH => 8,
        g_DEPTH => 16
    )
    port map (
        i_rst_sync => BTNC,
        i_clk      => CLK,

        i_wr_en    => fifo_wr_en,
        i_wr_data  => data,
        o_full     => fifo_full,

        i_rd_en    => fifo_rd_en,
        o_rd_data  => fifo_rd_data,
        o_empty    => fifo_empty
    );

end Behavioral;
