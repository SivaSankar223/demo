`timescale 1ns / 1ps

module control_unit_tb;

    // Inputs
    reg clk;
    reg reset;
    reg start;

    // Outputs
    wire input_read_enable;
    wire weight_read_enable;
    wire mac_enable;
    wire mac_clear;
    wire bias_enable;
    wire relu_enable;
    wire done;
    wire address;
    wire [2:0] state;

    // Instantiate Control Unit
    control_unit uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .input_read_enable(input_read_enable),
        .weight_read_enable(weight_read_enable),
        .mac_enable(mac_enable),
        .mac_clear(mac_clear),
        .bias_enable(bias_enable),
        .relu_enable(relu_enable),
        .done(done),
        .address(address),
        .state(state)
    );

    // Clock generation (10ns period)
    always #5 clk = ~clk;

    // Safety timeout so simulation never hangs forever
    initial begin
        #500;
        $display("ERROR: Simulation timed out! Current state = %0d", state);
        $finish;
    end

    initial begin
        // Print every state change so you can debug easily
        $monitor("Time=%0t | reset=%b start=%b | state=%0d addr=%b | mac_clr=%b in_rd=%b wt_rd=%b mac_en=%b bias=%b relu=%b done=%b",
                 $time, reset, start, state, address,
                 mac_clear, input_read_enable, weight_read_enable,
                 mac_enable, bias_enable, relu_enable, done);

        // Initial values
        clk = 0;
        reset = 1;
        start = 0;

        // Release reset on a negative edge so signals are clean
        @(negedge clk);
        @(negedge clk);
        reset = 0;

        // Pulse start for 1 clock cycle, and immediately check state 1
        @(negedge clk);
        start = 1;
        @(posedge clk);
        #1; // wait 1ns for flip-flops to update

        // --------------------------------
        // TEST 1: CLEAR STATE (state 1)
        // --------------------------------
        start = 0;
        if (state == 3'd1 && mac_clear == 1)
            $display("TEST 1 PASSED: MAC CLEAR");
        else
            $display("TEST 1 FAILED: state=%0d, mac_clear=%b", state, mac_clear);

        // --------------------------------
        // TEST 2: FIRST READ (state 2, addr 0)
        // --------------------------------
        wait(state == 3'd2);
        #1;
        if (input_read_enable == 1 && weight_read_enable == 1 && address == 0)
            $display("TEST 2 PASSED: FIRST MEMORY READ");
        else
            $display("TEST 2 FAILED: FIRST MEMORY READ (in_rd=%b wt_rd=%b addr=%b)", input_read_enable, weight_read_enable, address);

        // --------------------------------
        // TEST 3: FIRST MAC (state 3, addr 0)
        // --------------------------------
        wait(state == 3'd3);
        #1;
        if (mac_enable == 1 && address == 0)
            $display("TEST 3 PASSED: FIRST MAC");
        else
            $display("TEST 3 FAILED: FIRST MAC (mac_en=%b addr=%b)", mac_enable, address);

        // --------------------------------
        // TEST 4: SECOND READ (state 2, addr 1)
        // --------------------------------
        wait(state == 3'd2);
        #1;
        if (input_read_enable == 1 && weight_read_enable == 1 && address == 1)
            $display("TEST 4 PASSED: SECOND MEMORY READ");
        else
            $display("TEST 4 FAILED: SECOND MEMORY READ (in_rd=%b wt_rd=%b addr=%b)", input_read_enable, weight_read_enable, address);

        // --------------------------------
        // TEST 5: SECOND MAC (state 3, addr 1)
        // --------------------------------
        wait(state == 3'd3);
        #1;
        if (mac_enable == 1 && address == 1)
            $display("TEST 5 PASSED: SECOND MAC");
        else
            $display("TEST 5 FAILED: SECOND MAC (mac_en=%b addr=%b)", mac_enable, address);

        // --------------------------------
        // TEST 6: BIAS (state 4)
        // --------------------------------
        wait(state == 3'd4);
        #1;
        if (bias_enable == 1)
            $display("TEST 6 PASSED: BIAS ENABLE");
        else
            $display("TEST 6 FAILED: BIAS ENABLE");

        // --------------------------------
        // TEST 7: RELU (state 5)
        // --------------------------------
        wait(state == 3'd5);
        #1;
        if (relu_enable == 1)
            $display("TEST 7 PASSED: RELU ENABLE");
        else
            $display("TEST 7 FAILED: RELU ENABLE");

        // --------------------------------
        // TEST 8: DONE (state 6)
        // --------------------------------
        wait(state == 3'd6);
        #1;
        if (done == 1)
            $display("TEST 8 PASSED: PROCESSING DONE");
        else
            $display("TEST 8 FAILED: PROCESSING DONE");

        // Wait for IDLE (state 0)
        wait(state == 3'd0);

        $display("--------------------------------");
        $display("CONTROL UNIT SIMULATION FINISHED");
        $display("--------------------------------");

        #10;
        $finish;
    end

endmodule 