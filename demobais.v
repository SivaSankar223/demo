
module bias_adder (

    input wire signed [23:0] mac_output,

    input wire signed [7:0] bias,

    output wire signed [23:0] final_output

);

    // Extend bias to 24 bits
    wire signed [23:0] extended_bias;

    assign extended_bias = {{16{bias[7]}}, bias};

    // Add bias to MAC output
    assign final_output = mac_output + extended_bias;

endmodule
