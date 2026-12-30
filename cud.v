
module control_unit (

    input wire clk,
    input wire reset,
    input wire start,

    output reg input_read_enable,
    output reg weight_read_enable,

    output reg mac_enable,
    output reg mac_clear,

    output reg bias_enable,
    output reg relu_enable,

    output reg done,

    output reg address,

    output reg [2:0] state

);

    // FSM state declarations

    localparam IDLE  = 3'd0;
    localparam CLEAR = 3'd1;
    localparam READ  = 3'd2;
    localparam MAC   = 3'd3;
    localparam BIAS  = 3'd4;
    localparam RELU  = 3'd5;
    localparam DONE  = 3'd6;

    // Next state and processing index
    reg [2:0] next_state;
    reg index;

    // State register
    always @(posedge clk) begin

        if (reset) begin
            state <= IDLE;
            index <= 1'b0;
        end

        else begin
            state <= next_state;

            // Select second input-weight pair
            if (state == MAC && index == 1'b0)
                index <= 1'b1;

            // Prepare for next transaction
            else if (state == MAC && index == 1'b1)
                index <= 1'b0;

            else if (state == IDLE && start)
                index <= 1'b0;

        end

    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE:
                if (start)
                    next_state = CLEAR;

            CLEAR:
                next_state = READ;

            READ:
                next_state = MAC;

            MAC:
                if (index == 1'b0)
                    next_state = READ;
                else
                    next_state = BIAS;

            BIAS:
                next_state = RELU;

            RELU:
                next_state = DONE;

            DONE:
                next_state = IDLE;

            default:
                next_state = IDLE;

        endcase

    end

    // Output control logic
    always @(*) begin

        // Default values
        input_read_enable  = 1'b0;
        weight_read_enable = 1'b0;

        mac_enable = 1'b0;
        mac_clear  = 1'b0;

        bias_enable = 1'b0;
        relu_enable = 1'b0;

        done = 1'b0;
        address = index;

        case (state)

            IDLE: begin
                address = 1'b0;
            end

            CLEAR: begin
                mac_clear = 1'b1;
            end

            READ: begin
                input_read_enable  = 1'b1;
                weight_read_enable = 1'b1;
            end

            MAC: begin
                mac_enable = 1'b1;
            end

            BIAS: begin
                bias_enable = 1'b1;
            end

            RELU: begin
                relu_enable = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

            default: begin
                // Keep default outputs inactive
            end

        endcase

    end

endmodule
