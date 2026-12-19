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
        CLK : in std_logic;
        
        BTNU : in std_logic;
        BTNC : in std_logic;
        BTND : in std_logic;
        BTNL : in std_logic;
        BTNR : in std_logic;
        
        SW : in std_logic_vector(2 downto 0);
        
        SSEG_CA : out std_logic_vector(7 downto 0);
        SSEG_AN : out std_logic_vector(7 downto 0)
        );
end top;

architecture Behavioral of top is

-- Buttons --
signal btnu_db : std_logic;
signal btnc_db : std_logic;
signal btnd_db : std_logic;
signal btnl_db : std_logic;
signal btnr_db : std_logic;

-- Display --
signal display_mode : std_logic_vector(1 downto 0);
signal display_value : std_logic_vector(7 downto 0);

begin
debounceU : entity work.debounce_buttons 
    port map (
        clk => CLK,
        btn_in => BTNU,
        btn_out => btnu_db
    );

debounceC : entity work.debounce_buttons 
    port map (
        clk => CLK,
        btn_in => BTNC,
        btn_out => btnc_db
    );
    
debounceD : entity work.debounce_buttons 
    port map (
        clk => CLK,
        btn_in => BTND,
        btn_out => btnd_db
    );
    
debounceL : entity work.debounce_buttons 
    port map (
        clk => CLK,
        btn_in => BTNL,
        btn_out => btnl_db
    );

debounceR : entity work.debounce_buttons 
    port map (
        clk => CLK,
        btn_in => BTNR,
        btn_out => btnr_db
    );
    
State_machine : entity work.delay_control
    port map (
        clk => CLK,
        rst => btnc_db,
        switches => SW,
        btn_up => btnu_db,
        btn_down => btnd_db,
        btn_left => btnl_db,
        btn_right => btnr_db,
        
        display_reg => display_value,
        display_mode => display_mode
    );
    
Display : entity work.seven_segment
    port map (
        clk => CLK,
        mode => display_mode,
        value => display_value,
        
        digit_ca => SSEG_CA,
        digit_an => SSEG_AN
    );
        

end Behavioral;
