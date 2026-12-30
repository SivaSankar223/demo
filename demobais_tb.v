
`timescale 1ns / 1ps

module bias_adder_tb;

    reg signed [23:0] mac_output;
    reg signed [7:0] bias;

    wire signed [23:0] final_output;

    // Instantiate Bias Adder
    bias_adder uut (

        .mac_output(mac_output),
        .bias(bias),
        .final_output(final_output)

    );

    initial begin

        // Test 1
        mac_output = 22;
        bias = 5;

        #10;

        $display("Test 1: MAC = %0d, Bias = %0d, Output = %0d",
                  mac_output, bias, final_output);

        if (final_output == 27)
            $display("TEST 1 PASSED");
        else
            $display("TEST 1 FAILED");


        // Test 2: Negative bias
        mac_output = 22;
        bias = -3;

        #10;

        $display("Test 2: MAC = %0d, Bias = %0d, Output = %0d",
                  mac_output, bias, final_output);

        if (final_output == 19)
            $display("TEST 2 PASSED");
        else
            $display("TEST 2 FAILED");


        // Test 3: Zero bias
        mac_output = 22;
        bias = 0;

        #10;

        $display("Test 3: MAC = %0d, Bias = %0d, Output = %0d",
                  mac_output, bias, final_output);

        if (final_output == 22)
            $display("TEST 3 PASSED");
        else
            $display("TEST 3 FAILED");

        #10;

        $finish;

    end

endmodule
