----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.12.2026 12:01:16
-- Design Name: 
-- Module Name: seven_segment_display - Behavioral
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
entity seven_segment_display is
    Port (
        binary_in : in STD_LOGIC_VECTOR (3 downto 0);
        segments : out STD_LOGIC_VECTOR (7 downto 0)
        );
end seven_segment_display;

architecture Behavioral of seven_segment_display is

begin
    process(binary_in)
    begin
        case binary_in is

            when "0000" => segments <= "11000000"; -- 0
            when "0001" => segments <= "11111001"; -- 1
            when "0010" => segments <= "10100100"; -- 2
            when "0011" => segments <= "10110000"; -- 3
            when "0100" => segments <= "10011001"; -- 4
            when "0101" => segments <= "10010010"; -- 5
            when "0110" => segments <= "10000010"; -- 6
            when "0111" => segments <= "11111000"; -- 7
            when "1000" => segments <= "10000000"; -- 8
            when "1001" => segments <= "10010000"; -- 9
            when "1010" => segments <= "10001000"; -- A
            when "1011" => segments <= "10000011"; -- b
            when "1100" => segments <= "11000110"; -- C
            when "1101" => segments <= "10100001"; -- d
            when "1110" => segments <= "10000110"; -- E
            when "1111" => segments <= "10001110"; -- F

            when others => segments <= "11111111";

        end case;
    end process;

end Behavioral;
