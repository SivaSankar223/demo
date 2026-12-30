
`timescale 1ns/1ps

module neural_network_processor_tb;

    reg clk;
    reg reset;
    reg start;

    reg load_enable;
    reg load_address;

    reg signed [7:0] input_load_data;
    reg signed [7:0] weight_load_data;
    reg signed [7:0] bias;

    wire signed [23:0] result;
    wire done;
    wire [2:0] debug_state;

    integer pass_count;

    // Instantiate the complete processor
    neural_network_processor DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .load_enable(load_enable),
        .load_address(load_address),
        .input_load_data(input_load_data),
        .weight_load_data(weight_load_data),
        .bias(bias),
        .result(result),
        .done(done),
        .debug_state(debug_state)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        start = 0;

        load_enable = 0;
        load_address = 0;

        input_load_data = 0;
        weight_load_data = 0;
        bias = 0;

        pass_count = 0;

        $display("--------------------------------");
        $display("NEURAL NETWORK PROCESSOR TEST");
        $display("--------------------------------");

        // Reset
        #12;
        reset = 0;

        // Load address 0: input = 3, weight = 4
        @(negedge clk);
        load_enable = 1;
        load_address = 0;
        input_load_data = 8'sd3;
        weight_load_data = 8'sd4;

        // Load address 1: input = 2, weight = 5
        @(negedge clk);
        load_address = 1;
        input_load_data = 8'sd2;
        weight_load_data = 8'sd5;

        // Finish loading
        @(negedge clk);
        load_enable = 0;

        // Test 1: Positive result
        bias = 8'sd5;

        $display("Test 1: Positive output");

        start = 1;
        @(negedge clk);
        start = 0;

        wait(done == 1'b1);
        #1;

        if (result == 24'sd27) begin
            $display("PASS: Expected 27, Got %0d", result);
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Expected 27, Got %0d", result);
        end

        // Wait until controller returns to IDLE
        wait(debug_state == 3'd0);

        // Test 2: Negative result should become zero
        @(negedge clk);
        bias = -8'sd30;
        start = 1;

        @(negedge clk);
        start = 0;

        $display("Test 2: ReLU negative output");

        wait(done == 1'b1);
        #1;

        if (result == 24'sd0) begin
            $display("PASS: Expected 0, Got %0d", result);
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Expected 0, Got %0d", result);
        end

        // Final report
        $display("--------------------------------");
        $display("TOTAL PASSED: %0d / 2", pass_count);
        $display("--------------------------------");

        if (pass_count == 2)
            $display("PROCESSOR INTEGRATION SUCCESSFUL");
        else
            $display("PROCESSOR INTEGRATION NEEDS DEBUGGING");

        #10;
        $finish;
    end

    // Prevent an indefinitely running simulation
    initial begin
        #1000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
