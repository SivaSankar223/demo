
module neural_network_processor (
    input wire clk,
    input wire reset,
    input wire start,

    // Memory loading interface
    input wire load_enable,
    input wire load_address,
    input wire signed [7:0] input_load_data,
    input wire signed [7:0] weight_load_data,

    // Bias input
    input wire signed [7:0] bias,

    // Processor outputs
    output reg signed [23:0] result,
    output wire done,
    output wire [2:0] debug_state
);

    // Controller signals
    wire input_read_enable;
    wire weight_read_enable;
    wire mac_enable;
    wire mac_clear;
    wire bias_enable;
    wire relu_enable;
    wire address;

    // Memory outputs
    wire signed [7:0] input_data;
    wire signed [7:0] weight_data;

    // Registered memory outputs
    reg signed [7:0] input_reg;
    reg signed [7:0] weight_reg;

    // Datapath signals
    wire signed [23:0] mac_output;
    wire signed [23:0] bias_output;
    wire signed [23:0] relu_output;

    // 1. Control Unit
    control_unit CU (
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
        .state(debug_state)
    );

    // 2. Input Memory
    input_memory IM (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .read_enable(input_read_enable),
        .address(load_enable ? load_address : address),
        .data_in(input_load_data),
        .data_out(input_data)
    );

    // 3. Weight Memory
    weight_memory WM (
        .clk(clk),
        .reset(reset),
        .write_enable(load_enable),
        .read_enable(weight_read_enable),
        .address(load_enable ? load_address : address),
        .data_in(weight_load_data),
        .data_out(weight_data)
    );

    // 4. Capture memory data during READ state
    always @(posedge clk) begin
        if (reset) begin
            input_reg  <= 8'sd0;
            weight_reg <= 8'sd0;
        end
        else if (input_read_enable && weight_read_enable) begin
            input_reg  <= input_data;
            weight_reg <= weight_data;
        end
    end

    // 5. MAC Unit
    mac_unit MAC (
        .clk(clk),
        .reset(reset),
        .enable(mac_enable),
        .clear(mac_clear),
        .A(input_reg),
        .B(weight_reg),
        .accumulator(mac_output)
    );

    // 6. Bias Adder
    bias_adder BA (
        .mac_output(mac_output),
        .bias(bias),
        .final_output(bias_output)
    );

    // 7. ReLU Activation
    relu RU (
        .relu_input(bias_output),
        .relu_output(relu_output)
    );

    // 8. Capture final output during RELU state
    always @(posedge clk) begin
        if (reset)
            result <= 24'sd0;
        else if (relu_enable)
            result <= relu_output;
    end

endmodule

