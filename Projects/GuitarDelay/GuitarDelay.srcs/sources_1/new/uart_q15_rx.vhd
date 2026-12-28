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
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity uart_q15_rx is
    Port (
    clk : in std_logic;
    rst : in std_logic;
    
    byte_valid : in std_logic;
    byte_in : in std_logic_vector(7 downto 0);
    
    q15_out : out signed(15 downto 0);
    q15_valid : out std_logic
     );
end uart_q15_rx;

architecture Behavioral of uart_q15_rx is

    signal high_byte : std_logic_vector(7 downto 0) := (others => '0');
    signal low_byte : std_logic_vector(7 downto 0) := (others => '0');

    type state_type is (WAIT_HIGH, WAIT_LOW);
    signal state : state_type := WAIT_HIGH;
    
begin

    process(clk)
    begin
        if rising_edge(clk) then 
        
            if rst = '1' then 
                state <= WAIT_HIGH;
                high_byte <= (others => '0');
                q15_out <= (others => '0');
                q15_valid <= '0';
            else
            
            q15_valid <= '0';
            
                case state is 
                
                    when WAIT_HIGH =>
                        if byte_valid = '1' then 
                            high_byte <= byte_in;
                            state <= WAIT_LOW;
                        end if;
                            
                    when WAIT_LOW =>
                        if byte_valid = '1' then 
                            q15_out <= signed(high_byte & byte_in);
                            q15_valid <= '1';
                            state <= WAIT_HIGH;
                        end if;
                        
                end case;
            end if;
        end if;
    end process;     

end Behavioral;
