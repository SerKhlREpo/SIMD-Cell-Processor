module register #(
    // Define parameters to allow register to be reused with different setups
    parameter int DATA_WIDTH = 8,
    parameter logic [DATA_WIDTH-1:0] RESET_VAL = '0
) (
    input  logic[DATA_WIDTH-1:0] data_in,
    input  logic                 clk,
    input  logic                 nRST,
    input  logic                 wr_en,
    output logic[DATA_WIDTH-1:0] data_out
);

    // detecting negative edge of nRST is correct as the synthesizer/simulator will understand
    // that this is meant level sensitive reset signal
    always_ff @(posedge clk or negedge nRST) begin
        if (!nRST) begin
            data_out <= RESET_VAL;
        end else if (wr_en == 1'b1)
            data_out <= data_in;
    end

endmodule
