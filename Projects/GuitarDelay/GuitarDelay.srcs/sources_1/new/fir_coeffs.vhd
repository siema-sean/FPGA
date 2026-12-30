----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.12.2026 15:58:16
-- Design Name: 
-- Module Name: fir_coeffs - Behavioral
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
-- These coefficient sets were generated using Python.
-- Coeffs = 200
-- fs = 200kHz
-- fcutoff = 20kHz
-- fstopoff = 25kHz

-- This filter is intended for decimation/interpolation 
-- filtering with a factor of 4.
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package fir_coeffs is 

    subtype coefficient_t is signed(15 downto 0);    
    type coefficient_array is array (0 to 49) of signed(15 downto 0);

    constant PHASE_0_COEFFICIENTS : coefficient_array := (
        0 => x"FFFF",
        1 => x"FFFF",
        2 => x"0002",
        3 => x"FFFC",
        4 => x"0007",
        5 => x"FFF8",
        6 => x"0009",
        7 => x"FFFA",
        8 => x"FFFE",
        9 => x"000E",
        10 => x"FFE0",
        11 => x"0036",
        12 => x"FFB4",
        13 => x"005D",
        14 => x"FF9C",
        15 => x"0058",
        16 => x"FFCC",
        17 => x"FFF1",
        18 => x"0073",
        19 => x"FF07",
        20 => x"019F",
        21 => x"FD9B",
        22 => x"0351",
        23 => x"FB6E",
        24 => x"0762",
        25 => x"1BF4",
        26 => x"FFE9",
        27 => x"FE7C",
        28 => x"01EB",
        29 => x"FE19",
        30 => x"01AD",
        31 => x"FEAA",
        32 => x"00F6",
        33 => x"FF68",
        34 => x"0048",
        35 => x"FFF5",
        36 => x"FFE1",
        37 => x"0035",
        38 => x"FFC5",
        39 => x"0036",
        40 => x"FFD5",
        41 => x"001D",
        42 => x"FFEF",
        43 => x"0007",
        44 => x"0000",
        45 => x"FFFD",
        46 => x"0004",
        47 => x"FFFD",
        48 => x"0002",
        49 => x"FFFF"
    );
    
    constant PHASE_1_COEFFICIENTS : coefficient_array := (
        0 => x"FFFF",
        1 => x"0000",
        2 => x"0001",
        3 => x"FFFD",
        4 => x"0006",
        5 => x"FFF5",
        6 => x"000F",
        7 => x"FFEE",
        8 => x"0011",
        9 => x"FFF6",
        10 => x"FFFC",
        11 => x"001A",
        12 => x"FFC7",
        13 => x"005C",
        14 => x"FF81",
        15 => x"009B",
        16 => x"FF5C",
        17 => x"0092",
        18 => x"FFA7",
        19 => x"FFEE",
        20 => x"00BE",
        21 => x"FE42",
        22 => x"0347",
        23 => x"F9E7",
        24 => x"1000",
        25 => x"178D",
        26 => x"FB38",
        27 => x"0181",
        28 => x"FFEB",
        29 => x"FF5C",
        30 => x"00FB",
        31 => x"FEEF",
        32 => x"00FD",
        33 => x"FF30",
        34 => x"0097",
        35 => x"FFA1",
        36 => x"002D",
        37 => x"FFF9",
        38 => x"FFEE",
        39 => x"001F",
        40 => x"FFDF",
        41 => x"001E",
        42 => x"FFE9",
        43 => x"000F",
        44 => x"FFF8",
        45 => x"0003",
        46 => x"0000",
        47 => x"FFFF",
        48 => x"0002",
        49 => x"FFFF"
    );
    
    constant PHASE_2_COEFFICIENTS : coefficient_array := (
        0 => x"FFFF",
        1 => x"0002",
        2 => x"FFFF",
        3 => x"0000",
        4 => x"0003",
        5 => x"FFF8",
        6 => x"000F",
        7 => x"FFE9",
        8 => x"001E",
        9 => x"FFDF",
        10 => x"001F",
        11 => x"FFEE",
        12 => x"FFF9",
        13 => x"002D",
        14 => x"FFA1",
        15 => x"0097",
        16 => x"FF30",
        17 => x"00FD",
        18 => x"FEEF",
        19 => x"00FB",
        20 => x"FF5C",
        21 => x"FFEB",
        22 => x"0181",
        23 => x"FB38",
        24 => x"178D",
        25 => x"1000",
        26 => x"F9E7",
        27 => x"0347",
        28 => x"FE42",
        29 => x"00BE",
        30 => x"FFEE",
        31 => x"FFA7",
        32 => x"0092",
        33 => x"FF5C",
        34 => x"009B",
        35 => x"FF81",
        36 => x"005C",
        37 => x"FFC7",
        38 => x"001A",
        39 => x"FFFC",
        40 => x"FFF6",
        41 => x"0011",
        42 => x"FFEE",
        43 => x"000F",
        44 => x"FFF5",
        45 => x"0006",
        46 => x"FFFD",
        47 => x"0001",
        48 => x"0000",
        49 => x"FFFF"
    );
    
    constant PHASE_3_COEFFICIENTS : coefficient_array := (
        0 => x"FFFF",
        1 => x"0002",
        2 => x"FFFD",
        3 => x"0004",
        4 => x"FFFD",
        5 => x"0000",
        6 => x"0007",
        7 => x"FFEF",
        8 => x"001D",
        9 => x"FFD5",
        10 => x"0036",
        11 => x"FFC5",
        12 => x"0035",
        13 => x"FFE1",
        14 => x"FFF5",
        15 => x"0048",
        16 => x"FF68",
        17 => x"00F6",
        18 => x"FEAA",
        19 => x"01AD",
        20 => x"FE19",
        21 => x"01EB",
        22 => x"FE7C",
        23 => x"FFE9",
        24 => x"1BF4",
        25 => x"0762",
        26 => x"FB6E",
        27 => x"0351",
        28 => x"FD9B",
        29 => x"019F",
        30 => x"FF07",
        31 => x"0073",
        32 => x"FFF1",
        33 => x"FFCC",
        34 => x"0058",
        35 => x"FF9C",
        36 => x"005D",
        37 => x"FFB4",
        38 => x"0036",
        39 => x"FFE0",
        40 => x"000E",
        41 => x"FFFE",
        42 => x"FFFA",
        43 => x"0009",
        44 => x"FFF8",
        45 => x"0007",
        46 => x"FFFC",
        47 => x"0002",
        48 => x"FFFF",
        49 => x"FFFF"
    );

end package fir_coeffs;