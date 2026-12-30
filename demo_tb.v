
`timescale 1ns / 1ps

module mac_unit_tb;

    reg clk;
    reg reset;
    reg enable;
    reg clear;

    reg signed [7:0] A;
    reg signed [7:0] B;

    wire signed [23:0] accumulator;

    // Instantiate MAC unit
    mac_unit uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .clear(clear),
        .A(A),
        .B(B),
        .accumulator(accumulator)
    );

    // Generate clock
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        enable = 0;
        clear = 0;
        A = 0;
        B = 0;

        // Reset
        #10;
        reset = 0;

        // First multiplication: 3 * 4 = 12
        A = 3;
        B = 4;
        enable = 1;

        #10;

        // Second multiplication: 2 * 5 = 10
        A = 2;
        B = 5;

        #10;

        enable = 0;

        // Check final result
        #5;

        if (accumulator == 24'sd22)
            $display("TEST PASSED: MAC result = %0d",
                     accumulator);
        else
            $display("TEST FAILED: MAC result = %0d",
                     accumulator);

        // Clear accumulator
        clear = 1;
        #10;
        clear = 0;

        #10;
        $finish;

    end

endmodule
