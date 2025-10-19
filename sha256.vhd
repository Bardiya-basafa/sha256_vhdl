library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity sha256_padding is
end sha256_padding;

architecture behavioral of sha256_padding is
    -- Constant values
    constant INPUT_BITS : natural := 128;
    constant BLOCK_BITS : natural := 512;

    -- SHA-256 constants K
    type k_array is array (0 to 63) of std_logic_vector(31 downto 0);
    type message_schedule_type is array (0 to 63) of std_logic_vector(31 downto 0);
    constant K : k_array := (
        x"428a2f98", x"71374491", x"b5c0fbcf", x"e9b5dba5", x"3956c25b", x"59f111f1", x"923f82a4", x"ab1c5ed5",
        x"d807aa98", x"12835b01", x"243185be", x"550c7dc3", x"72be5d74", x"80deb1fe", x"9bdc06a7", x"c19bf174",
        x"e49b69c1", x"efbe4786", x"0fc19dc6", x"240ca1cc", x"2de92c6f", x"4a7484aa", x"5cb0a9dc", x"76f988da",
        x"983e5152", x"a831c66d", x"b00327c8", x"bf597fc7", x"c6e00bf3", x"d5a79147", x"06ca6351", x"14292967",
        x"27b70a85", x"2e1b2138", x"4d2c6dfc", x"53380d13", x"650a7354", x"766a0abb", x"81c2c92e", x"92722c85",
        x"a2bfe8a1", x"a81a664b", x"c24b8b70", x"c76c51a3", x"d192e819", x"d6990624", x"f40e3585", x"106aa070",
        x"19a4c116", x"1e376c08", x"2748774c", x"34b0bcb5", x"391c0cb3", x"4ed8aa4a", x"5b9cca4f", x"682e6ff3",
        x"748f82ee", x"78a5636f", x"84c87814", x"8cc70208", x"90befffa", x"a4506ceb", x"bef9a3f7", x"c67178f2"
    );

    -- Initial hash values
    type h_array is array (0 to 7) of std_logic_vector(31 downto 0);
    constant H_INIT : h_array := (
        x"6a09e667", x"bb67ae85", x"3c6ef372", x"a54ff53a", 
        x"510e527f", x"9b05688c", x"1f83d9ab", x"5be0cd19"
    );
    
    -- SHA-256 functions
    function ch(x, y, z : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return (x and y) xor ((not x) and z);
    end function;

    function maj(x, y, z : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return (x and y) xor (x and z) xor (y and z);
    end function;

    function sigma0(x : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(rotate_right(unsigned(x), 2) xor 
                              rotate_right(unsigned(x), 13) xor 
                              rotate_right(unsigned(x), 22));
    end function;
    
    function sigma1(x : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(rotate_right(unsigned(x), 6) xor 
                              rotate_right(unsigned(x), 11) xor 
                              rotate_right(unsigned(x), 25));
    end function;
    
    function gamma0(x : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(rotate_right(unsigned(x), 7) xor 
                              rotate_right(unsigned(x), 18) xor 
                              shift_right(unsigned(x), 3));
    end function;
    
    function gamma1(x : std_logic_vector(31 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(rotate_right(unsigned(x), 17) xor 
                              rotate_right(unsigned(x), 19) xor 
                              shift_right(unsigned(x), 10));
    end function;

    -- Function to convert std_logic_vector to hex string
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
    padding_process: process
        variable original_message : std_logic_vector(INPUT_BITS-1 downto 0);
        variable padded_message : std_logic_vector(BLOCK_BITS-1 downto 0);
        variable message_schedule : message_schedule_type;
        variable hash : h_array;
        variable working_vars : h_array;
        variable temp1,temp2 : std_logic_vector(31 downto 0);
        variable l : line;
    begin
        -- Test with a sample 128-bit input
        original_message := x"61626380000000000000000000000000";
        
         -- ==================== PART 1: PADDING ====================
        write(l, string'("--- PART 1: PADDING ---"));
        writeline(output, l);
        
        -- Display original message
        write(l, string'("Original 128-bit message: "));
        write(l, to_hex_string(original_message));
        writeline(output, l);
        
        -- Initialize padded message to all zeros
        padded_message := (others => '0');
        
        -- CORRECTED: Place original message at the BEGINNING (MSB side)
        padded_message(BLOCK_BITS-1 downto BLOCK_BITS-INPUT_BITS) := original_message;
        
        -- Append '1' bit immediately after the message
        padded_message(BLOCK_BITS-INPUT_BITS-1) := '1';
        
        -- Set length field (128 bits = 0x0000000000000080)
        padded_message(63 downto 0) := x"0000000000000080";
        
        write(l, string'("Padded message (512 bits): "));
        write(l, to_hex_string(padded_message));
        writeline(output, l);
        writeline(output, l);

        -- ==================== PART 2: COMPRESSION ====================
        write(l, string'("--- PART 2: COMPRESSION ---"));
        writeline(output, l);
        for i in 0 to 7 loop
            hash(i) := H_INIT(i);
            working_vars(i) := H_INIT(i);
        end loop;
        
        write(l, string'("Init hashes :"));
        writeline(output, l);
        for i in 0 to 7 loop
            write(l, to_hex_string(hash(i)));
            writeline(output, l);
            writeline(output, l);
        end loop;

        -- Break 512-bit block into 16x 32-bit words
        for i in 0 to 15 loop
            message_schedule(i) := padded_message(BLOCK_BITS-1-i*32 downto BLOCK_BITS-32-i*32);

            -- write(l, string'("W[")); write(l, i); write(l, string'("] = "));
            -- write(l, to_hex_string(message_schedule(i)));
            -- writeline(output, l);

        end loop;

    
        -- Break 512-bit block into 16x 32-bit words
        for i in 16 to 63 loop
            message_schedule(i) := std_logic_vector(unsigned(gamma1(message_schedule(i-2))) + unsigned(message_schedule(i-7)) + unsigned(gamma0(message_schedule(i-15))) + unsigned(message_schedule(i-16)));
            -- write(l, string'("W[")); write(l, i); write(l, string'("] = "));
            -- write(l, to_hex_string(message_schedule(i)));
            -- writeline(output, l);
        end loop;

        writeline(output, l);
        write(l, string'("Starting 64 rounds of compression..."));
        writeline(output, l);

        -- Main compression loop (64 rounds)
        for round in 0 to 63 loop
            temp1 := std_logic_vector(unsigned(working_vars(7)) + unsigned(sigma1(working_vars(4))) + unsigned(ch(working_vars(4), working_vars(5), working_vars(6))) + unsigned(K(round)) + unsigned(message_schedule(round))); 
            temp2 := std_logic_vector(unsigned(sigma0(working_vars(0))) + unsigned(maj(working_vars(0), working_vars(1), working_vars(2))));
            
            -- Update working variables
            working_vars(7) := working_vars(6);
            working_vars(6) := working_vars(5);
            working_vars(5) := working_vars(4);
            working_vars(4) := std_logic_vector(unsigned(working_vars(3)) + unsigned(temp1));
            working_vars(3) := working_vars(2);
            working_vars(2) := working_vars(1);
            working_vars(1) := working_vars(0);
            working_vars(0) := std_logic_vector(unsigned(temp1) + unsigned(temp2));
            if (round mod 8 = 0) then
                write(l, string'("Round ")); write(l, round); 
                write(l, string'(": a=")); write(l, to_hex_string(working_vars(0)));
                writeline(output, l);
            end if;
        end loop;
        -- Final hash compersion printing
        write(l, string'("Final hash compersion : ")); 
        writeline(output,l);
        for i in 0 to 7 loop
            write(l, string'("Round ")); 
             write(l, i);write(l, string'(":=")); write(l, to_hex_string(working_vars(i)));
            writeline(output, l);
        end loop;

        -- Final hash calculation
        for i in 0 to 7 loop
            hash(i) := std_logic_vector(unsigned(hash(i)) + unsigned(working_vars(i)));
            write(l, string'("H[")); write(l, i); write(l, string'("] = "));
            write(l, to_hex_string(hash(i)));
            writeline(output, l);
        end loop;

        writeline(output, l);
        write(l, string'("FINAL SHA-256 HASH: "));
        for i in 0 to 7 loop
            write(l, to_hex_string(hash(i)));
        end loop;
        writeline(output, l);


        report "SHA-256 padding completed";
        wait;
    end process;

end architecture behavioral;