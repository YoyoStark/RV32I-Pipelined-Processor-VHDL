library ieee;
use ieee.std_logic_1164.all;

entity CarrySelectAdder_N is
    generic (n : integer := 4);
    port (
        a, b : in std_logic_vector(n-1 downto 0);
        cin  : in std_logic;
        cout : out std_logic;
        sum  : out std_logic_vector(n-1 downto 0)
    );
end entity;

architecture rtl of CarrySelectAdder_N is
    component Full_N_Adder
        generic (n : integer := 4);
        port (
            a, b : in std_logic_vector(n-1 downto 0);
            cin  : in std_logic;
            cout : out std_logic;
            f    : out std_logic_vector(n-1 downto 0)
        );
    end component;

    signal sum0, sum1 : std_logic_vector(n-1 downto 0);
    signal cout0, cout1 : std_logic;
begin
    RCA0 : Full_N_Adder
        generic map(n => n)
        port map(a => a, b => b, cin => '0', cout => cout0, f => sum0);

    RCA1 : Full_N_Adder
        generic map(n => n)
        port map(a => a, b => b, cin => '1', cout => cout1, f => sum1);

    with cin select
        sum  <= sum0 when '0',
                sum1 when others;

    with cin select
        cout <= cout0 when '0',
                cout1 when others;
end architecture;


