LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY register_file IS
    generic (
        Address_bits : integer := 18;
        Data_width   : integer := 32;
        Reg_number   : integer := 8
    );
    PORT(
        clk, rst : IN STD_LOGIC;
        -- Write ports
        WrEn1, WrEn2 : IN STD_LOGIC;
        WrAddr1, WrAddr2 : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        WrData1, WrData2 : IN STD_LOGIC_VECTOR(Data_width-1 DOWNTO 0);
        -- read ports
        RdAddr1, RdAddr2 : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        RdData1, RdData2 : OUT STD_LOGIC_VECTOR(Data_width-1 DOWNTO 0);

        DBG_R0 : out std_logic_vector(31 downto 0);
        DBG_R1 : out std_logic_vector(31 downto 0);
        DBG_R2 : out std_logic_vector(31 downto 0);
        DBG_R3 : out std_logic_vector(31 downto 0);
        DBG_R4 : out std_logic_vector(31 downto 0);
        DBG_R5 : out std_logic_vector(31 downto 0);
        DBG_R6 : out std_logic_vector(31 downto 0);
        DBG_R7 : out std_logic_vector(31 downto 0)
    );
END register_file;

ARCHITECTURE register_file1 OF register_file IS
    TYPE reg_array IS ARRAY(0 TO Reg_number-1) OF STD_LOGIC_VECTOR(Data_width-1 DOWNTO 0);
    SIGNAL Mem : reg_array := (others => (others => '0'));
BEGIN
    process(clk, rst)
    begin
        if rst = '1' then
            Mem <= (others => (others => '0'));
        else
            if  rising_edge(clk) then
                if WrEn1 = '1' then
                    Mem(to_integer(unsigned(WrAddr1))) <= WrData1;
                end if;
                if WrEn2 = '1' then
                    Mem(to_integer(unsigned(WrAddr2))) <= WrData2;
                end if;
            end if;
        end if;
    end process;

    -- port 1 read
   process(RdAddr1, WrEn1, WrAddr1, WrData1, WrEn2, WrAddr2, WrData2, Mem)
    begin
        if (WrEn1 = '1') and (WrAddr1 = RdAddr1) then
            RdData1 <= WrData1; -- Forward from Write Port 1
        elsif (WrEn2 = '1') and (WrAddr2 = RdAddr1) then
            RdData1 <= WrData2; -- Forward from Write Port 2
        else
            RdData1 <= Mem(to_integer(unsigned(RdAddr1))); -- Normal Read
        end if;
    end process;

    -- Port 2 Read
    process(RdAddr2, WrEn1, WrAddr1, WrData1, WrEn2, WrAddr2, WrData2, Mem)
    begin
        if (WrEn1 = '1') and (WrAddr1 = RdAddr2) then
            RdData2 <= WrData1; -- Forward from Write Port 1
        elsif (WrEn2 = '1') and (WrAddr2 = RdAddr2) then
            RdData2 <= WrData2; -- Forward from Write Port 2
        else
            RdData2 <= Mem(to_integer(unsigned(RdAddr2))); -- Normal Read
        end if;
    end process;

    -- Debug outputs
    DBG_R0 <= Mem(0);
    DBG_R1 <= Mem(1);
    DBG_R2 <= Mem(2);
    DBG_R3 <= Mem(3);
    DBG_R4 <= Mem(4);
    DBG_R5 <= Mem(5);
    DBG_R6 <= Mem(6);
    DBG_R7 <= Mem(7);
    
END register_file1;
