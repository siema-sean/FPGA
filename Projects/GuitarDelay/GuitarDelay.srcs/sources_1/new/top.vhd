----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 15.12.2026 17:29:40
-- Design Name: 
-- Module Name: top - Behavioral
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

entity top is
    Port (
        clk : in std_logic;
        
        btnu : in std_logic;
        btnc : in std_logic;
        btnd : in std_logic;
        switches : in std_logic_vector(15 downto 0);
        
        sseg_ca : out std_logic_vector(7 downto 0);
        sseg_an : out std_logic_vector(7 downto 0)
        );
end top;

architecture Behavioral of top is

-- Buttons --
signal btnu_db : std_logic;
signal btnc_db : std_logic;
signal btnd_db : std_logic;

-- Digits --
signal display_digit_1 : std_logic_vector(3 downto 0);
signal display_digit_2 : std_logic_vector(3 downto 0);
signal display_digit_3 : std_logic_vector(3 downto 0);

begin
debounceU : entity work.debounce_buttons 
    port map (
        clk => clk,
        btn_in => btnu,
        btn_out => btnu_db
    );

debounceC : entity work.debounce_buttons 
    port map (
        clk => clk,
        btn_in => btnc,
        btn_out => btnc_db
    );
    
debounceD : entity work.debounce_buttons 
    port map (
        clk => clk,
        btn_in => btnd,
        btn_out => btnd_db
    );
    
State_machine : entity work.delay_control
    port map (
        clk => clk,
        rst => btnc_db,
        switches => switches,
        btn_up => btnu_db,
        btn_down => btnd_db,
        
        digit_1 => display_digit_1,
        digit_2 => display_digit_2,
        digit_3 => display_digit_3
    );
    
Display : entity work.seven_segment
    port map (
        clk => clk,
        digit_1 => display_digit_1,
        digit_2 => display_digit_2,
        digit_3 => display_digit_3,
        
        digit_ca => sseg_ca,
        digit_an => sseg_an
    );
        

end Behavioral;
