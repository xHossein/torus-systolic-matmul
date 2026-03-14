`timescale 1ns / 1ps

module datapath #(
    parameter DATA_WIDTH = 16,
    parameter TORUS_ROWS = 8,
    parameter TORUS_COLS = 8,
    parameter MATRIX_SIZE = 5,
    parameter START_ROW = 2,
    parameter START_COL = 2
) (
    input wire clk,
    input wire rst,
    input wire load_en,
    input wire compute_en,
    input wire [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_a,
    input wire [MATRIX_SIZE*MATRIX_SIZE*DATA_WIDTH-1:0] matrix_b,
    output wire [MATRIX_SIZE*MATRIX_SIZE*2*DATA_WIDTH-1:0] result
);

    localparam integer NUM_PES = TORUS_ROWS * TORUS_COLS;

    wire [DATA_WIDTH-1:0] pe_east [0:NUM_PES-1];
    wire [DATA_WIDTH-1:0] pe_south [0:NUM_PES-1];
    wire [2*DATA_WIDTH-1:0] pe_result [0:NUM_PES-1];

    genvar row, col;
    generate
        for (row = 0; row < TORUS_ROWS; row = row + 1) begin : GEN_ROW
            for (col = 0; col < TORUS_COLS; col = col + 1) begin : GEN_COL
                localparam integer PE_IDX = row * TORUS_COLS + col;

                if ((row >= START_ROW) && (row < START_ROW + MATRIX_SIZE) &&
                    (col >= START_COL) && (col < START_COL + MATRIX_SIZE)) begin : ACTIVE_PE
                    localparam integer LOCAL_ROW = row - START_ROW;
                    localparam integer LOCAL_COL = col - START_COL;

                    localparam integer A_SRC_COL = (LOCAL_COL + LOCAL_ROW) % MATRIX_SIZE;
                    localparam integer B_SRC_ROW = (LOCAL_ROW + LOCAL_COL) % MATRIX_SIZE;
                    localparam integer A_ELEM_IDX = LOCAL_ROW * MATRIX_SIZE + A_SRC_COL;
                    localparam integer B_ELEM_IDX = B_SRC_ROW * MATRIX_SIZE + LOCAL_COL;

                    localparam integer WEST_SRC_COL = (LOCAL_COL == 0) ? (START_COL + MATRIX_SIZE - 1) : (col - 1);
                    localparam integer NORTH_SRC_ROW = (LOCAL_ROW == 0) ? (START_ROW + MATRIX_SIZE - 1) : (row - 1);

                    pe #(
                        .DATA_WIDTH(DATA_WIDTH)
                    ) u_pe (
                        .clk(clk),
                        .rst(rst),
                        .load_en(load_en),
                        .compute_en(compute_en),
                        .init_a(matrix_a[A_ELEM_IDX*DATA_WIDTH +: DATA_WIDTH]),
                        .init_b(matrix_b[B_ELEM_IDX*DATA_WIDTH +: DATA_WIDTH]),
                        .west_in(pe_east[row * TORUS_COLS + WEST_SRC_COL]),
                        .north_in(pe_south[NORTH_SRC_ROW * TORUS_COLS + col]),
                        .east_out(pe_east[PE_IDX]),
                        .south_out(pe_south[PE_IDX]),
                        .result(pe_result[PE_IDX])
                    );
                end else begin : INACTIVE_PE
                    pe #(
                        .DATA_WIDTH(DATA_WIDTH)
                    ) u_pe (
                        .clk(clk),
                        .rst(rst),
                        .load_en(1'b0),
                        .compute_en(1'b0),
                        .init_a({DATA_WIDTH{1'b0}}),
                        .init_b({DATA_WIDTH{1'b0}}),
                        .west_in({DATA_WIDTH{1'b0}}),
                        .north_in({DATA_WIDTH{1'b0}}),
                        .east_out(pe_east[PE_IDX]),
                        .south_out(pe_south[PE_IDX]),
                        .result(pe_result[PE_IDX])
                    );
                end
            end
        end
    endgenerate


    genvar out_row, out_col;
    generate
        for (out_row = 0; out_row < MATRIX_SIZE; out_row = out_row + 1) begin : GEN_OUT_ROW
            for (out_col = 0; out_col < MATRIX_SIZE; out_col = out_col + 1) begin : GEN_OUT_COL
                localparam integer ACTIVE_PE_IDX = (START_ROW + out_row) * TORUS_COLS + (START_COL + out_col);
                localparam integer OUT_ELEM_IDX = out_row * MATRIX_SIZE + out_col;

                assign result[OUT_ELEM_IDX*2*DATA_WIDTH +: 2*DATA_WIDTH] = pe_result[ACTIVE_PE_IDX];
            end
        end
    endgenerate

endmodule
