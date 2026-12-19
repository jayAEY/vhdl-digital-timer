library ieee;
use ieee.std_logic_1164.all;	
use ieee.numeric_std.all;	


entity counterEn is
	generic (
		M		:	natural := 6;	--modulo of counter (counts from 0 to M-1)
		N   	: 	natural := 3	--number of bits for counter (must be large enough!)
	);

	port (
		-- Input ports
		clock			: in  std_logic;
		l_reset			: in  std_logic;
		enable_in		: in  std_logic;
		-- Output ports
		enable_out		: out std_logic;
		count_out		: out std_logic_vector(N-1 downto 0)
	);
end counterEn;


architecture rtl of counterEn is
	signal	count 		: unsigned(N-1 downto 0);
	signal	enbOutReg	: std_logic;
begin
	process(clock, l_reset, enable_in)
	begin
		if(l_reset = '0') then					--asynchronous l_reset (active low)
			count <= (others => '0');
		elsif(rising_edge(clock)) then
			if(enable_in = '1') then			
				if(count < M-1) then
					count <= count + 1;
				else
					count <= (others => '0');	--wrap around modulo M
				end if;
			end if;
		end if;
	end process;
	
	count_out <= std_logic_vector(count);	
	
-- detecting when count = M-1
	process(clock, l_reset, enable_in, count)
	begin
		if(l_reset = '0') then
			enbOutReg <= '0';
		elsif(rising_edge(clock)) then
			if((count = M-1) and (enable_in = '1')) then
				enbOutReg <= '1';
			else
				enbOutReg <= '0';  -- indicator lasts one clock
			end if;
		end if;
	end process;
	
	enable_out <= enbOutReg;
end rtl;
