----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.12.2026 15:29:58
-- Design Name: 
-- Module Name: uart_q15_rx - Behavioral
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
-- The UART reciver protocol is as follows:

-- 1. Send two alignment bytes

-- 2. Send two bytes denoting the number of bytes expected to be recieved

-- 3. Send data bytes
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_q15_rx is
    generic (
        ALIGNMENT_HIGH_BYTE : std_logic_vector(7 downto 0) := x"FF";
        ALIGNMENT_LOW_BYTE : std_logic_vector(7 downto 0) := x"AA"
    );
    Port (
    clk : in std_logic;
    rst : in std_logic;
    
    byte_valid : in std_logic;
    byte_in : in std_logic_vector(7 downto 0);
    
    q15_out : out signed(15 downto 0);
    q15_valid : out std_logic;
    packet_done : out std_logic
    );
end uart_q15_rx;

architecture Behavioral of uart_q15_rx is

    signal high_byte : std_logic_vector(7 downto 0) := (others => '0');
    signal count_high : unsigned(7 downto 0) := (others => '0');
    
    signal remaining_samples : unsigned(15 downto 0) := (others => '0');

    type state_type is (
        WAIT_HEADER_1,
        WAIT_HEADER_2,
        WAIT_COUNT_HIGH,
        WAIT_COUNT_LOW,
        WAIT_HIGH, 
        WAIT_LOW
    );
    
    signal state : state_type := WAIT_HEADER_1;
    
begin

    process(clk)
    begin
        if rising_edge(clk) then

            if rst = '1' then
                state <= WAIT_HEADER_1;

                high_byte <= (others => '0');
                count_high <= (others => '0');
                remaining_samples <= (others => '0');

                q15_out <= (others => '0');
                q15_valid <= '0';
                packet_done <= '0';

            else

                q15_valid <= '0';
                packet_done <= '0';

                if byte_valid = '1' then

                    case state is

                        when WAIT_HEADER_1 =>
                            if byte_in = ALIGNMENT_HIGH_BYTE then
                                state <= WAIT_HEADER_2;
                            end if;

                        when WAIT_HEADER_2 =>
                            if byte_in = ALIGNMENT_LOW_BYTE then
                                state <= WAIT_COUNT_HIGH;
                            elsif byte_in = ALIGNMENT_HIGH_BYTE then
                                -- Possible repeated first header byte
                                state <= WAIT_HEADER_2;
                            else
                                state <= WAIT_HEADER_1;
                            end if;

                        when WAIT_COUNT_HIGH =>
                            count_high <= unsigned(byte_in);
                            state <= WAIT_COUNT_LOW;

                        when WAIT_COUNT_LOW =>
                            remaining_samples <=
                                unsigned(count_high & unsigned(byte_in));

                            if (count_high & unsigned(byte_in)) = 0 then
                                packet_done <= '1';
                                state <= WAIT_HEADER_1;
                            else
                                state <= WAIT_HIGH;
                            end if;

                        when WAIT_HIGH =>
                            high_byte <= byte_in;
                            state <= WAIT_LOW;

                        when WAIT_LOW =>
                            q15_out <= signed(high_byte & byte_in);
                            q15_valid <= '1';

                            if remaining_samples = 1 then
                                remaining_samples <= (others => '0');
                                packet_done <= '1';
                                state <= WAIT_HEADER_1;
                            else
                                remaining_samples <=
                                    remaining_samples - 1;

                                state <= WAIT_HIGH;
                            end if;

                    end case;

                end if;
            end if;
        end if;
    end process;

end Behavioral;
