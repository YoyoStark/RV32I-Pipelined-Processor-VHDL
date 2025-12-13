library ieee;
use ieee.std_logic_1164.all;

entity AdderN is
    generic (
        N : integer := 16;               -- total number of bits
        BLOCK_SIZE : integer := 4        -- size of each sub-adder block
    );
    port (
        a, b : in  std_logic_vector(N-1 downto 0);
        cin  : in  std_logic;
        cout : out std_logic;
        sum  : out std_logic_vector(N-1 downto 0)
    );
end entity;

architecture adderN of AdderN is

    component Full_N_Adder
        generic (n : integer := 4);
        port (
            a, b  : in  std_logic_vector(n-1 downto 0);
            cin   : in  std_logic;
            cout  : out std_logic;
            f     : out std_logic_vector(n-1 downto 0)
        );
    end component;

    component CarrySelectAdder_N
        generic (n : integer);
        port (
            a, b : in  std_logic_vector(n-1 downto 0);
            cin  : in  std_logic;
            cout : out std_logic;
            sum  : out std_logic_vector(n-1 downto 0)
        );
    end component;

    -- Calculate number of blocks
    constant NUM_BLOCKS : integer := N / BLOCK_SIZE;

    -- Carry signals between blocks
    signal c : std_logic_vector(NUM_BLOCKS downto 0);

begin
    c(0) <= cin;

    gen_adders : for i in 0 to NUM_BLOCKS-1 generate
        -- First block uses Full_N_Adder (el 3ady)
        first_block : if i = 0 generate
            U_FA : Full_N_Adder
                generic map (n => BLOCK_SIZE)
                port map(
                    a    => a((BLOCK_SIZE-1) downto 0),
                    b    => b((BLOCK_SIZE-1) downto 0),
                    cin  => c(0),
                    cout => c(1),
                    f    => sum((BLOCK_SIZE-1) downto 0)
                );
        end generate;

        -- Remaining blocks use CarrySelectAdder_N
        cs_blocks : if i > 0 generate
            U_CSA : CarrySelectAdder_N
                generic map (n => BLOCK_SIZE)
                port map(
                    a    => a((i+1)*BLOCK_SIZE-1 downto i*BLOCK_SIZE),
                    b    => b((i+1)*BLOCK_SIZE-1 downto i*BLOCK_SIZE),
                    cin  => c(i),
                    cout => c(i+1),
                    sum  => sum((i+1)*BLOCK_SIZE-1 downto i*BLOCK_SIZE)
                );
        end generate;
    end generate;

    cout <= c(NUM_BLOCKS);

end architecture;
