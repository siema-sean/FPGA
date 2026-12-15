----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.12.2026 17:22:24
-- Design Name: 
-- Module Name: delay_control - Behavioral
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

entity delay_control is
    Port (
    clk : in std_logic;
    rst : in std_logic;
    switches : in std_logic_vector(2 downto 0);
    btn_up : in std_logic;
    btn_down : in std_logic;
    
    digit_1 : out std_logic_vector(3 downto 0);
    digit_2 : out std_logic_vector(3 downto 0);
    digit_3 : out std_logic_vector(3 downto 0);
    delay_value : out unsigned(7 downto 0)
    );
end delay_control;

architecture Behavioral of delay_control is

    signal sel : std_logic_vector(1 downto 0) := "00";
    signal digit_1_reg : unsigned(3 downto 0) := "0000";
    signal digit_2_reg : unsigned(3 downto 0) := "0000";
    signal digit_3_reg : unsigned(3 downto 0) := "0000";
    
    signal btn_up_rising_edge : std_logic := '0';
    signal btn_down_rising_edge : std_logic := '0';
    
    signal btn_up_prev    : std_logic := '0';
    signal btn_down_prev  : std_logic := '0';

procedure update_digit(
    signal digit : inout unsigned(3 downto 0);
    constant max_value : in integer;
    constant up : in std_logic;
    constant down : in std_logic
) is
begin
    if up = '1' then
        if digit = max_value then
            digit <= "0000";
        else
            digit <= digit + 1;
        end if;

    elsif down = '1' then
        if digit = 0 then
            digit <= to_unsigned(max_value, 4);
        else
            digit <= digit - 1;
        end if;
    end if;
end procedure;

procedure btn_rising_edge(
    btn : in std_logic;
    signal btn_prev : inout std_logic;
    signal btn_rising_edge : out std_logic
) is 
begin

    btn_prev <= btn;

    if btn = '1' and btn_prev = '0' then
        btn_rising_edge <= '1';
    else
        btn_rising_edge <= '0';
    end if;
end procedure;

begin

-- Select which digit is being changed --
process(switches)
begin
    case switches is 
        when "100" =>
            sel <= "11";
        when "010" =>
            sel <= "10";
        when "001" =>
            sel <= "01";
        when others =>
            sel <= "00";
    end case;
end process;

-- Increment the digit on button press --
process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then
            digit_1_reg <= "0000";
            digit_2_reg <= "0000";
            digit_3_reg <= "0000";

        else
            btn_rising_edge(btn_up, btn_up_prev, btn_up_rising_edge);
            btn_rising_edge(btn_down, btn_down_prev, btn_down_rising_edge);
            
            case sel is

                when "11" =>
                    update_digit(digit_1_reg, 1, btn_up_rising_edge, btn_down_rising_edge);

                when "10" =>
                    update_digit(digit_2_reg, 9, btn_up_rising_edge, btn_down_rising_edge);

                when "01" =>
                    update_digit(digit_3_reg, 9, btn_up_rising_edge, btn_down_rising_edge);

                when others =>
                    null;
            end case;
        end if;
    end if;
end process;

    digit_1 <= std_logic_vector(digit_1_reg);
    digit_2 <= std_logic_vector(digit_2_reg);
    digit_3 <= std_logic_vector(digit_3_reg);
    delay_value <= to_unsigned(
        to_integer(digit_1_reg) * 100 +
        to_integer(digit_2_reg) * 10 +
        to_integer(digit_3_reg),
        8
    );

end Behavioral;
