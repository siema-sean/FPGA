----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.12.2026 19:00:24
-- Design Name: 
-- Module Name: debounce_buttons - Behavioral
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

-- sourced from https://github.com/nandland/nandland/blob/master/Debounce/VHDL/source/Debounce_Single_Input.vhd

entity debounce_buttons is
    generic (
        DEBOUNCE_LIMIT : integer := 250000);
    Port (
        clk : in std_logic;
        btn_in : in std_logic;
        
        btn_out : out std_logic := '0'
    );
end debounce_buttons;

architecture Behavioral of debounce_buttons is
    
    signal debounce_count : integer range 0 to DEBOUNCE_LIMIT := 0;
    signal btn_state : std_logic;
    
begin

    process(clk)
    begin
        if rising_edge(clk) then
    
            if btn_in /= btn_state then
    
                if debounce_count < DEBOUNCE_LIMIT then
                    debounce_count <= debounce_count + 1;
                else
                    btn_state <= btn_in;
                    debounce_count <= 0;
                end if;
    
            else
                debounce_count <= 0;
            end if;
    
        end if;
    end process;
    
    btn_out <= btn_state;

end Behavioral;
