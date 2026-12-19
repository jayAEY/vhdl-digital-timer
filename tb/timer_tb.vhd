library ieee;
use ieee.std_logic_1164.all;

	
entity timer_tb is
	-- Testbench entity has no ports (no pins to the outside world)
end timer_tb;

	
architecture testbench of timer_tb is	
	-- Declare component for Design Under Test
	component timer is
		generic (
			CLK_DIV : natural := 50000000 -- 50 MHz for 1Hz tick on DE10-Lite	
		);
		port (
			-- Input ports
			clk			: in std_logic;
			l_reset		: in std_logic;
			run_timer	: in std_logic;
			-- Output ports
			HEX0		: out std_logic_vector(0 to 6); -- to seven segment display for seconds (ones position)
			HEX1		: out std_logic_vector(0 to 6); -- to seven segment display for seconds (tens position)
			HEX2		: out std_logic_vector(0 to 6); -- to seven segment display for minutes (ones position)
			HEX3		: out std_logic_vector(0 to 6)  -- to seven segment display for minutes (tens position)
		);
	end component;

    -- Signals to connect component to testbench and to interface
	-- start with clock at '1' to get a full clock cycle before first positive edge
	signal clk_tb 			: std_logic := '1';		
	signal l_reset_tb 		: std_logic := '1';			-- default reset input '1' (inactive)
	signal run_timer_tb		: std_logic := '0'; 		-- don't run until reset

	signal HEX0_tb			: std_logic_vector(0 to 6); -- to seven segment display for seconds (ones position)
	signal HEX1_tb			: std_logic_vector(0 to 6); -- to seven segment display for seconds (tens position)
	signal HEX2_tb			: std_logic_vector(0 to 6); -- to seven segment display for minutes (ones position)
	signal HEX3_tb			: std_logic_vector(0 to 6); -- to seven segment display for minutes (tens position)

	constant clock_T : time := 20 ns; -- 20ns clock period, 50MHz clock

begin
	-- Instantiating the DUT
	DUT: timer 
		generic map (
				CLK_DIV => 4 -- speed up ticks for simulation
		)
		port map (
				clk			=> clk_tb,
				l_reset		=> l_reset_tb,
				run_timer	=> run_timer_tb,
				HEX0		=> HEX0_tb,
				HEX1		=> HEX1_tb,	
				HEX2		=> HEX2_tb,	
				HEX3		=> HEX3_tb
		);
				
		clk_tb 				<=  not clk_tb after clock_T/2; -- clock generation	
		l_reset_tb			<=	'0',					
								'1' after clock_T*2;     	-- reset 2 clock cycles after start
		run_timer_tb 		<=	'0',				
								'1' after clock_T * 3,   	-- run after reset
								'0' after clock_T * 100, 	-- stop after 100 cycles 	
								'1' after clock_T * 120; 	-- start again after 120 cycles

		stop_simulation : process
		begin
			wait for 290 us;
			assert false
			report "****** TB forced simulation end ******"
			severity failure;
		end process;					
end testbench;