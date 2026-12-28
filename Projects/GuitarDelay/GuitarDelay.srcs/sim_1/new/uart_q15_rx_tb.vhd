----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.12.2026 16:05:51
-- Design Name: 
-- Module Name: uart_q15_rx_tb - Behavioral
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

entity uart_q15_rx_tb is
end uart_q15_rx_tb;

architecture Behavioral of uart_q15_rx_tb is
    component uart_q15_rx
    Port (
        clk : in std_logic;
        rst : in std_logic;
        
        byte_valid : in std_logic;
        byte_in : in std_logic_vector(7 downto 0);
        
        q15_out : out signed(15 downto 0);
        q15_valid : out std_logic 
     );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal byte_valid : std_logic := '0';
    signal byte_in : std_logic_vector(7 downto 0) := (others => '0');
    signal q15_out : signed(15 downto 0) := (others => '0');
    signal q15_valid : std_logic := '0';
    
begin

    uut : uart_q15_rx
    port map (
        clk => clk,
        rst => rst,
        byte_valid => byte_valid,
        byte_in => byte_in,
        q15_out => q15_out,
        q15_valid => q15_valid
    );
    
    clk <= not clk after 500ns;
    
    process
    begin
        rst <= '1';
        wait until rising_edge(clk);
        rst <= '0';
        
        -- First byte
        wait until rising_edge(clk);
        byte_valid <= '1';
        byte_in <= x"60";
        
        wait until rising_edge(clk);
        byte_valid <= '0';
        
        wait until rising_edge(clk);
        
        -- Second byte
        byte_valid <= '1';
        byte_in <= x"00";
        
        wait until rising_edge(clk);
        byte_valid <= '0';
        
        wait;
        
    end process;
        

end Behavioral;
