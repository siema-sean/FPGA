----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.12.2026 18:07:32
-- Design Name: 
-- Module Name: delay_control_tb - Behavioral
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

entity delay_control_tb is
end delay_control_tb;

architecture Behavioral of delay_control_tb is

    component delay_control
        Port (
            clk : in std_logic;
            rst : in std_logic;
            switches : in std_logic_vector(2 downto 0);
            btn_up : in std_logic;
            btn_down : in std_logic;

            digit_1 : out std_logic_vector(3 downto 0);
            digit_2 : out std_logic_vector(3 downto 0);
            digit_3 : out std_logic_vector(3 downto 0);
            delay_value : out unsigned(7 downto 0)
        );
    end component;
    
    -- Test signals
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal switches : std_logic_vector(2 downto 0) := "000";
    signal btn_up : std_logic := '0';
    signal btn_down : std_logic := '0';

    signal digit_1 : std_logic_vector(3 downto 0);
    signal digit_2 : std_logic_vector(3 downto 0);
    signal digit_3 : std_logic_vector(3 downto 0);
    signal delay_value : unsigned(7 downto 0);

begin

    uut: delay_control
        port map (
            clk => clk,
            rst => rst,
            switches => switches,
            btn_up => btn_up,
            btn_down => btn_down,
            digit_1 => digit_1,
            digit_2 => digit_2,
            digit_3 => digit_3,
            delay_value => delay_value
        );
        
    clk <= not clk after 5 ns;
    
    process 
    begin
    
        -- Reset
        rst <= '1';
        wait for 20 ns;
        rst <= '0';
        wait for 10 ns;
    
        -- Select digit 1
        switches <= "100";
        wait for 10 ns;
    
        -- Increment digit 1
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Increment digit 1 again (wrap to 0)
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Decrement digit 1 (wrap to 1)
        btn_down <= '1';
        wait for 10 ns;
        btn_down <= '0';
        wait for 20 ns;
        
        -- Select digit 2
        switches <= "010";
        wait for 10 ns;
    
        -- Increment digit 2
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Increment digit 2 again (wrap to 0)
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Decrement digit 2 (wrap to 1)
        btn_down <= '1';
        wait for 10 ns;
        btn_down <= '0';
        wait for 20 ns;
        
        -- Select digit 1
        switches <= "001";
        wait for 10 ns;
    
        -- Increment digit 2
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Increment digit 2 again (wrap to 0)
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Decrement digit 2 (wrap to 1)
        btn_down <= '1';
        wait for 10 ns;
        btn_down <= '0';
        wait for 20 ns;
        
        -- Select invalid digit 
        switches <= "110";
        wait for 10 ns;
    
        -- Increment digit
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Increment digit
        btn_up <= '1';
        wait for 10 ns;
        btn_up <= '0';
        wait for 20 ns;
    
        -- Decrement digit
        btn_down <= '1';
        wait for 10 ns;
        btn_down <= '0';
        wait for 20 ns;

        wait;
    
    end process;
        
        
        
        
end Behavioral;
