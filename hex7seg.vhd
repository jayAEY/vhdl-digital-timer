library ieee;
use ieee.std_logic_1164.all;

entity hex7seg is
	port (
		d : in std_logic_vector(3 downto 0);
		y : out std_logic_vector(0 to 6));
end hex7seg;

architecture hex of hex7seg is
begin
-- maps a 4-bit BCD input to active-low 7-segment display patterns for DE10-Lite
	with d select
		y <=	"0000001" when "0000",
				"1001111" when "0001",
				"0010010" when "0010",
				"0000110" when "0011",
				"1001100" when "0100",
				"0100100" when "0101",
				"0100000" when "0110",
				"0001111" when "0111",
				"0000000" when "1000",
				"0000100" when "1001",
				"0001000" when "1010",
				"1100000" when "1011",
				"0110001" when "1100",
				"1000010" when "1101",
				"0110000" when "1110",
				"0111000" when others;
end hex;