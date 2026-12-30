
`timescale 1ns / 1ps

module memory_tb;

    // Common clock and reset
    reg clk;
    reg reset;

    // Input memory controls
    reg input_write_enable;
    reg input_read_enable;
    reg input_address;
    reg signed [7:0] input_data_in;

    wire signed [7:0] input_data_out;

    // Weight memory controls
    reg weight_write_enable;
    reg weight_read_enable;
    reg weight_address;
    reg signed [7:0] weight_data_in;

    wire signed [7:0] weight_data_out;

    // Input Memory instantiation
    input_memory input_mem (

        .clk(clk),
        .reset(reset),
        .write_enable(input_write_enable),
        .read_enable(input_read_enable),
        .address(input_address),
        .data_in(input_data_in),
        .data_out(input_data_out)

    );

    // Weight Memory instantiation
    weight_memory weight_mem (

        .clk(clk),
        .reset(reset),
        .write_enable(weight_write_enable),
        .read_enable(weight_read_enable),
        .address(weight_address),
        .data_in(weight_data_in),
        .data_out(weight_data_out)

    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        // Initialize signals
        clk = 0;
        reset = 1;

        input_write_enable = 0;
        input_read_enable = 0;
        input_address = 0;
        input_data_in = 0;

        weight_write_enable = 0;
        weight_read_enable = 0;
        weight_address = 0;
        weight_data_in = 0;

        // Apply reset
        #10;
        reset = 0;

        // --------------------------------
        // WRITE INPUT MEMORY
        // --------------------------------

        // Store 3 at address 0
        input_address = 0;
        input_data_in = 3;
        input_write_enable = 1;

        #10;

        // Store 2 at address 1
        input_address = 1;
        input_data_in = 2;

        #10;

        input_write_enable = 0;

        // --------------------------------
        // WRITE WEIGHT MEMORY
        // --------------------------------

        // Store 4 at address 0
        weight_address = 0;
        weight_data_in = 4;
        weight_write_enable = 1;

        #10;

        // Store 5 at address 1
        weight_address = 1;
        weight_data_in = 5;

        #10;

        weight_write_enable = 0;

        // --------------------------------
        // READ MEMORY LOCATION 0
        // --------------------------------

        input_read_enable = 1;
        weight_read_enable = 1;

        input_address = 0;
        weight_address = 0;

        #5;

        $display("Address 0: Input = %0d, Weight = %0d",
                 input_data_out, weight_data_out);

        if (input_data_out == 3 &&
            weight_data_out == 4)
            $display("TEST 1 PASSED");
        else
            $display("TEST 1 FAILED");

        // --------------------------------
        // READ MEMORY LOCATION 1
        // --------------------------------

        input_address = 1;
        weight_address = 1;

        #5;

        $display("Address 1: Input = %0d, Weight = %0d",
                 input_data_out, weight_data_out);

        if (input_data_out == 2 &&
            weight_data_out == 5)
            $display("TEST 2 PASSED");
        else
            $display("TEST 2 FAILED");

        // --------------------------------
        // TEST READ DISABLE
        // --------------------------------

        input_read_enable = 0;
        weight_read_enable = 0;

        #5;

        if (input_data_out == 0 &&
            weight_data_out == 0)
            $display("TEST 3 PASSED");
        else
            $display("TEST 3 FAILED");

        #10;

        $finish;

    end

endmodule
