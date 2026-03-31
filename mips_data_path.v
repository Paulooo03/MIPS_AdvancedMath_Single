module alu_1bit (
output result, co,
input a, b, cin, binv, less, sel1, sel0);
wire bmux, sum, and0, or0;
mux2_1 M1 (bmux, binv, b);
and M2 (and0, a, bmux);
or M3 (or0, a, bmux);
full_adder M4 (sum, co, a, bmux, cin);
mux4_1 M5 (result, and0, or0, sum, less, sel1, sel0);
endmodule

module alu_4bit (
output [3:0] result,
output co,
input [3:0] a, b,
input cin, sel1, sel0, binv,
input [3:0] less);
wire cin1, cin2, cin3;
alu_1bit M1 ( result[0], cin1, a[0], b[0], cin, binv, less[0], sel1, sel0);
alu_1bit M2 ( result[1], cin2, a[1], b[1], cin1, binv, less[1], sel1, sel0);
alu_1bit M3 ( result[2], cin3, a[2], b[2], cin2, binv, less[2], sel1, sel0);
alu_1bit M4 ( result[3], co, a[3], b[3], cin3, binv, less[3], sel1, sel0);
endmodule

module alu_4bit_upper (
output [3:0] result,
output co, set, ovr,
input [3:0] a, b,
input [3:0] less,
input cin, binv, sel1, sel0 );
wire cin1, cin2, cin3,cin4;
alu_1bit M1 ( result[0], cin1, a[0], b[0], cin, binv, less[0], sel1, sel0);
alu_1bit M2 ( result[1], cin2, a[1], b[1], cin1, binv, less[1], sel1, sel0);
alu_1bit M3 ( result[2], cin3, a[2], b[2], cin2, binv, less[2], sel1, sel0);
alu_last_bit M4 ( result[3], cin4, set, a[3], b[3], cin3, binv, less[3], sel1, sel0);
xor M5 (ovr, cin3, cin4);
assign co = cin4;
endmodule

module alu_8bit (
output [7:0] result,
output co,
input [7:0] a, b,
input cin, binv,
input [7:0]less,
input sel1, sel0
);
wire cin1;
alu_4bit M1 ( result[3:0], cin1, a[3:0], b[3:0], cin, binv, less[3:0], sel1, sel0);
alu_4bit M2 ( result[7:4], co, a[7:4], b[7:4], cin1, binv, less[7:4], sel1, sel0);
endmodule

module alu_16bit (
output [15:0] result, output co, input [15:0] a, b,
input cin, binv,
input [15:0] less,
input sel1, sel0);
wire cin1;
alu_8bit M1 ( result[7:0], cin1, a[7:0], b[7:0], cin, binv, less[7:0], sel1, sel0);
alu_8bit M2 ( result[15:8], co, a[15:8], b[15:8], cin1, binv, less[15:8], sel1, sel0);
endmodule

module alu_24bit (
output [23:0] result,
output co,
input [23:0] a, b,
input cin, binv,
input [23:0] less,
input sel1, sel0);
wire cin1;
alu_16bit M1 ( result[15:0], cin1, a[15:0], b[15:0], cin, binv, less[15:0], sel1, sel0);
alu_8bit M2 ( result[23:16], co, a[23:16], b[23:16], cin1, binv, less[23:16], sel1, sel0);
endmodule

module alu_32bit(
    output [31:0] result,
    output co, set, ovr,
    input [31:0] a, b,
    input cin, binv,
    input [31:0] less,
    input sel1, sel0 
);
    wire cin1, cin2;
    // Chain a 24-bit ALU and an 8-bit upper ALU
    alu_24bit M1 (result[23:0], cin1, a[23:0], b[23:0], cin, binv, less[23:0], sel1, sel0);
    // You need an alu_8bit_upper or similar for the last segment to get 'set' and 'ovr'
    alu_4bit M2 (result[27:24], cin2, a[27:24], b[27:24], cin1, binv, less[27:24], sel1, sel0);
    alu_4bit_upper M3 (result[31:28], co, set, ovr, a[31:28], b[31:28], less[31:28], cin2, binv, sel1, sel0);
endmodule

module alu_last_bit (
output result, co, set,
input a, b, cin, binv, less, sel1, sel0);
wire bmux, sum, and0, or0;
mux2_1 M1 (bmux, binv, b);
and M2 (and0, a, bmux);
or M3 (or0, a, bmux);
full_adder M4 (sum, co, a, bmux, cin);
mux4_1 M5 (result, and0, or0, sum, less, sel1, sel0);
assign set = sum;
endmodule

module alu_32bit(
    output [31:0] result,
    output co, set, ovr,
    input [31:0] a, b,
    input cin, binv,
    input [31:0] less,
    input sel1, sel0 
);
    wire cin1, cin2; // FIXED: Added cin2 declaration
    
    alu_24bit M1 (result[23:0], cin1, a[23:0], b[23:0], cin, binv, less[23:0], sel1, sel0);
    alu_4bit M2 (result[27:24], cin2, a[27:24], b[27:24], cin1, binv, less[27:24], sel1, sel0);
    alu_4bit_upper M3 (result[31:28], co, set, ovr, a[31:28], b[31:28], less[31:28], cin2, binv, sel1, sel0);
endmodule

module DRAP_ALU (
    output [31:0] result,
    output co, zero, ovr,
    input [31:0] a, b,
    input cin, binv,
    input sel1, sel0
);
    wire [31:0] less;
    wire set;
    assign less[31:1] = 31'b0;
    
    alu_32bit M1 (result, co, set, ovr, a, b, cin, binv, less, sel1, sel0);
    assign less[0] = set;

    // FIXED: Included result[0] in the NOR gate for a true Zero flag
    assign zero = ~(|result); 
endmodule

module DRAP_datapath_SingleCycle(
    input clk, 
    input rst, 
    output [31:0] PC_out, instr, d_memory,
    output co, zflag, ovr
);
// Wires
wire [31:0] pcout, pcplus4_out, instruction;
wire [31:0] regData1, regData2, regWriteData;
wire [31:0] alu_in2, aluData, dmemory, sign_extend;
wire [4:0]  wr_addr, normal_wr_addr;
wire [31:0] normal_write_data;
wire [31:0] hi_out, lo_out;
wire z, co_wire, ovr_wire;
wire math_en;
wire [3:0] math_op;
wire [31:0] math_result;

// Control Signals
wire RegDst, ALUSrc, memtoReg, RegWrite, memRead, memWrite;
wire Branch, Jump, sel1, sel0, cin, binv;
wire BranchNotEqual, JumpReg, JumpAndLink, mult_en, div_en, mfhi, mflo;

// --- CONTROL UNIT ---
DRAP_ControlUnit_Single CU (
    .opcode(instruction[31:26]), .funct(instruction[5:0]),
    .RegDst(RegDst), .ALUSrc(ALUSrc), .memtoReg(memtoReg), .RegWrite(RegWrite),
    .memRead(memRead), .memWrite(memWrite), .Branch(Branch), .Jump(Jump),
    .BranchNotEqual(BranchNotEqual), .JumpReg(JumpReg), .JumpAndLink(JumpAndLink),
    .mfhi(mfhi), .mflo(mflo)
);

DRAP_StageReg IR_reg (
    .clk(clk), .rst(rst), .en(IRWrite), 
    .d(instruction), // from IROM
    .q(IR_out)       // Feeds into Control Unit, RegFile, etc.
);

// 2. A and B Registers
// Constantly grabs data from RegFile on every clock
DRAP_StageReg A_reg (.clk(clk), .rst(rst), .en(1'b1), .d(regData1), .q(A_out));
DRAP_StageReg B_reg (.clk(clk), .rst(rst), .en(1'b1), .d(regData2), .q(B_out));

// 3. ALUOut Register
// Grabs ALU result at the end of EXECUTE state
DRAP_StageReg ALUOut_reg (.clk(clk), .rst(rst), .en(1'b1), .d(aluData), .q(ALUOut_out));

// 4. Memory Data Register (MDR)
// Grabs Data Memory output at the end of MEM state
DRAP_StageReg MDR_reg (.clk(clk), .rst(rst), .en(1'b1), .d(dmemory), .q(MDR_out));

DRAP_Ifetch M1 (
    .PC_out(pcout), .pcplus4_out(pcplus4_out), 
    .sign_ext_in(sign_extend[29:0]), 
    .instruction(instruction[25:0]),
    .rs_val(regData1), 
    .Br_in(Branch), .Zero_in(z), .jmp(Jump), .rst(rst), .clk(clk),
    .BranchNotEqual(BranchNotEqual), .JumpReg(JumpReg),
    .PCWrite(1'b1) // Always 1 in single-cycle
);

DRAP_Irom M3 (
    .iROMdata(instruction), 
    .address(pcout[6:0]), 
    .clk(clk)
);

DRAP_regFile M4 (
    .clk(clk), .rst(rst), .wr_en(RegWrite), 
    .r_addr1(instruction[25:21]), 
    .r_addr2(instruction[20:16]), 
    .w_addr(wr_addr), 
    .w_data(regWriteData), 
    .r_data1(regData1), .r_data2(regData2)
);

assign normal_wr_addr = RegDst ? instruction[15:11] : instruction[20:16];
assign wr_addr = JumpAndLink ? 5'd31 : normal_wr_addr;


MUX32BIT_2TO1 M6 (
    .out(alu_in2), 
    .in0(B_out), 
    .in1(sign_extend), 
    .sel(ALUSrc)
);

DRAP_sign_xtnd M7 (
    .signExtend(sign_extend), 
    .instr(instruction[15:0])
);

assign alu_in2 = ALUSrc ? sign_extend : regData2;

DRAP_ALU M8 (
    .result(aluData), .co(co), .zero(z), .ovr(ovr), 
    .a(A_out), .b(alu_in2), .cin(cin), .binv(binv), .sel1(sel1), .sel0(sel0)
);

DRAP_MultDiv M_MultDiv (
    .clk(clk), .rst(rst),
    .a(A_out), .b(B_out),
    .mult_en(mult_en), .div_en(div_en),
    .hi(hi_out), .lo(lo_out)
);

DRAP_AdvancedMath M_AdvMath (
    .a(regData1), 
    .math_op(math_op), 
    .math_en(math_en), 
    .result(math_result)
);

DRAP_Dmemory M9 (
    .data_out(dmemory), .data_in(regData2), .address(aluData[6:0]), // Changed to B_out and ALUOut_out
    .clk(clk), .write(memWrite), .read(memRead)
);

MUX32BIT_2TO1 M10 (
    .out(normal_write_data), 
    .in0(ALUOut_out),        // Changed to ALUOut_out
    .in1(MDR_out),           // Changed to MDR_out
    .sel(memtoReg)
);

DRAP_ALUControl ALU_Ctrl (
    .opcode(instruction[31:26]), .funct(instruction[5:0]),
    .sel1(sel1), .sel0(sel0), .binv(binv), .cin(cin),
    .mult_en(mult_en), .div_en(div_en),
    .math_en(math_en), .math_op(math_op)
);

// --- NEW: JAL Write Data Mux ---
// Forces the write data to be PC+4 if JumpAndLink is active
assign normal_write_data = math_en  ? math_result : 
                           mfhi     ? hi_out :
                           mflo     ? lo_out :
                           memtoReg ? dmemory : 
                                      aluData;

assign regWriteData = JumpAndLink ? pcplus4_out : normal_write_data;

assign zflag = z;
assign co = co_wire;
assign ovr = ovr_wire;
assign instr = instruction;
assign d_memory = dmemory;
assign PC_out = pcout;

endmodule

module DRAP_Dmemory (
    output [31:0] data_out,
    input  [31:0] data_in,
    input  [6:0]  address,
    input         clk,
    input         write,
    input         read  // Added to match the 6 ports in your datapath
);

    // Memory array: 128 words, 32 bits wide
    reg [31:0] Dmemory [127:0];

    // Asynchronous read: continuously outputs the data at the given address.
    // (In simple datapaths, it's safe to ignore the 'read' signal for the output, 
    // since the MemtoReg mux decides whether we actually care about this data).
    assign data_out = Dmemory[address];

    // Synchronous write
    always @ (posedge clk) begin
        if (write) begin
            Dmemory[address] <= data_in; // Using non-blocking (<=) for memory writes is best practice
        end
    end

endmodule

module DRAP_CORDIC_SingleCycle (
    input  signed [31:0] angle_in,  // Target angle in radians (16.16 fixed-point)
    output reg signed [31:0] sin_out, // Sine result (16.16 fixed-point)
    output reg signed [31:0] cos_out  // Cosine result (16.16 fixed-point)
);

    // Variables for the combinational loop
    reg signed [31:0] x, y, z;
    reg signed [31:0] x_next, y_next;
    integer i;

    // Small LUT for the specific rotation angles: atan(2^-i) in 16.16 fixed-point
    function [31:0] atan_val;
        input integer index;
        case (index)
            0:  atan_val = 32'd51471; // atan(1)
            1:  atan_val = 32'd30385; // atan(0.5)
            2:  atan_val = 32'd16054; // atan(0.25)
            3:  atan_val = 32'd8149;  // atan(0.125)
            4:  atan_val = 32'd4090;  // atan(0.0625)
            5:  atan_val = 32'd2047;  // ...
            6:  atan_val = 32'd1023;
            7:  atan_val = 32'd511;
            8:  atan_val = 32'd255;
            9:  atan_val = 32'd127;
            10: atan_val = 32'd63;
            11: atan_val = 32'd31;
            12: atan_val = 32'd15;
            13: atan_val = 32'd7;
            14: atan_val = 32'd3;
            15: atan_val = 32'd1;
            default: atan_val = 32'd0;
        endcase
    endfunction

    always @(*) begin
        // Initial values
        // x starts at ~0.60725 (the CORDIC gain scaling factor) in 16.16 format
        x = 32'd39797; 
        y = 32'd0;
        z = angle_in;

        // Unrolled combinational loop: 16 iterations for 16-bit precision
        for (i = 0; i < 16; i = i + 1) begin
            // Arithmetic right shift (>>>) preserves the sign bit
            if (z >= 0) begin
                // Target angle is higher, rotate counter-clockwise (+)
                x_next = x - (y >>> i);
                y_next = y + (x >>> i);
                z = z - atan_val(i);
            end else begin
                // Target angle is lower, rotate clockwise (-)
                x_next = x + (y >>> i);
                y_next = y - (x >>> i);
                z = z + atan_val(i);
            end
            x = x_next;
            y = y_next;
        end

        // Output the final rotated coordinates
        cos_out = x;
        sin_out = y;
    end
endmodule

module DRAP_Hardware_Sqrt (
    input  [31:0] a,         // 32-bit input
    output reg [15:0] result // 16-bit square root
);
    reg [31:0] temp_val;
    reg [15:0] temp_res;
    integer i;

    always @(*) begin
        temp_res = 16'b0;
        
        // Unrolling the binary search algorithm 16 times for hardware.
        for (i = 15; i >= 0; i = i - 1) begin
            // Guess the next bit by setting the i-th bit to 1 using a shift operator
            temp_val = temp_res | (1 << i); 
            
            // If our guess squared is less than or equal to the input 'a'
            if ( (temp_val * temp_val) <= a ) begin
                // Keep the 1 in this bit position
                temp_res = temp_val; 
            end
        end
        
        result = temp_res;
    end
endmodule

module DRAP_AdvancedMath ( //Look up table style due to hardware limitation
    input [31:0] a,          // Source register ($rs)
    input [3:0] math_op,     // Operation selector from ALU Control
    input math_en,           // Enable signal
    output reg [31:0] result
);

    wire signed [31:0] cordic_sin, cordic_cos;

    // Instantiate the single-cycle CORDIC
    DRAP_CORDIC_SingleCycle M_CORDIC (
        .angle_in(a),
        .sin_out(cordic_sin),
        .cos_out(cordic_cos)
    );
    
    // Wires to catch the continuously computed answers
    wire signed [31:0] cordic_sin;
    wire signed [31:0] cordic_cos;
    wire [15:0]        hw_sqrt;

    // Instantiate the Unrolled Binary Search for Square Root
    DRAP_Hardware_Sqrt M_SQRT (
        .a(a), 
        .result(hw_sqrt)
    );
    
    always @(*) begin
        if (math_en) begin
            case (math_op)
                // ----------------------------------------------------
                // COMPUTED IN HARDWARE (No LUTs)
                // ----------------------------------------------------
                4'h0: result = cordic_sin;               // SINE (from CORDIC)
                
                4'h1: result = cordic_cos;               // COSINE (from CORDIC)
                
                4'h2: result = cordic_sin / cordic_cos;  // TANGENT (Combinational division)
                
                4'h6: result = {hw_sqrt, 16'b0};         // SQRT (Shifted to 16.16 format)

                // ----------------------------------------------------
                // FALLBACK LUTS (Require specialized hardware to unroll)
                // ----------------------------------------------------
                4'h3: begin // ARCSINE (Requires CORDIC in 'Vectoring' Mode)
                    case (a[7:0])
                        8'd0:   result = 32'h0000_0000; // asin(0.0) = 0
                        8'd50:  result = 32'h001E_0000; // asin(0.5) = 30.0
                        8'd100: result = 32'h005A_0000; // asin(1.0) = 90.0
                        default: result = 32'h0000_0000;
                    endcase
                end

                4'h4: begin // ARCCOSINE
                    case (a[7:0])
                        8'd0:   result = 32'h005A_0000; // acos(0.0) = 90.0
                        8'd50:  result = 32'h003C_0000; // acos(0.5) = 60.0
                        8'd100: result = 32'h0000_0000; // acos(1.0) = 0.0
                        default: result = 32'h0000_0000;
                    endcase
                end

                4'h5: begin // ARCTANGENT
                    case (a[7:0])
                        8'd0:   result = 32'h0000_0000; // atan(0.0) = 0.0
                        8'd100: result = 32'h002D_0000; // atan(1.0) = 45.0
                        default: result = 32'h0000_0000;
                    endcase
                end

                4'h7: begin // NATURAL LOG (Requires Taylor Series Unrolling)
                    case (a[7:0])
                        8'd1:   result = 32'h0000_0000; // ln(1)  = 0.0
                        8'd2:   result = 32'h0000_B172; // ln(2)  = 0.693
                        8'd10:  result = 32'h0002_4D76; // ln(10) = 2.302
                        8'd100: result = 32'h0004_9AEB; // ln(100)= 4.605
                        default: result = 32'h0000_0000;
                    endcase
                end

                4'h8: begin // BASE 10 LOG 
                    case (a[7:0])
                        8'd1:   result = 32'h0000_0000; // log10(1)   = 0.0
                        8'd10:  result = 32'h0001_0000; // log10(10)  = 1.0
                        8'd100: result = 32'h0002_0000; // log10(100) = 2.0
                        default: result = 32'h0000_0000;
                    endcase
                end

                default: result = 32'b0;
            endcase
        end else begin
            result = 32'b0;
        end
    end
endmodule

module DRAP_Ifetch(
    output [31:0] PC_out,
    output [31:0] pcplus4_out, // NEW: Export PC+4 for the JAL instruction
    input [29:0] sign_ext_in, 
    input [25:0] instruction,
    input [31:0] rs_val,       // NEW: Import regData1 for the JR instruction
    input Br_in, Zero_in, jmp, rst, clk,
    input BranchNotEqual,      // NEW: Control signal for BNE
    input JumpReg,              // NEW: Control signal for JR
    input PCWrite              // <--- NEW: Add this
);

wire [31:0] pcout, pcplus4, shl2, cond_br, jmp_addr;
wire [31:0] tmp1, next_pc, tmp2;
wire w1, actual_zero;

assign PC_out = pcout;
assign pcplus4_out = pcplus4; // Exporting PC+4 to the datapath

// Change 1'b1 to PCWrite
DRAP_PC M1(pcout, tmp2, PCWrite, rst, clk);
DRAP_IFETCH_ADDER M2(pcplus4, pcout, 32'h4);
DRAP_shiftl2 M3(shl2, sign_ext_in[29:0]);
DRAP_IFETCH_ADDER M4(cond_br, pcplus4, shl2);

// --- NEW: BNE Logic ---
// If BranchNotEqual is high, we invert the Zero flag. 
// This allows the AND gate to trigger the branch when Zero is 0.
assign actual_zero = BranchNotEqual ? ~Zero_in : Zero_in;
and M6(w1, Br_in, actual_zero);

Ifetch_mux1 M5(tmp1, pcplus4, cond_br, w1);
Ifetch_sh2 M7(jmp_addr, instruction, pcplus4[31:28]); 

// Standard Jump Mux
Ifetch_mux1 M8(next_pc, tmp1, jmp_addr, jmp);

// --- NEW: JR Logic ---
// Selects between the normal next PC (branch/jump/PC+4) and the value inside $rs
Ifetch_mux1 M9(tmp2, next_pc, rs_val, JumpReg);

endmodule

module DRAP_ALUControl (
    input [5:0] opcode,
    input [5:0] funct,
    output reg sel1, sel0, binv, cin, mult_en, div_en,
    output reg math_en,          // NEW: Enables the advanced math unit
    output reg [3:0] math_op     // NEW: Tells math unit what to do
);
    always @(*) begin
        // Defaults
        sel1 = 0; sel0 = 0; binv = 0; cin = 0; 
        mult_en = 0; div_en = 0; math_en = 0; math_op = 4'h0;

        case (opcode)
            6'h00: begin // R-Type
                case (funct)
                    6'h18: mult_en = 1; // mult
                    6'h1A: div_en = 1;  // div
                    6'h2A: begin        // slt
                        sel1 = 1; sel0 = 1; binv = 1; cin = 1;
                    end
                    // --- NEW ADVANCED MATH FUNCT CODES ---
                    6'h30: begin math_en = 1; math_op = 4'h0; end // sin
                    6'h31: begin math_en = 1; math_op = 4'h1; end // cos
                    6'h32: begin math_en = 1; math_op = 4'h2; end // tan
                    6'h33: begin math_en = 1; math_op = 4'h3; end // asin
                    6'h34: begin math_en = 1; math_op = 4'h4; end // acos
                    6'h35: begin math_en = 1; math_op = 4'h5; end // atan
                    6'h36: begin math_en = 1; math_op = 4'h6; end // sqrt
                    6'h37: begin math_en = 1; math_op = 4'h7; end // ln
                    6'h38: begin math_en = 1; math_op = 4'h8; end // log10
                endcase
            end
            6'h08: begin sel1 = 1; sel0 = 0; binv = 0; cin = 0; end // ADDI
            6'h0C: begin sel1 = 0; sel0 = 0; binv = 0; cin = 0; end // ANDI
            6'h0D: begin sel1 = 0; sel0 = 1; binv = 0; cin = 0; end // ORI
            6'h05: begin sel1 = 1; sel0 = 0; binv = 1; cin = 1; end // BNE
            default: ; 
        endcase
    end
endmodule

module DRAP_StageReg #(parameter WIDTH = 32) (
    input clk,
    input rst,
    input en, // Enable signal (used mainly for the Instruction Register)
    input [WIDTH-1:0] d,
    output reg [WIDTH-1:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst) 
            q <= 0;
        else if (en) 
            q <= d;
    end
endmodule

module DRAP_IFETCH_ADDER(sum, op1, op2);
parameter B = 32; //data bits
output [B-1: 0] sum;
input [B-1: 0] op1, op2;
assign sum = op1 + op2;
endmodule

module DRAP_Imemory (data_out, data_in, address, clk, write);
parameter B = 32; //data bits
parameter W = 7; //address bits. 7 = 2**7 = 128 word memory
output [B-1: 0] data_out;
input [B-1: 0] data_in;
input [W-1: 0] address;
input clk, write;
reg [B-1: 0] Imemory [2**W-1: 0];
assign data_out = Imemory[address];
always @ (posedge clk)
if (write) Imemory[address] = data_in;
endmodule

module DRAP_Irom (
    output reg [31:0] iROMdata, 
    input wire [6:0] address, 
    input wire clk
);
    reg [6:0] addr;
    always @(posedge clk) addr <= address;

    always @(*) begin
        case (addr)
            // ----------------------------------------------------
            // TEST 1: SQUARE ROOT
            // ----------------------------------------------------
            // addi $1, $0, 100 -> Load decimal 100 into register 1
            7'h00 : iROMdata = 32'h20010064; 
            
            // sqrt $2, $1 -> Custom R-Type: op=0, rs=1, rt=0, rd=2, funct=0x36
            // Assuming your ALU Decoder routes funct 0x36 to math_op 4'h6 (SQRT)
            7'h04 : iROMdata = 32'h00201036; 

            // ----------------------------------------------------
            // TEST 2: CORDIC SINE & COSINE
            // ----------------------------------------------------
            // addi $3, $0, 51471 -> Load 51471 into $3
            // (In 16.16 fixed-point, 51471 is ~0.785 radians, which is 45 degrees)
            7'h08 : iROMdata = 32'h2003C90F; 
            
            // sin $4, $3 -> Custom R-Type: op=0, rs=3, rt=0, rd=4, funct=0x30
            // Assuming your ALU Decoder routes funct 0x30 to math_op 4'h0 (SIN)
            7'h0C : iROMdata = 32'h00602030; 
            
            // cos $5, $3 -> Custom R-Type: op=0, rs=3, rt=0, rd=5, funct=0x31
            // Assuming your ALU Decoder routes funct 0x31 to math_op 4'h1 (COS)
            7'h10 : iROMdata = 32'h00602831; 

            // ----------------------------------------------------
            // HALT
            // ----------------------------------------------------
            // j to 7'h14 (Infinite loop to end program)
            7'h14 : iROMdata = 32'h08000005; 
            
            default: iROMdata = 32'h00000000; // NOP
        endcase
    end
endmodule

module DRAP_PC(PC_out, PC_in, PC_load, rst, clk);
parameter B = 32; //data bits
output [B-1: 0] PC_out;
input [B-1: 0] PC_in;
input PC_load, rst, clk;
reg [B-1: 0] tmp;
always @ (posedge clk, posedge rst)
if (rst)
tmp <= 0;
else
if (PC_load) tmp <= PC_in;
assign PC_out = tmp;
endmodule

module DRAP_regFile
#(
parameter B = 32, //number of bits
W = 5 //number of address bits
)
(input wire clk,
input wire rst, wr_en,
input wire [W-1:0] r_addr1, r_addr2, w_addr,
input wire [B-1:0] w_data,
output wire [B-1:0] r_data1, r_data2);
reg [B-1:0] array_reg [2**W-1:0];// = 32'b00000000_00000000_00000000_00000000;
always @(posedge clk, posedge rst)
if (rst)
begin
array_reg[5'b00000] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00001] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00010] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00011] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00100] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00101] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00110] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b00111] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01000] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01001] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01010] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01011] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01100] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01101] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01110] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b01111] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10000] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10001] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10010] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10011] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10100] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10101] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10110] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b10111] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11000] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11001] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11010] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11011] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11100] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11101] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11110] <= 32'b00000000_00000000_00000000_00000000;
array_reg[5'b11111] <= 32'b00000000_00000000_00000000_00000000;
end
else
if (wr_en)
array_reg[w_addr] <=w_data;
// read operation
assign r_data1 = array_reg[r_addr1];
assign r_data2 = array_reg[r_addr2];
endmodule

module DRAP_shiftl2(shl2,sign_ext);
output [31:0] shl2;
input [29:0] sign_ext;
assign shl2 = {sign_ext[29:0],2'b0};
endmodule

module DRAP_sign_xtnd(signExtend, instr);
output [31:0] signExtend;
input [15:0] instr;
reg [31:0] tmp;
always @*
if (instr[15]) tmp = {16'b11111111_11111111,instr};
else tmp = {16'b00000000_00000000,instr};
assign signExtend = tmp;
endmodule

// MODULE full_adder.v
// sum = a b' c' + a' b cin' + a b cin + a' b' cin
// cout = a b + a cin + b cin
module full_adder (
output sum, co,
input a, bmux, cin);
wire co1, co2, co3, x_or, x_nor, cin_n, sum1, sum2;
// sum
xor M1 (x_or, a, bmux);
xnor M2 (x_nor, a, bmux);
not M3 (cin_n, cin);
and M4 (sum1, cin_n, x_or);
and M5 (sum2, cin, x_nor);
or M6(sum, sum1, sum2);
// cout
and M7 (co1, a, bmux);
and M8 (co2, a, cin);
and M9 (co3, bmux, cin);
or M10 (co, co1, co2, co3);
endmodule

module Ifetch_mux1(mux_out1, op0, op1, sel);
parameter B = 32; //data bits
output [B-1: 0] mux_out1;
input [B-1: 0] op0, op1;
input sel;
reg [B-1:0] tmp;
always @ (sel, op0, op1)
if (sel) tmp = op1;
else tmp = op0;
assign mux_out1 = tmp;
endmodule

module Ifetch_sh2(sh2_out, instr_in, PCplus4);
output [31: 0] sh2_out;
input [25: 0] instr_in; // from address portion of instruction
input [3: 0] PCplus4;
assign sh2_out = {PCplus4,instr_in,2'b00};
endmodule

module mux2_1 (
output bmux,
input binv, b);
wire w1, w2, binv_n, bn;
not M1 (bn, b);
not M2 (binv_n, binv);
and M3 (w1, b, binv_n);
and M4 (w2, bn, binv);
or M5 (bmux, w1, w2);
endmodule

module mux4_1 (
output result,
input and0, or0, sum, less, sel1, sel0);
wire sel1n, sel0n, mux0, mux1, mux2;
not M1 (sel1n, sel1);
not M2 (sel0n, sel0);
and M3 (mux0, and0, sel1n, sel0n);
and M4 (mux1, or0, sel1n, sel0);
and M5 (mux2, sum, sel1, sel0n);
and M6 (mux3, less, sel1, sel0);
or M7 (result, mux0, mux1, mux2, mux3);
endmodule

module mux5bit_2to1(muxout, op0, op1, sel);
    output [4:0] muxout;
    input [4:0] op0, op1;
    input sel;
    
    // Change to a simple continuous assignment
    assign muxout = sel ? op1 : op0;
endmodule

module MUX32BIT_2TO1 (
    output [31:0] out,
    input  [31:0] in0,
    input  [31:0] in1,
    input         sel
);

    // If sel is 1, output in1. If sel is 0, output in0.
    assign out = sel ? in1 : in0;

endmodule

module DRAP_MultDiv(
    input clk,
    input rst,
    input [31:0] a,       // regData1 ($rs)
    input [31:0] b,       // regData2 ($rt)
    input mult_en,        // Control signal for multiply
    input div_en,         // Control signal for divide
    output reg [31:0] hi, // HI register output
    output reg [31:0] lo  // LO register output
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            hi <= 32'b0;
            lo <= 32'b0;
        end else if (mult_en) begin
            // 64-bit result split into HI and LO
            {hi, lo} <= a * b; 
        end else if (div_en && b != 0) begin
            // Protect against divide-by-zero
            lo <= a / b;       // Quotient
            hi <= a % b;       // Remainder
        end
    end

endmodule

module DRAP_StageReg #(parameter WIDTH = 32) (
    input clk,
    input rst,
    input en, // Enable signal (used mainly for the Instruction Register)
    input [WIDTH-1:0] d,
    output reg [WIDTH-1:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst) 
            q <= 0;
        else if (en) 
            q <= d;
    end
endmodule
