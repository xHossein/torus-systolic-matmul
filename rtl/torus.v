`timescale 1ns / 1ps

// Top-level 2D torus matrix multiplier.
module torus #(
    parameter DATA_WIDTH = 16,
    parameter TORUS_ROWS = 8,
    parameter TORUS_COLS = 8,
    parameter MATRIX_SIZE = 5,
    parameter START_ROW = 2,
    parameter START_COL = 2
) (
    input wire clk,
    input wire rst,
    input wire start,
    output wire done,
    input wire [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_a,
    input wire [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_b,
    output wire [MATRIX_SIZE*MATRIX_SIZE*2*DATA_WIDTH-1:0] result
);

    wire load_en;
    wire compute_en;

`ifndef SYNTHESIS
    initial begin
        if (MATRIX_SIZE < 1 || START_ROW < 0 || START_COL < 0 ||
            (START_ROW + MATRIX_SIZE) > TORUS_ROWS || (START_COL + MATRIX_SIZE) > TORUS_COLS) begin
            $display("ERROR: Invalid torus parameters: TORUS=%0dx%0d, MATRIX_SIZE=%0d, START=(%0d,%0d)",
                     TORUS_ROWS, TORUS_COLS, MATRIX_SIZE, START_ROW, START_COL);
            $finish;
        end
    end
`endif

    controller #(
        .MATRIX_SIZE(MATRIX_SIZE)
    ) u_controller (
        .clk(clk),
        .rst(rst),
        .start(start),
        .load_en(load_en),
        .compute_en(compute_en),
        .done(done)
    );

    datapath #(
        .DATA_WIDTH(DATA_WIDTH),
        .TORUS_ROWS(TORUS_ROWS),
        .TORUS_COLS(TORUS_COLS),
        .MATRIX_SIZE(MATRIX_SIZE),
        .START_ROW(START_ROW),
        .START_COL(START_COL)
    ) u_datapath (
        .clk(clk),
        .rst(rst),
        .load_en(load_en),
        .compute_en(compute_en),
        .matrix_a(matrix_a),
        .matrix_b(matrix_b),
        .result(result)
    );

endmodule
