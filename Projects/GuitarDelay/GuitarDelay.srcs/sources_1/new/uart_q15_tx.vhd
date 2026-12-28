----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.12.2026 17:04:37
-- Design Name: 
-- Module Name: uart_q15_tx - Behavioral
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
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_q15_tx is
    Port (
        clk : in std_logic;
        rst : in std_logic;

        q15_in : in std_logic_vector(15 downto 0);
        q15_valid : in std_logic;

        byte_out : out std_logic_vector(7 downto 0);
        tx_start : out std_logic;

        tx_done : in std_logic;

        busy : out std_logic;
        q15_done : out std_logic
    );
end uart_q15_tx;

architecture Behavioral of uart_q15_tx is

    type state_type is (
        IDLE,
        SEND_HIGH,
        WAIT_HIGH,
        SEND_LOW,
        WAIT_LOW
    );

    signal state : state_type := IDLE;

    signal q15_reg : std_logic_vector(15 downto 0) := (others => '0');
    signal byte_reg : std_logic_vector(7 downto 0) := (others => '0');

    signal tx_start_reg : std_logic := '0';
    signal q15_done_reg : std_logic := '0';

begin

    byte_out <= byte_reg;
    tx_start <= tx_start_reg;

    busy <= '0' when state = IDLE else '1';
    q15_done <= q15_done_reg;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then

                state <= IDLE;
                q15_reg <= (others => '0');
                byte_reg <= (others => '0');
                tx_start_reg <= '0';
                q15_done_reg <= '0';

            else

                -- Default outputs: pulses last one clock cycle
                tx_start_reg <= '0';
                q15_done_reg <= '0';

                case state is

                    when IDLE =>
                        if q15_valid = '1' then
                            q15_reg <= q15_in;
                            byte_reg <= q15_in(15 downto 8);
                            state <= SEND_HIGH;
                        end if;

                    when SEND_HIGH =>
                        tx_start_reg <= '1';
                        state <= WAIT_HIGH;

                    when WAIT_HIGH =>
                        if tx_done = '1' then
                            byte_reg <= q15_reg(7 downto 0);
                            state <= SEND_LOW;
                        end if;

                    when SEND_LOW =>
                        tx_start_reg <= '1';
                        state <= WAIT_LOW;

                    when WAIT_LOW =>
                        if tx_done = '1' then
                            q15_done_reg <= '1';
                            state <= IDLE;
                        end if;

                end case;
            end if;
        end if;
    end process;

end Behavioral;
