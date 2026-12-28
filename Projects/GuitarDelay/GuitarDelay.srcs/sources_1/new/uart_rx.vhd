----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 21.12.2026 13:03:28
-- Design Name: 
-- Module Name: uart_rx - Behavioral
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

entity uart_rx is
    generic (
        CLK_FREQ : integer := 100000000;
        BAUD_RATE : integer := 115200
    );
    Port ( 
        clk : in std_logic;
        rst : in std_logic;
        
        rx_in : in std_logic;
        
        rx_data : out std_logic_vector(7 downto 0);
        rx_valid : out std_logic;
        rx_error : out std_logic
    );
end uart_rx;

architecture Behavioral of uart_rx is

    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE; -- 1M/115200 = 868.05 clks per bit

    type state_type is (IDLE, START, DATA, STOP);
    signal state : state_type := IDLE;
    
    signal clk_count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_index : integer range 0 to 7 := 0;
    
    signal data_reg : std_logic_vector(7 downto 0) := (others => '0');


    signal rx_sync1 : std_logic := '1';
    signal rx_sync2 : std_logic := '1';

    signal valid_reg : std_logic := '0';
    signal error_reg : std_logic := '0';

begin

    rx_data <= data_reg;
    rx_valid <= valid_reg;
    rx_error <= error_reg;
    
    process(clk)
    begin
        if rising_edge(clk) then
            
            if rst = '1' then 
                
                state <= IDLE;
                clk_count <= 0;
                bit_index <= 0;
                
                data_reg <= (others => '0');
                
                rx_sync1 <= '1';
                rx_sync2 <= '1';
                
                valid_reg <= '0';
                error_reg <= '0';
                
            else
                -- Series flip flops resolve potential metastability 
                rx_sync1 <= rx_in;
                rx_sync2 <= rx_sync1;
                
                valid_reg <= '0';
                error_reg <= '0';
                
                case state is 
                
                    when IDLE => 
                    
                        clk_count <= 0;
                        bit_index <= 0;
                        
                        if rx_sync2 = '0' then 
                            state <= START;
                        end if;
                    
                    when START => 
                    
                        if clk_count = (CLKS_PER_BIT/2)-1 then 
                        
                            clk_count <= 0;
                            
                            if rx_sync2 = '0' then 
                                state <= DATA;
                            else    
                                state <= IDLE;
                            end if;
                        else
                            clk_count <= clk_count + 1;
                        end if;
                    
                    when DATA => 
                    
                        if clk_count = CLKS_PER_BIT-1 then 
                        
                        clk_count <= 0;
                        
                        data_reg(bit_index) <= rx_sync2;
                        
                        if bit_index = 7 then 
                            bit_index <= 0;
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                        end if;
                    else    
                        clk_count <= clk_count + 1;
                    end if;
                    
                    when STOP =>
                    
                        if clk_count = CLKS_PER_BIT-1 then 
                        
                            clk_count <= 0;
                            state <= IDLE;
                            
                            if rx_sync2 = '1' then 
                                valid_reg <= '1';
                            else
                                error_reg <= '1';
                            end if;
                            
                        else 
                            clk_count <= clk_count + 1;
                        end if;
                    
                end case;
            end if;
        end if;
    end process;


end Behavioral;
