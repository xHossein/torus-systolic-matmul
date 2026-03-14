`timescale 1ns / 1ps

module pe #(
    parameter DATA_WIDTH = 16
) (
    input wire clk,
    input wire rst,
    input wire load_en,
    input wire compute_en,
    input wire [DATA_WIDTH-1:0] init_a,
    input wire [DATA_WIDTH-1:0] init_b,
    input wire [DATA_WIDTH-1:0] west_in,
    input wire [DATA_WIDTH-1:0] north_in,
    output reg [DATA_WIDTH-1:0] east_out,
    output reg [DATA_WIDTH-1:0] south_out,
    output reg [2*DATA_WIDTH-1:0] result
);

    always @(posedge clk) begin
        if (rst) begin
            east_out <= {DATA_WIDTH{1'b0}};
            south_out <= {DATA_WIDTH{1'b0}};
            result <= {(2*DATA_WIDTH){1'b0}};
        end else if (load_en) begin
            east_out <= init_a;
            south_out <= init_b;
            result <= {(2*DATA_WIDTH){1'b0}};
        end else if (compute_en) begin
            result <= result + (east_out * south_out);
            east_out <= west_in;
            south_out <= north_in;
        end
    end

endmodule
