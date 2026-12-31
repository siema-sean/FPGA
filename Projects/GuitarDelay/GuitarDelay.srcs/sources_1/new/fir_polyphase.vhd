----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.12.2026 16:28:31
-- Design Name: 
-- Module Name: fir_polyphase - Behavioral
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

-- Design based off of
-- https://vhdlwhiz.com/part-5-polyphase-fir-filters/
-- 
-- The A7100T model used for thsi project uses DSP48E1 slices
-- with a 25 × 18-bit multiplier and a 48-bit accumulator.
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.fir_coeffs.all;

entity fir_polyphase is
    generic ( 
        COEFF_WIDTH : natural := 16;
        COEFF_COUNT : natural := 200; 
        PHASES : natural := 4
    );
    Port (
    clk : in std_logic;
    rst : in std_logic;
    
    data_in : in signed(15 downto 0);
    data_in_valid : in std_logic;
    
    data_out : out signed(15 downto 0);
    data_out_valid : out std_logic
    
    );
    
end fir_polyphase;

architecture rtl of fir_polyphase is
    
    constant TAPS_PER_PHASE : natural := COEFF_COUNT / PHASES;
    constant ACC_WIDTH      : natural := 40;
    
    -- Delay lines
    type delay_line_t is array (0 to COEFF_COUNT - 1)
        of signed(COEFF_WIDTH - 1 downto 0);
    signal delay_line : delay_line_t := (others => (others => '0'));
    
    signal input_phase : integer range 0 to PHASES - 1 := 0;
    
    -- Accumulators
    type accumulator_array_t is array (0 to TAPS_PER_PHASE - 1)
        of signed(ACC_WIDTH - 1 downto 0);
    
    signal accum : accumulator_array_t :=
        (others => (others => '0'));
    
    -- MAC controller
    signal tap_index : integer range 0 to TAPS_PER_PHASE - 1 := 0;
    signal mac_active : std_logic := '0';
    
    signal mac_delay_line : delay_line_t;
    
procedure mac (
    signal accumulator : inout signed(ACC_WIDTH - 1 downto 0);
    constant sample    : in signed(15 downto 0);
    constant coeff     : in signed(15 downto 0)
) is
    variable product : signed(31 downto 0);
begin
    product := sample * coeff;
    accumulator <= accumulator + resize(product, ACC_WIDTH);
end procedure;

    
begin

-- Shift Register
process(clk)
begin 
    if rising_edge(clk) then 
        if rst = '1' then 
            delay_line <= (others => (others => '0'));
        elsif data_in_valid = '1' then 
            delay_line(0) <= data_in;
            
            for i in 1 to COEFF_COUNT - 1 loop 
                delay_line(i) <= delay_line(i-1);
            end loop;
        end if;
    end if;   
end process;

-- Mux Phases
process(clk)
begin 
    if rising_edge(clk) then
        if rst = '1' then 
            input_phase <= 0;
        elsif data_in_valid = '1' then 
            case input_phase is 
                when 0 => 
                    input_phase <= 1;
                when 1 => 
                    input_phase <= 2;
                when 2 => 
                    input_phase <= 3;
                when 3 => 
                    input_phase <= 0;
            end case; 
        end if;
    end if;
end process;

-- 50 parallel multiply-accumulate units
process(clk)

    variable product : signed(31 downto 0);

    variable coeff_index : integer;
    variable coeff_tap   : integer;
    variable phase_index : integer;

    variable total  : signed(ACC_WIDTH + 5 downto 0);
    variable scaled : signed(ACC_WIDTH + 5 downto 0);

begin

    if rising_edge(clk) then

        if rst = '1' then

            accum <= (others => (others => '0'));
            tap_index <= 0;
            mac_active <= '0';

            data_out <= (others => '0');
            data_out_valid <= '0';

        else

            data_out_valid <= '0';

            if mac_active = '1' then

                -- Initialise final summation
                total := (others => '0');

                -- Calculate 50 products in parallel
                for i in 0 to TAPS_PER_PHASE - 1 loop

                    -- Determine original coefficient index
                    coeff_index := i + tap_index * TAPS_PER_PHASE;

                    -- Determine polyphase branch and tap
                    phase_index := coeff_index mod PHASES;
                    coeff_tap := coeff_index / PHASES;

                    -- Select the appropriate coefficient
                    case phase_index is

                        when 0 =>
                            product :=
                                mac_delay_line(coeff_index) *
                                PHASE_0_COEFFICIENTS(coeff_tap);

                        when 1 =>
                            product :=
                                mac_delay_line(coeff_index) *
                                PHASE_1_COEFFICIENTS(coeff_tap);

                        when 2 =>
                            product :=
                                mac_delay_line(coeff_index) *
                                PHASE_2_COEFFICIENTS(coeff_tap);

                        when 3 =>
                            product :=
                                mac_delay_line(coeff_index) *
                                PHASE_3_COEFFICIENTS(coeff_tap);

                        when others =>
                            product := (others => '0');

                    end case;

                    -- Accumulate product into its MAC lane
                    accum(i) <= accum(i) + resize(product, ACC_WIDTH);

                    -- Include current product when calculating final output
                    total := total +
                             resize(accum(i), total'length) +
                             resize(product, total'length);

                end loop;

                -- Check whether all 200 coefficients have been processed
                if tap_index = 3 then

                    -- Convert Q30 to Q15
                    scaled := shift_right(total, 15);

                    -- Saturate to signed 16-bit output
                    if scaled > to_signed(32767, scaled'length) then

                        data_out <= to_signed(32767, 16);

                    elsif scaled < to_signed(-32768, scaled'length) then

                        data_out <= to_signed(-32768, 16);

                    else

                        data_out <= resize(scaled, 16);

                    end if;

                    data_out_valid <= '1';
                    mac_active <= '0';
                    tap_index <= 0;

                else

                    tap_index <= tap_index + 1;

                end if;

            end if;
            
            if data_in_valid = '1' and
                   input_phase = PHASES - 1 then

                    mac_delay_line(0) <= data_in;
                    for i in 1 to COEFF_COUNT - 1 loop
                        mac_delay_line(i) <= delay_line(i-1);
                    end loop;

                    accum <= (others => (others => '0'));
                    tap_index <= 0;
                    mac_active <= '1';

            end if;
        end if;
    end if;
end process;

end architecture rtl;
