library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_pkg.all;

entity Dynamic_Branch_Prediction is
    Port ( 
            opcode : in  STD_LOGIC_VECTOR (9 downto 0);
            reset  : in std_logic;
            en     : in std_logic;
            PC_Plus_1 : in  STD_LOGIC_VECTOR (31 downto 0);
            Branch_Target : in  STD_LOGIC_VECTOR (31 downto 0);
            Branch_Taken : in  std_logic;
            update_PC_en : out std_logic;
            new_PC : out STD_LOGIC_VECTOR (31 downto 0)
    );
end Dynamic_Branch_Prediction;

architecture arch_dynamic_prediction of Dynamic_Branch_Prediction is

    TYPE state_type IS (STRONG_TAKEN, WEAK_TAKEN, STRONG_NOT_TAKEN, WEAK_NOT_TAKEN);
    SIGNAL state : state_type;

BEGIN
state_process: process (clk, reset)
begin
    IF reset = '1' THEN
        state <= STRONG_TAKEN;
    ELSIF rising_edge(clk) THEN
        CASE state IS
            WHEN STRONG_TAKEN =>
                IF status = '0' THEN
                    state <= START1;
                ELSE
                    state <= START0;
                END IF;
            WHEN WEAK_TAKEN =>
                IF status = '0' THEN
                    state <= DATA0;
                ELSE
                    state <= START0;
                END IF;
            WHEN STRONG_NOT_TAKEN =>
                o(7)<=status;
                state <= DATA1;
            WHEN WEAK_NOT_TAKEN =>
                o(6)<=status;
                state <= DATA2;
            WHEN OTHERS =>
                state <= STRONG_TAKEN;
        END CASE; 
    END IF;
end process;
end arch_dynamic_prediction;