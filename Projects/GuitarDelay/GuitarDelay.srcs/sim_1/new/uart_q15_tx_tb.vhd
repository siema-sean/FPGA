----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.12.2026 18:45:45
-- Design Name: 
-- Module Name: uart_q15_tx_tb - Behavioral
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

entity uart_q15_tx_tb is
end uart_q15_tx_tb;

architecture Behavioral of uart_q15_tx_tb is

    component uart_q15_tx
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
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    
    signal q15_in : std_logic_vector(15 downto 0);
    signal q15_valid : std_logic := '0';
    
    signal byte_out : std_logic_vector(7 downto 0) := (others => '0');
    signal tx_start : std_logic := '0';
    
    signal tx_done : std_logic := '0';
    
    signal busy : std_logic := '0';
    signal q15_done : std_logic := '0';
    
    constant CLK_PERIOD : time := 500 ns;

begin

    uut : uart_q15_tx
    port map (
        clk => clk,
        rst => rst, 
        q15_in => q15_in,
        q15_valid => q15_valid,
        byte_out => byte_out,
        tx_start => tx_start,
        tx_done => tx_done,
        busy => busy,
        q15_done => q15_done
    );

    clk <= not clk after CLK_PERIOD/2;
    
    -- Simulate UART transmission completion
    process
    begin
        tx_done <= '0';

        loop
            wait until tx_start = '1';

            -- Simulate one UART byte transmission (100 us)
            wait for 1us;

            tx_done <= '1';
            wait until rising_edge(clk);
            tx_done <= '0';
        end loop;
    end process;
    
    process 
    procedure send_q15 (
        constant data : in std_logic_vector(15 downto 0)
        ) is
        begin
            wait until falling_edge(clk);

            q15_in <= data;
            q15_valid <= '1';

            wait until falling_edge(clk);

            q15_valid <= '0';

            wait until q15_done = '1';
            wait until falling_edge(clk);
            
        end procedure;
    
    begin
    
        rst <= '1';
        wait for 5 * CLK_PERIOD;
        wait until falling_edge(clk);
        rst <= '0';

        wait for 5 * CLK_PERIOD;
        
        send_q15(x"AA00");
        send_q15(x"BB11");
        send_q15(x"CC22");
        
        wait;
    
    end process;
    

end Behavioral;
