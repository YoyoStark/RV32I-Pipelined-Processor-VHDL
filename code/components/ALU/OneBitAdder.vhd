library ieee;
use ieee.std_logic_1164.all;

Entity oneBitAdder Is
	PORT(
		a, b, cin : IN std_logic;
		f, cout  : OUT std_logic
	);
END oneBitAdder;

Architecture oba OF oneBitAdder IS
BEGIN
	f <= a XOR b XOR cin;
	cout <= (a AND b) OR (cin AND (a XOR b));
END oba;
