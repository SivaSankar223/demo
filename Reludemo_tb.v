
`timescale 1ns / 1ps

module relu_tb;

    // Testbench inputs
    reg signed [23:0] relu_input;

    // Testbench output
    wire signed [23:0] relu_output;

    // Instantiate ReLU module
    relu uut (

        .relu_input(relu_input),
        .relu_output(relu_output)

    );

    initial begin

        // Test 1: Positive input
        relu_input = 27;

        #10;

        $display("Test 1: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 27)
            $display("TEST 1 PASSED");
        else
            $display("TEST 1 FAILED");


        // Test 2: Negative input
        relu_input = -5;

        #10;

        $display("Test 2: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 0)
            $display("TEST 2 PASSED");
        else
            $display("TEST 2 FAILED");


        // Test 3: Zero input
        relu_input = 0;

        #10;

        $display("Test 3: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 0)
            $display("TEST 3 PASSED");
        else
            $display("TEST 3 FAILED");


        // Test 4: Larger positive input
        relu_input = 100;

        #10;

        $display("Test 4: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 100)
            $display("TEST 4 PASSED");
        else
            $display("TEST 4 FAILED");


        // Test 5: Larger negative input
        relu_input = -100;

        #10;

        $display("Test 5: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 0)
            $display("TEST 5 PASSED");
        else
            $display("TEST 5 FAILED");


        // Test 6: Negative input close to zero
        relu_input = -1;

        #10;

        $display("Test 6: Input = %0d, Output = %0d",
                  relu_input, relu_output);

        if (relu_output == 0)
            $display("TEST 6 PASSED");
        else
            $display("TEST 6 FAILED");


        #10;

        $finish;

    end

endmodule
