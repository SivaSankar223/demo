
module relu (

    input wire signed [23:0] relu_input,

    output wire signed [23:0] relu_output

);

    // ReLU activation operation

    assign relu_output = (relu_input > 0)
                         ? relu_input
                         : 24'sd0;

endmodule
