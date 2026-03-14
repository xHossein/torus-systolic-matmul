`timescale 1ns / 1ps

module controller #(
    parameter MATRIX_SIZE = 5
) (
    input wire clk,
    input wire rst,
    input wire start,
    output wire load_en,
    output wire compute_en,
    output wire done
);

    function integer clog2;
        input integer value;
        integer remaining;
        begin
            remaining = value - 1;
            for (clog2 = 0; remaining > 0; clog2 = clog2 + 1)
                remaining = remaining >> 1;
        end
    endfunction

    localparam integer CNT_WIDTH = (MATRIX_SIZE > 1) ? clog2(MATRIX_SIZE) : 1;

    localparam [1:0] IDLE = 2'b00;
    localparam [1:0] LOAD = 2'b01;
    localparam [1:0] COMPUTE = 2'b10;
    localparam [1:0] FINISH = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;
    reg [CNT_WIDTH-1:0] compute_count;

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            compute_count <= {CNT_WIDTH{1'b0}};
        end else begin
            state <= next_state;
            if (state == LOAD)
                compute_count <= {CNT_WIDTH{1'b0}};
            else if (state == COMPUTE)
                compute_count <= compute_count + 1'b1;
        end
    end

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start)
                    next_state = LOAD;
            end
            LOAD: begin
                next_state = COMPUTE;
            end
            COMPUTE: begin
                if (compute_count == MATRIX_SIZE - 1)
                    next_state = FINISH;
            end
            FINISH: begin
                next_state = IDLE;
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end

    assign load_en = (state == LOAD);
    assign compute_en = (state == COMPUTE);
    assign done = (state == FINISH);

endmodule
