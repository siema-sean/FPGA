----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 21.12.2026 13:22:56
-- Design Name: 
-- Module Name: uart_tx_tb - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity uart_tx_tb is
end uart_tx_tb;

architecture Behavioral of uart_tx_tb is
    component uart_tx
        generic (
        CLK_FREQ : integer := 100000000;
        BAUD_RATE : integer := 115200
    );
        Port (
        clk : in std_logic;
        rst : in std_logic;
        
        tx_start : in std_logic;
        tx_data : in std_logic_vector(7 downto 0);
        
        tx_out : out std_logic;
        tx_busy : out std_logic
    );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal tx_start : std_logic := '0';
    signal tx_data : std_logic_vector(7 downto 0) := (others => '0');
    signal tx_out : std_logic := '0';
    signal tx_busy : std_logic := '0';
    
begin

    uut : uart_tx 
    generic map (
        CLK_FREQ  => 1000000,
        BAUD_RATE => 100000
    )
    port map (
        clk => clk,
        rst => rst,
        tx_start => tx_start,
        tx_data => tx_data,
        tx_out => tx_out,
        tx_busy => tx_busy
        );
        
    clk <= not clk after 500ns;
    
    process
    begin
    
        rst <= '1';
        wait for 5 ns;
        rst <= '0';
    
        wait until rising_edge(clk);
    
        -- Transmit AA
        tx_data <= x"AA";
        tx_start <= '1';
    
        wait until rising_edge(clk);
        tx_start <= '0';
    
        wait until tx_busy = '1';
        wait until tx_busy = '0';
    
        -- Transmit BB
        tx_data <= x"BB";
        tx_start <= '1';
    
        wait until rising_edge(clk);
        tx_start <= '0';
    
        wait until tx_busy = '1';
        wait until tx_busy = '0';
    
        -- Transmit CC
        tx_data <= x"CC";
        tx_start <= '1';
    
        wait until rising_edge(clk);
        tx_start <= '0';
    
        wait until tx_busy = '1';
        wait until tx_busy = '0';
    
        wait;
    
    end process;

end Behavioral;
