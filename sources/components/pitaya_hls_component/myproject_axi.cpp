#include <iostream>
#include "hls_stream.h"
#include "parameters.h" // Ensure parameters.h is loaded first so types exist
#include "myproject.h"

// Define the AXI wrapper structures. 
struct axi_input_t {
    input_layer_t data;
    bool last; 
};

struct axi_output_t {
    // FIX: Explicitly target the correct type. If result_t throws an error,
    // use the exact layer type definition from parameters.h (usually result_t or layer12_out_t)
    result_t data; 
    bool last;
};

void myproject_axi(
    hls::stream<axi_input_t> &in_axis,
    hls::stream<axi_output_t> &out_axis
) {
    // 1. Map ports to hardware AXI4-Stream interfaces
    #pragma HLS INTERFACE axis port=in_axis
    #pragma HLS INTERFACE axis port=out_axis
    #pragma HLS INTERFACE ap_ctrl_none port=return

    // Temporary arrays to pass to the original hls4ml core
    input_layer_t local_input[16]; // FIX: Must include the array size specifier
    result_t local_output[5];      // FIX: Must include the array size specifier
    #pragma HLS ARRAY_PARTITION variable=local_input complete dim=0
    #pragma HLS ARRAY_PARTITION variable=local_output complete dim=0

    #pragma HLS PIPELINE II=1

    // 2. Read streaming data sequentially and stage into the parallel array
    for (int i = 0; i < 16; i++) {
        axi_input_t val = in_axis.read();
        local_input[i] = val.data;
    }

    // 3. Execute your HGQ-optimized hls4ml parallel design
    myproject(local_input, local_output);

    // 4. Stream out the results and pull TLAST high on the final element
    for (int i = 0; i < 5; i++) {
        axi_output_t val;
        val.data = local_output[i];
        val.last = (i == 4); // Set TLAST to 1 for the 5th and final output item
        out_axis.write(val);
    }
}
