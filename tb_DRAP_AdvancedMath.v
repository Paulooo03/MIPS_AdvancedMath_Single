`timescale 1ns / 1ps

module tb_DRAP_AdvancedMath;

    // 1. Declare testbench signals (Hardware)
    reg [31:0]  tb_a;
    reg [3:0]   tb_math_op;
    reg         tb_math_en;
    wire [31:0] tb_result;

    // 2. Declare simulation-only 'real' variables for human-readable decimals
    real real_result;
    real real_cordic_x;
    real real_cordic_y;
    real real_input_a;

    // 3. Instantiate the Unit Under Test (UUT)
    DRAP_AdvancedMath UUT (
        .a(tb_a),
        .math_op(tb_math_op),
        .math_en(tb_math_en),
        .result(tb_result)
    );

    // 4. Continuous conversion block (16.16 Fixed-Point to Real Float)
    // This translates the raw binary hardware signals into human decimals
    always @(*) begin
        // The hardware outputs are 16.16 fixed-point, so we divide by 65536.0
        real_result   = $itor($signed(tb_result)) / 65536.0;
        real_cordic_x = $itor($signed(UUT.M_CORDIC.x)) / 65536.0;
        real_cordic_y = $itor($signed(UUT.M_CORDIC.y)) / 65536.0;
        
        // For the input, depending on the test, it's either an integer or fixed-point
        if (tb_math_op == 4'h0 || tb_math_op == 4'h1) 
            real_input_a = $itor($signed(tb_a)) / 65536.0; // Radians for CORDIC
        else 
            real_input_a = $itor($signed(tb_a));           // Standard integer for others
    end

    // 5. Define the test sequence
    initial begin
        // WAVEFORM SETUP
        $dumpfile("math_test.vcd");
        $dumpvars(0, tb_DRAP_AdvancedMath);

        // CONSOLE TABLE SETUP
        $display("\n=======================================================================================================================");
        $display(" TIME | EN | OP | INPUT (Real) | RESULT (Hex) | RESULT (Float) || CORDIC_X (Cos Float) | CORDIC_Y (Sin Float)");
        $display("=======================================================================================================================");
        
        // $monitor prints automatically whenever any of these variables change.
        // We use %f to format the 'real' variables as floating point numbers with 4 decimal places.
        $monitor("%4t  |  %b |  %h |   %10.4f |     %8h |       %8.4f ||               %8.4f |               %8.4f", 
                 $time, tb_math_en, tb_math_op, real_input_a, tb_result, real_result, real_cordic_x, real_cordic_y);

        // -----------------------------------------------------------------
        // RUN TESTS
        // -----------------------------------------------------------------
        
        // Initialize Inputs
        tb_a = 0;
        tb_math_op = 0;
        tb_math_en = 0;
        #10;

        // TEST 1: Square Root (Input: 100 -> Expected Float: 10.0000)
        tb_math_en = 1'b1;
        tb_a = 32'd100;
        tb_math_op = 4'h6; 
        #10;

        // TEST 2: CORDIC Sine (Input: ~0.785 rads (45 deg) -> Expected Float: ~0.7071)
        tb_a = 32'd51471;
        tb_math_op = 4'h0;
        #10;

        // TEST 3: CORDIC Cosine (Input: ~0.785 rads (45 deg) -> Expected Float: ~0.7071)
        tb_math_op = 4'h1;
        #10;

        // TEST 4: LUT Fallback Arcsine (Input: 50 -> Expected Float: 30.0000)
        tb_a = 32'd50;
        tb_math_op = 4'h3;
        #10;

        // TEST 5: LUT Fallback Natural Log / ln (Input: 10 -> Expected Float: ~2.302)
        tb_a = 32'd10;
        tb_math_op = 4'h7;
        #10;

        // TEST 6: LUT Fallback Base 10 Log (Input: 100 -> Expected Float: 2.0000)
        tb_a = 32'd100;
        tb_math_op = 4'h8;
        #10;

        // TEST 7: Math Enable Disabled (Expected Result: 0.0000)
        tb_math_en = 1'b0;
        #10;

        $display("=======================================================================================================================\n");
        $finish;
    end
endmodule