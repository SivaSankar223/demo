
module mac_unit (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire clear,

    input wire signed [7:0] A,
    input wire signed [7:0] B,

    output reg signed [23:0] accumulator
);

    // Multiplication result
    wire signed [15:0] product;

    assign product = A * B;

    // MAC operation
    always @(posedge clk) begin

        if (reset)
            accumulator <= 24'sd0;

        else if (clear)
            accumulator <= 24'sd0;

        else if (enable)
            accumulator <= accumulator + product;

    end

endmodule
