----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 31.12.2026 14:13:19
-- Design Name: 
-- Module Name: fir_polyphase_tb - Behavioral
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

-- Tests the impulse response of the filter, 
-- producing one phase of filter coeffs

-- Tests the step response of the filter,
-- produces DC at roughly 2,100,000 ns

----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity fir_polyphase_tb is
end fir_polyphase_tb;

architecture Behavioral of fir_polyphase_tb is

    constant COEFF_WIDTH : natural := 16;
    constant COEFF_COUNT : natural := 200;
    constant PHASES : natural := 4;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal data_in : signed(15 downto 0);
    signal data_in_valid : std_logic := '0';
    
    signal data_out : signed(15 downto 0);
    signal data_out_valid : std_logic := '0';
    

begin

    UUT : entity work.fir_polyphase(rtl)
        generic map ( 
            COEFF_WIDTH => COEFF_WIDTH,
            COEFF_COUNT => COEFF_COUNT,
            PHASES => PHASES
        )
        Port map(
        clk => clk,
        rst => rst,
      
        data_in => data_in,
        data_in_valid => data_in_valid, 
        
        data_out => data_out,
        data_out_valid => data_out_valid
        );
        
        clk <= not clk after 5ns;
        
--        IMPULSE_RESPONSE : process
--        begin
--            rst <= '1';
--            wait until rising_edge(clk);
--            wait until rising_edge(clk);
--            rst <= '0';
            
--            data_in_valid <= '1';
--            data_in <= x"7FFF";
--            wait until falling_edge(clk);
            
--            data_in_valid <= '0';
            
--            for i in 0 to COEFF_COUNT - 1 loop
--                data_in_valid <= '1';
--                wait until rising_edge(clk);
--                data_in <= x"0000";
                
--                data_in_valid <= '0';
--            end loop;
        
--            wait;
            
--        end process;
        
        STEP_RESPONSE : process
        begin
            rst <= '1';
            wait until rising_edge(clk);
            wait until rising_edge(clk);
            rst <= '0';
            
            data_in_valid <= '1';
            data_in <= x"7FFF";
            wait until falling_edge(clk);
            
            data_in_valid <= '0';
            
            for i in 0 to COEFF_COUNT - 1 loop
                data_in_valid <= '1';
                wait until rising_edge(clk);
                data_in <= x"7FFF";
                
                data_in_valid <= '0';
            end loop;
        
            wait;
            
        end process;
        
        

end Behavioral;
