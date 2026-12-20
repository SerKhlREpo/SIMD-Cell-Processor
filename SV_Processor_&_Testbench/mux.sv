module mux #(
    // Define parameters to allow mux to be reused with different setups
    parameter int NUM_INPUTS = 4,
    parameter int DATA_WIDTH = 8
) (
    input  logic [DATA_WIDTH-1:0]         data_in [NUM_INPUTS-1:0],
    input  logic [$clog2(NUM_INPUTS)-1:0] sel,
    output logic [DATA_WIDTH-1:0]         data_out
);

    // Selection logic
    assign data_out = data_in[sel];
endmodule