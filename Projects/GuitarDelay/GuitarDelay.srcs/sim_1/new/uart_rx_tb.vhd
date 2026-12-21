----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 21.12.2026 16:26:12
-- Design Name: 
-- Module Name: uart_rx_tb - Behavioral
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

entity uart_rx_tb is
end uart_rx_tb;

architecture Behavioral of uart_rx_tb is
    component uart_rx
    generic (
        CLK_FREQ : integer := 100000000;
        BAUD_RATE : integer := 115200
    );
    Port ( 
        clk : in std_logic;
        rst : in std_logic;
        
        rx_in : in std_logic;
        
        rx_data : out std_logic_vector(7 downto 0);
        rx_valid : out std_logic;
        rx_error : out std_logic
    );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    
    signal rx_in : std_logic := '0';
    signal rx_data : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_valid : std_logic := '0';
    signal rx_error : std_logic := '0';
    
procedure uart_send (
    signal rx : out std_logic;
    constant data : in std_logic_vector(7 downto 0)
) is
begin
    -- Start bit
    rx <= '0';
    wait for 10 us;

    -- Data bits
    for i in 0 to 7 loop
        rx <= data(i);
        wait for 10 us;
    end loop;

    -- Stop bit
    rx <= '1';
    wait for 10 us;
end procedure;
    
begin

    uut : uart_rx
    generic map (
        CLK_FREQ  => 1000000,
        BAUD_RATE => 100000
    )
    port map (
        clk => clk,
        rst => rst,
        rx_in => rx_in,
        rx_data => rx_data,
        rx_valid => rx_valid,
        rx_error => rx_error
        );
        
    clk <= not clk after 500ns;
    
    process
        variable tx_byte1 : std_logic_vector(7 downto 0) := x"AA";
        variable tx_byte2 : std_logic_vector(7 downto 0) := x"BB";
    begin
        -- Idle
        rx_in <= '1';
    
        -- Reset
        rst <= '1';
        wait for 5 us;
        rst <= '0';
    
        uart_send(rx_in, x"AA");
        wait for 20 us;
        
        uart_send(rx_in, x"55");
        wait for 20 us;
        
        uart_send(rx_in, x"FF");
        wait for 20 us;
        
        uart_send(rx_in, x"00");
        wait for 20 us;
    
        wait;
    end process;
        
        

end Behavioral;
