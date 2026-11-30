----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.11.2026 15:08:32
-- Design Name: 
-- Module Name: gate_4_bits_tb - Behavioral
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

entity gate_4_bits_tb is
end gate_4_bits_tb;

architecture sim of gate_4_bits_tb is

    signal x1, x2, x3, x4 : bit := '0';
    signal f1, f2 : bit;

begin

    uut: entity work.gate_4_bits(ex249)
        port map (
            x1 => x1,
            x2 => x2,
            x3 => x3,
            x4 => x4,
            f1 => f1,
            f2 => f2
        );
    process
    begin
        for i in 0 to 15 loop
            x1 <= bit'val((i / 8) mod 2);
            x2 <= bit'val((i / 4) mod 2);
            x3 <= bit'val((i / 2) mod 2);
            x4 <= bit'val(i mod 2);
    
            wait for 10 ns;
        end loop;
    
        wait;
    end process;

end sim;
