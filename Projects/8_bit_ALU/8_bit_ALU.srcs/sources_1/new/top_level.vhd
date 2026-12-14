----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.12.2026 12:19:49
-- Design Name: 
-- Module Name: top_level - Behavioral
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
entity top_level is
    Port (
        CLK : in STD_LOGIC;
        SW : in STD_LOGIC_VECTOR (7 downto 0);

        SSEG_CA : out STD_LOGIC_VECTOR (7 downto 0);
        SSEG_AN : out STD_LOGIC_VECTOR (7 downto 0)
    );
    
end top_level;

architecture Behavioral of top_level is

    signal number_a : STD_LOGIC_VECTOR(3 downto 0);
    signal number_b : STD_LOGIC_VECTOR(3 downto 0);
    
    signal segments_a : STD_LOGIC_VECTOR(7 downto 0);
    signal segments_b : STD_LOGIC_VECTOR(7 downto 0);
    
    signal clk_div : unsigned(16 downto 0) := (others => '0');
    signal digit_select : std_logic := '0';
    
    signal sum : STD_LOGIC_VECTOR(4 downto 0);



begin

    -- Clock Divider --
    process(CLK)
    begin
        if rising_edge(CLK) then
            if clk_div = 99999 then
                clk_div <= (others => '0');
                digit_select <= not digit_select;
            else
                clk_div <= clk_div + 1;
            end if;
        end if;
    end process;

    -- Display --
    number_a <= SW(3 downto 0);
    number_b <= SW(7 downto 4);

    U1: entity work.seven_segment_display
        port map (
            binary_in => number_a,
            segments => segments_a
        );
        
    U2: entity work.seven_segment_display
        port map (
            binary_in => number_b,
            segments => segments_b
        );
    
    -- Mux --
    process(digit_select, segments_a, segments_b)
    begin
        if digit_select = '0' then
            SSEG_CA <= segments_a;
            SSEG_AN <= "11110111";
        else
            SSEG_CA <= segments_b;
            SSEG_AN <= "01111111";
        end if;
    end process;

end Behavioral;
