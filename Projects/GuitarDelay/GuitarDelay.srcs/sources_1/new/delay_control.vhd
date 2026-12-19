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
    generic (
        DELAY_MAX_VALUE : integer := 200;
        GAIN_MAX_VALUE : integer := 100;
        FEEDBACK_MAX_VALUE : integer := 100
    );
    Port (
    clk : in std_logic;
    rst : in std_logic;
    switches : in std_logic_vector(2 downto 0);
    btn_up : in std_logic;
    btn_down : in std_logic;
    btn_left : in std_logic;
    btn_right : in std_logic;
    
    display_reg : out std_logic_vector(7 downto 0);
    display_mode : out std_logic_vector(1 downto 0)
    );
end delay_control;

architecture Behavioral of delay_control is

    signal mode_sel : unsigned(1 downto 0) := "00";
    
    signal delay_reg : unsigned(7 downto 0) := x"00"; -- Set delay between 0 - 2s
    signal gain_reg : unsigned(7 downto 0) := x"64"; -- Set delay gain between 0 - 100%
    signal feedback_reg : unsigned(7 downto 0) := x"00"; -- Set delay gain between 0 - 100%
    
    signal adjustment_step : integer range 0 to 100 := 0;
    
    -- Buttons
    signal btn_up_rising_edge : std_logic := '0';
    signal btn_down_rising_edge : std_logic := '0';
    signal btn_left_rising_edge : std_logic := '0';
    signal btn_right_rising_edge : std_logic := '0';
    
    signal btn_up_prev    : std_logic := '0';
    signal btn_down_prev  : std_logic := '0';
    signal btn_left_prev : std_logic := '0';
    signal btn_right_prev : std_logic := '0';

-- Increment or decrement a value --
procedure update_value(
    signal value : inout unsigned;
    constant max_value : in integer;
    constant step : in integer;
    constant up : in std_logic;
    constant down : in std_logic
) is
begin
    if up = '1' then
        if to_integer(value) + step > max_value then
            value <= to_unsigned(max_value, value'length);
        else
            value <= value + step;
        end if;

    elsif down = '1' then
        if to_integer(value) < step then
            value <= (others => '0');
        else
            value <= value - step;
        end if;
    end if;
end procedure;

-- Detect a change in button state --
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

-- Set Incrementation step
process(switches)
begin
    case switches is
        when "100" =>
            adjustment_step <= 100;
        when "010" =>
            adjustment_step <= 10;
        when "001" =>
            adjustment_step <= 1;
        when others =>
            adjustment_step <= 0;
    end case;
end process;

-- Select operating mode --
process(clk)
begin
    if rising_edge(clk) then
        if rst = '1' then
            mode_sel <= "00";
        elsif btn_left_rising_edge = '1' then
            if mode_sel = "00" then
                mode_sel <= "10";
            else
                mode_sel <= mode_sel - 1;
            end if;

        elsif btn_right_rising_edge = '1' then
            if mode_sel = "10" then
                mode_sel <= "00";
            else
                mode_sel <= mode_sel + 1;
            end if;
        end if;
    end if;
end process;

-- Detect Button changes
process(clk)
begin
    if rising_edge(clk) then
        if rst = '1' then
            btn_up_prev <= '0';
            btn_down_prev <= '0';
            btn_left_prev <= '0';
            btn_right_prev <= '0';

            btn_up_rising_edge <= '0';
            btn_down_rising_edge <= '0';
            btn_left_rising_edge <= '0';
            btn_right_rising_edge <= '0';

        else
            btn_rising_edge(btn_up, btn_up_prev, btn_up_rising_edge);
            btn_rising_edge(btn_down, btn_down_prev, btn_down_rising_edge);
            btn_rising_edge(btn_left, btn_left_prev, btn_left_rising_edge);
            btn_rising_edge(btn_right, btn_right_prev, btn_right_rising_edge);
        end if;
    end if;
end process;

-- Update Mode --
process(mode_sel, delay_reg, gain_reg, feedback_reg)
begin
    display_mode <= std_logic_vector(mode_sel);

    case mode_sel is
        when "00" =>
            display_reg <= std_logic_vector(delay_reg);

        when "01" =>
            display_reg <= std_logic_vector(gain_reg);

        when "10" =>
            display_reg <= std_logic_vector(feedback_reg);

        when others =>
            display_reg <= (others => '0');
    end case;
end process;

-- Update Values --
process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then
            delay_reg <= x"00";
            gain_reg <= x"64";
            feedback_reg <= x"00";
            display_reg <= x"00";
            display_mode <= "00";
            
        else
            case mode_sel is
                when "00" => -- Set delay time
                    update_value(delay_reg, DELAY_MAX_VALUE,
                                adjustment_step,
                                btn_up_rising_edge, btn_down_rising_edge);
                                
                when "01" => -- Set delay gain
                     update_value(gain_reg, GAIN_MAX_VALUE,
                                adjustment_step,
                                btn_up_rising_edge, btn_down_rising_edge);

                when "10" => -- Set delay feedback
                     update_value(feedback_reg, FEEDBACK_MAX_VALUE,
                                adjustment_step,
                                btn_up_rising_edge, btn_down_rising_edge);
            end case;
            display_mode <= std_logic_vector(mode_sel);
        end if;
    end if;
end process;

end Behavioral;
