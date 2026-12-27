module SIMCOMP1 (
  input clock,
  output reg [10:0] PC,
  output reg [10:0] MAR,
  output reg [15:0] IR,
  output reg [15:0] MBR,
  output reg [15:0] AC,
  output reg [15:0] r
);
  reg [15:0] Memory [0:63];
  reg [2:0] state;
  reg ZF, CF, OF, NF; // Flags
  reg M; // Mode bit

  parameter load = 4'b0001,
            store = 4'b0010,
            add = 4'b0011,
            sub = 4'b0100,
            mul = 4'b0101,
            div = 4'b0110,
            branch = 4'b0111,
            BRZ = 4'b1000;

  initial begin
    // Program
    Memory[0] = 16'h180A;  // Load [10]
    Memory[1] = 16'h580B;  // Mul [11]
    Memory[2] = 16'h3005;  // Add 5
    Memory[3] = 16'h280C;  // Sub [12]
    // Data
    Memory[10] = 16'h0009;  // Data at memory address 10: 9
    Memory[11] = 16'hFFFC;  // Data at memory address 11: -4
    Memory[12] = 16'h0000;  // Data at memory address 12: 0

    // Set the program counter at the start of the program
    PC = 0;
    state = 0;
  end

  always @(posedge clock) begin
    case (state)
      0: begin
        MAR <= PC;
        state <= 1;
      end

      1: begin
        IR <= Memory[MAR];
        PC <= PC + 1;
        state <= 2;
      end

      2: begin
        M <= IR[11];
        MAR <= IR[10:0];
        state <= 3;
      end

      3: begin
        if (M == 1) begin
          if (IR[15:12] == store)
            MBR <= AC;
          else
            MBR <= Memory[MAR];
        end else begin
          if (IR[15:12] == store)
            MBR <= AC;
          else
            MBR <= {IR[10], IR[10], IR[10], IR[10], IR[10], IR[10:0]};
        end
        state <= 4;
      end

      4: begin
        state <= 0;
        
        case (IR[15:12])
          load: begin
            AC <= MBR;
            if (IR[10:0] == 0)
              ZF <= 1;
            else
              ZF <= 0;
          end

          add: begin
            if (IR[10:0] == 0)
              ZF <= 1;
            else
              ZF <= 0;
            {CF, AC} <= AC + MBR;
            OF <= (CF != AC[15]);
            NF <= (OF != 1 && AC[15] == 1);
            if (AC == 0)
              ZF <= 1;
            else
              ZF <= 0;
          end

          sub: begin
            if (IR[10:0] == 0)
              ZF <= 1;
            else
              ZF <= 0;
            {CF, AC} <= AC - MBR;
            OF <= (CF != AC[15]);
            NF <= (OF != 1 && AC[15] == 1);
            if (AC == 0)
              ZF <= 1;
            else
              ZF <= 0;
          end

          mul: begin
            if (IR[10:0] == 0)
              ZF <= 1;
            else
              ZF <= 0;
            {r, AC} <= AC * MBR;
            OF <= (CF != AC[15]);
            NF <= (OF != 1 && AC[15] == 1);
            if (AC == 0)
              ZF <= 1;
            else
              ZF <= 0;
          end

          div: begin
            if (MBR == 0) begin
              // Division by zero error
              // Handle the error condition here
            end else begin
              AC <= AC / MBR;
            end
          end

          branch: begin
            PC <= MBR;
          end

          BRZ: begin
            if (ZF == 1)
              PC <= MBR;
          end
        endcase
      end
    endcase

    // Output register value
    r <= AC;
  end
endmodule
