
module weight_memory (

    input wire clk,
    input wire reset,

    input wire write_enable,
    input wire read_enable,

    input wire address,

    input wire signed [7:0] data_in,

    output reg signed [7:0] data_out

);

    // Weight memory declaration
    reg signed [7:0] memory [0:1];

    // Memory write operation
    always @(posedge clk) begin

        if (reset) begin

            memory[0] <= 8'sd0;
            memory[1] <= 8'sd0;

        end

        else if (write_enable) begin

            memory[address] <= data_in;

        end

    end

    // Memory read operation
    always @(*) begin

        if (read_enable)
            data_out = memory[address];

        else
            data_out = 8'sd0;

    end

endmodule
