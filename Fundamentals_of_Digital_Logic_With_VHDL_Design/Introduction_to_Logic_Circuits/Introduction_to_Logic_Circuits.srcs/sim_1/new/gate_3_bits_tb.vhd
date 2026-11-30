----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.11.2026 15:47:57
-- Design Name: 
-- Module Name: gate_3_bits_tb - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity gate_3_bits_tb is
--  Port ( );
end gate_3_bits_tb;

architecture sim of gate_3_bits_tb is

    signal x1, x2, x3 : bit := '0';
    signal f1 : bit;

begin

    uut: entity work.gate_3_bits
        port map (
            x1 => x1,
            x2 => x2,
            x3 => x3,
            f1 => f1
        );
    process
    begin
        for i in 0 to 7 loop
            x1 <= bit'val((i / 4) mod 2);
            x2 <= bit'val((i / 2) mod 2);
            x3 <= bit'val(i mod 2);
            wait for 20 ns;
        end loop;
    
        wait;
    end process;

end sim;
