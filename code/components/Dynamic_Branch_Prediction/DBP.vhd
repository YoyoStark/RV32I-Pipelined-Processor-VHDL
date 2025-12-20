library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Dynamic_Branch_Prediction is
    Port ( 
            clk    : in std_logic;
            reset  : in std_logic;
            opcode : in  STD_LOGIC_VECTOR (9 downto 0);
            Branch_Executed     : in std_logic;
            PC_Plus_1 : in  STD_LOGIC_VECTOR (31 downto 0);
            Branch_Target : in  STD_LOGIC_VECTOR (11 downto 0);
            Branch_Taken : in  std_logic;
            update_PC_en : out std_logic;
            new_PC : out STD_LOGIC_VECTOR (31 downto 0);
            predict_taken : out std_logic  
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
        update_PC_en <= '0'; 
        new_PC <= (others => '0');
    ELSIF rising_edge(clk) THEN
        update_PC_en <= '0'; 
        if Branch_Executed = '1' THEN

            CASE state IS
                WHEN STRONG_TAKEN =>
                    IF Branch_Taken = '1' THEN
                        state <= STRONG_TAKEN;
                    ELSE
                        state <= WEAK_TAKEN;
                       
                    END IF;
                WHEN WEAK_TAKEN =>
                    IF Branch_Taken = '1' THEN
                        state <= STRONG_TAKEN;
                    ELSE
                        state <= STRONG_NOT_TAKEN;
                      
                    END IF;
                WHEN STRONG_NOT_TAKEN =>
                    IF Branch_Taken = '1' THEN
                        state <= WEAK_NOT_TAKEN;
                        
                    ELSE
                        state <= STRONG_NOT_TAKEN;
                    END IF;
                WHEN WEAK_NOT_TAKEN =>
                   IF Branch_Taken = '1' THEN
                        state <= STRONG_TAKEN;
                        
                    ELSE
                        state <= STRONG_NOT_TAKEN;
                    END IF;
                WHEN OTHERS =>
                    state <= STRONG_TAKEN;
            END CASE; 
        end if;
    END IF;
end process;

process(state, Branch_Executed, Branch_Taken, PC_Plus_1, Branch_Target)
    begin
        -- Default values
        update_PC_en <= '0'; 
        new_PC <= (others => '0');

        if Branch_Executed = '1' then
            CASE state IS
                WHEN STRONG_TAKEN | WEAK_TAKEN =>
                    IF Branch_Taken = '0' THEN
                        update_PC_en <= '1';
                        new_PC <= PC_Plus_1; 
                    END IF;

                WHEN STRONG_NOT_TAKEN | WEAK_NOT_TAKEN =>
                    IF Branch_Taken = '1' THEN
                        update_PC_en <= '1';
                        new_PC <= std_logic_vector(resize(unsigned(Branch_Target), 32));
                    END IF;
                    
                WHEN OTHERS =>
                    null;
            END CASE;
        end if;
    end process;

predict_taken <= 
        '1' when ((opcode(7) = '1' or opcode(6) = '1') and ((state = STRONG_TAKEN ) or (state = WEAK_TAKEN))) else '0';
end arch_dynamic_prediction;