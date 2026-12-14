----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.12.2026 19:22:13
-- Design Name: 
-- Module Name: debounce_buttons_tb - Behavioral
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

entity debounce_buttons_tb is
--  Port ( );
end debounce_buttons_tb;

architecture Behavioral of debounce_buttons_tb is

    signal clk : std_logic := '0';
    signal btn_in : std_logic := '0';
    signal btn_out : std_logic;
    
    constant CLK_PERIOD : time := 10 ns;
begin

    DUT : entity work.debounce_buttons
        generic map (
            DEBOUNCE_LIMIT => 5
        )
        port map (
            clk     => clk,
            btn_in  => btn_in,
            btn_out => btn_out
        );
        
    -- Clock generation
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimulus
    stim_process : process
    begin

        -- Initial state
        btn_in <= '0';
        wait for 100 ns;

        -- Short button press (should be ignored)
        btn_in <= '1';
        wait for 20 ns;

        btn_in <= '0';
        wait for 100 ns;

        -- Sustained button press (should register)
        btn_in <= '1';
        wait for 100 ns;

        -- Sustained button release (should register)
        btn_in <= '0';
        wait for 100 ns;

        wait;
    end process;

end Behavioral;
