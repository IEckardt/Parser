# Principles of Programming Languages - Parser Project

This project is a basic parser and lexer that reads for Python-style syntax. It's made in ANTLR.

The team is a one man, just me, Isaac Eckardt.

This project requires Java JDK and the ANTLR parse library installed. I used Java 21.0.12.1 and ANTLR 4.13.2.<br>
Also, I used PowerShell on Windows, and can't speak to the process of running this on a different OS.

To run the parser:
1. Install the project files.
2. Open your PowerShell terminal and navigate to the folder containing the g4 file.
3. In terminal, assuming you have antlr4, grun, and CLASSPATH configured, you can paste these commands, replacing input.py with your desired program to parse:<br>
"antlr4 CMPSC4450_Deliverable3_iebd6.g4<br>
javac CMPSC4450_Deliverable3_iebd6*.java<br>
grun CMPSC4450_Deliverable3_iebd6 program -gui input.py"<br><br>

If you don't have those, you can use the direct path to the ANTLR jar if you know its location:<br>
java -jar <path-to-antlr-4.13.2-complete.jar> CMPSC4450_Deliverable3_iebd6.g4<br>
javac -cp ".;<path-to-antlr-4.13.2-complete.jar>" CMPSC4450_Deliverable3_iebd6*.java<br>
java -cp ".;<path-to-antlr-4.13.2-complete.jar>" org.antlr.v4.gui.TestRig CMPSC4450_Deliverable3_iebd6 program -gui input.py<br><br>

This should open the parse tree in a visual GUI.
Video demo: https://www.youtube.com/watch?v=5E7Y9GXKKy8
