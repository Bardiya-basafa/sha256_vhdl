library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;


entity tb_sha256 is
end tb_sha256;

architecture testbench of tb_sha256 is
    -- Component declaration
    component sha256 is
        port (
            clk : in std_logic;
            reset : in std_logic;
            start : in std_logic;
            message_in : in std_logic_vector(127 downto 0) ;
            hash_out : out std_logic_vector(255 downto 0) ;
            done : out std_logic;
            current_state_out : out std_logic_vector(2 downto 0)
        );
    end component;

    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal start : std_logic := '0';
    signal message_in : std_logic_vector(127 downto 0);
    signal hash_out : std_logic_vector(255 downto 0);
    signal done : std_logic;
    signal current_state_out : std_logic_vector(2 downto 0);

    constant CLOCK_PERIOD : time := 10 ns;
    signal stop_simulation : boolean := false;


    -- Function to convert to hex string
    function to_hex_string(slv : std_logic_vector) return string is
        variable hex_string : string(1 to slv'length/4);
        variable temp : std_logic_vector(3 downto 0);
    begin
        for i in 0 to slv'length/4 - 1 loop
            temp := slv((slv'length - i*4 - 1) downto (slv'length - i*4 - 4));
            case temp is
                when "0000" => hex_string(i+1) := '0';
                when "0001" => hex_string(i+1) := '1';
                when "0010" => hex_string(i+1) := '2';
                when "0011" => hex_string(i+1) := '3';
                when "0100" => hex_string(i+1) := '4';
                when "0101" => hex_string(i+1) := '5';
                when "0110" => hex_string(i+1) := '6';
                when "0111" => hex_string(i+1) := '7';
                when "1000" => hex_string(i+1) := '8';
                when "1001" => hex_string(i+1) := '9';
                when "1010" => hex_string(i+1) := 'A';
                when "1011" => hex_string(i+1) := 'B';
                when "1100" => hex_string(i+1) := 'C';
                when "1101" => hex_string(i+1) := 'D';
                when "1110" => hex_string(i+1) := 'E';
                when "1111" => hex_string(i+1) := 'F';
                when others => hex_string(i+1) := 'X';
            end case;
        end loop;
        return hex_string;
    end function;

begin

    clock_process : process
    begin
        while not stop_simulation loop
            clk <= '0';
            wait for CLOCK_PERIOD / 2;
            clk <= '1';
            wait for CLOCK_PERIOD / 2;
        end loop;
        wait;
    end process;

    uut: sha256
        port map (
            clk => clk,
            reset => reset,
            start => start,
            message_in => message_in,
            hash_out => hash_out,
            done => done,
            current_state_out => current_state_out
        );
    stimulate: process
        variable l : line;
    begin
        reset <= '1';
        wait for CLOCK_PERIOD * 2;
        reset <= '0';


        write(l, string'("=== SHA-256 Testbench Started ==="));
        writeline(output, l);

        message_in <= x"61626380000000000000000044000006";
        start <= '1';



        wait until rising_edge(clk);
        -- Wait for completion
        wait until done = '1';
        
        write(l, string'("Hash result: "));
        write(l, to_hex_string(hash_out));
        writeline(output, l);
        start <= '0';


        reset <= '1';
        wait for CLOCK_PERIOD * 2;
        reset <= '0';

        message_in <= x"61626380000000000000030044000006";
        start <= '1';



        wait until rising_edge(clk);
        -- Wait for completion
        wait until done = '1';
        
        write(l, string'("Hash result: "));
        write(l, to_hex_string(hash_out));
        writeline(output, l);
        
        
        reset <= '1';
        wait for CLOCK_PERIOD * 2;
        reset <= '0';
      
        message_in <= x"61626380000000000000030044000006";
        start <= '1';

        wait until rising_edge(clk);
        -- Wait for completion
        wait until done = '1';
        
        write(l, string'("Hash result: "));
        write(l, to_hex_string(hash_out));
        writeline(output, l);
        
        
        reset <= '1';
        wait for CLOCK_PERIOD * 2;
        reset <= '0';

        message_in <= x"61626380011000000000030044000006";
        start <= '1';

        wait until rising_edge(clk);
        -- Wait for completion
        wait until done = '1';
        
        write(l, string'("Hash result: "));
        write(l, to_hex_string(hash_out));
        writeline(output, l);
        
        
        reset <= '1';
        wait for CLOCK_PERIOD * 2;
        reset <= '0';

        message_in <= x"61626380890000000000030044000006";
        start <= '1';

        wait until rising_edge(clk);
        -- Wait for completion
        wait until done = '1';
        
        write(l, string'("Hash result: "));
        write(l, to_hex_string(hash_out));
        writeline(output, l);


        stop_simulation <= true;

        wait;
    end process;

end testbench;

        