`timescale 1ns / 1ps

module tb_torus;

    localparam DATA_WIDTH = 16;
    localparam TORUS_ROWS = 5;
    localparam TORUS_COLS = 5;
    localparam MATRIX_SIZE = 3;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst;
    reg start;
    wire done;
    reg [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_a;
    reg [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_b;
    wire [MATRIX_SIZE*MATRIX_SIZE*2*DATA_WIDTH-1:0] result;

    torus #(
        .DATA_WIDTH(DATA_WIDTH),
        .TORUS_ROWS(TORUS_ROWS),
        .TORUS_COLS(TORUS_COLS),
        .MATRIX_SIZE(MATRIX_SIZE),
        .START_ROW(2),
        .START_COL(2)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done),
        .matrix_a(matrix_a),
        .matrix_b(matrix_b),
        .result(result)
    );

    task print_matrix;
        input [8*12:1] label;
        input [MATRIX_SIZE*MATRIX_SIZE*2*DATA_WIDTH-1:0] data;
        input integer is_result;
        integer r, c;
        reg [2*DATA_WIDTH-1:0] val;
        begin
            $display("\n--- %0s ---", label);
            for (r = 0; r < MATRIX_SIZE; r = r + 1) begin
                $write("[ ");
                for (c = 0; c < MATRIX_SIZE; c = c + 1) begin
                    val = is_result
                        ? data[(r*MATRIX_SIZE + c)*2*DATA_WIDTH +: 2*DATA_WIDTH]
                        : {{DATA_WIDTH{1'b0}}, data[(r*MATRIX_SIZE + c)*DATA_WIDTH +: DATA_WIDTH]};
                    $write("%4d ", val);
                end
                $write("]\n");
            end
        end
    endtask

    initial begin
        rst = 1'b1;
        start = 1'b0;

        // Matrix A = [1 2 3; 4 5 6; 7 8 9]
        matrix_a[0*DATA_WIDTH +: DATA_WIDTH] = 16'd1; matrix_a[1*DATA_WIDTH +: DATA_WIDTH] = 16'd2; matrix_a[2*DATA_WIDTH +: DATA_WIDTH] = 16'd3;
        matrix_a[3*DATA_WIDTH +: DATA_WIDTH] = 16'd4; matrix_a[4*DATA_WIDTH +: DATA_WIDTH] = 16'd5; matrix_a[5*DATA_WIDTH +: DATA_WIDTH] = 16'd6;
        matrix_a[6*DATA_WIDTH +: DATA_WIDTH] = 16'd7; matrix_a[7*DATA_WIDTH +: DATA_WIDTH] = 16'd8; matrix_a[8*DATA_WIDTH +: DATA_WIDTH] = 16'd9;

        // Matrix B = [1 0 2; 0 3 1; 2 1 0]
        matrix_b[0*DATA_WIDTH +: DATA_WIDTH] = 16'd1; matrix_b[1*DATA_WIDTH +: DATA_WIDTH] = 16'd0; matrix_b[2*DATA_WIDTH +: DATA_WIDTH] = 16'd2;
        matrix_b[3*DATA_WIDTH +: DATA_WIDTH] = 16'd0; matrix_b[4*DATA_WIDTH +: DATA_WIDTH] = 16'd3; matrix_b[5*DATA_WIDTH +: DATA_WIDTH] = 16'd1;
        matrix_b[6*DATA_WIDTH +: DATA_WIDTH] = 16'd2; matrix_b[7*DATA_WIDTH +: DATA_WIDTH] = 16'd1; matrix_b[8*DATA_WIDTH +: DATA_WIDTH] = 16'd0;

        print_matrix("Matrix A", matrix_a, 0);
        print_matrix("Matrix B", matrix_b, 0);

        #20 rst = 1'b0;
        @(negedge clk) start = 1'b1;
        @(negedge clk) start = 1'b0;

        wait(done);
        #1;

        print_matrix("Result C", result, 1);
        $finish;
    end

endmodule
