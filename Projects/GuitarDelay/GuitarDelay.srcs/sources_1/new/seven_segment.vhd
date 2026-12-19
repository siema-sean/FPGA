----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 15.12.2026 15:21:11
-- Design Name: 
-- Module Name: seven_segment - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity seven_segment is
    Port (
    clk : in std_logic;
    mode : in std_logic_vector(1 downto 0);
    value : in std_logic_vector(7 downto 0);
    
    digit_ca : out std_logic_vector(7 downto 0);
    digit_an : out std_logic_vector(7 downto 0)
    );
end seven_segment;

architecture Behavioral of seven_segment is

signal clk_count : unsigned(16 downto 0) := (others => '0');
signal clk_enable_1kHz : std_logic := '0';

signal digit_1 : std_logic_vector(3 downto 0);
signal digit_2 : std_logic_vector(3 downto 0);
signal digit_3 : std_logic_vector(3 downto 0);

signal sel : unsigned(2 downto 0) := "000";

procedure binary_to_seven_segment(
    binary : in std_logic_vector(3 downto 0);
    signal segments : out std_logic_vector(7 downto 0)
) is 
begin 
    case binary is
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
        when others => segments <= "11111111"; -- Blank
    end case;
end procedure;

begin
-- divide the clock --
process(clk)
begin
    if rising_edge(clk) then 
        clk_enable_1kHz <= '0';
        if clk_count = 99999 then 
            clk_count <= (others => '0');
            clk_enable_1kHz <= '1';
        else
            clk_count <= clk_count + 1;
        end if;
    end if;
end process;

-- Convert binary value into digits
process(value)
    variable val : integer range 0 to 255;
begin
    val := to_integer(unsigned(value));

    digit_1 <= std_logic_vector(to_unsigned((val / 100) mod 10, 4));
    digit_2 <= std_logic_vector(to_unsigned((val / 10) mod 10, 4));
    digit_3 <= std_logic_vector(to_unsigned(val mod 10, 4));
end process;

-- Mux the display --
process(clk)
begin
    if rising_edge(clk) then 
        if clk_enable_1kHz = '1' then
            if sel = 5 then 
                sel <= "000";
            else 
                sel <= sel + 1;
            end if;
        end if;
    end if;
end process;

-- Display the digits --
process(sel, mode, digit_1, digit_2, digit_3)
begin
    case sel is
    -- name of the effect: delay = 'dLy' --
        when "000" =>
            digit_an <= "01111111";
        case mode is
                
                when "00" =>
                    digit_ca <= "10100001"; -- d
                when "01" =>
                    digit_ca <= "10010000"; -- g
                when "10" =>
                    digit_ca <= "10001110"; -- F
                when others =>
                    digit_ca <= "11111111";
            end case;

        -- Second character
        when "001" =>
            digit_an <= "10111111";

            case mode is
                when "00" =>
                    digit_ca <= "11000111"; -- L
                when "01" =>
                    digit_ca <= "10101011"; -- n
                when "10" =>
                    digit_ca <= "10000011"; -- b
                when others =>
                    digit_ca <= "11111111";
            end case;

        -- Third character
        when "010" =>
            digit_an <= "11011111";

            case mode is
                when "00" =>
                    digit_ca <= "10010001"; -- y
                when others =>
                    digit_ca <= "11111111"; 
            end case;
    
    -- display digits --
    when "011" =>
        digit_an <= "11110111";
        binary_to_seven_segment(digit_1, digit_ca);
        digit_ca(7) <= '0'; -- decimal point
    when "100" =>
        digit_an <= "11111011";
        binary_to_seven_segment(digit_2, digit_ca);
    when "101" =>
        digit_an <= "11111101";
        binary_to_seven_segment(digit_3, digit_ca);
    when others => 
        digit_an <= "11111111";
        digit_ca <= "11111111";
    end case;
end process;

end Behavioral;
