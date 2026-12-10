library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity led_blink is 
    PORT (
        CLK : in std_logic;
        LED : out std_logic_vector(0 downto 0)
    );
end led_blink;

architecture Behavioral of led_blink is 

    signal counter : unsigned(25 downto 0) := (others => '0');
    signal led_state : std_logic := '0';

begin

    process(CLK)
    begin
        if rising_edge(CLK) then 

            if counter = 49999999 then 
                counter <= (others => '0');
                led_state <= not led_state;
            else
                counter <= counter + 1;
            end if;

        end if;
    end process;

    LED(0) <= led_state;

end Behavioral;