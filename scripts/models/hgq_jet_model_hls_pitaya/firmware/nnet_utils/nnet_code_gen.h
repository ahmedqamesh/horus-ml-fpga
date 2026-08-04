#ifndef NNET_INSTR_GEN_H_
#define NNET_INSTR_GEN_H_

#include "nnet_conv1d_latency.h"
#include "nnet_helpers.h"

#include "hls_stream.h"
#include "nnet_common.h"
#include "nnet_function_stubs.h"
#include "nnet_mult.h"

namespace nnet {

template <class data_T, class res_T, typename CONFIG_T> class PointwiseConv1D {
  public:
    static void pointwise_conv(data_T data[CONFIG_T::in_width * CONFIG_T::n_chan],
                               res_T res[CONFIG_T::out_width * CONFIG_T::n_filt],
                               typename CONFIG_T::weight_t weights[CONFIG_T::n_chan * CONFIG_T::n_filt],
                               typename CONFIG_T::bias_t biases[CONFIG_T::n_filt]) {
        // To be implemented in subclasses
    }
};

// hls4ml insert code

template<typename input_t, typename output_t>
void q_dense_iq(input_t *inp, output_t *out) {
    #pragma HLS INLINE

    out[0] = ap_fixed<6,4,AP_RND,AP_WRAP>(inp[0]);
    out[1] = ap_fixed<2,1,AP_RND,AP_WRAP>(inp[1]);
    out[2] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[2]);
    out[3] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[3]);
    out[4] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[4]);
    out[5] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[5]);
    out[6] = ap_fixed<5,3,AP_RND,AP_WRAP>(inp[6]);
    out[7] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[7]);
    out[8] = ap_fixed<3,4,AP_RND,AP_WRAP>(inp[8]);
    out[9] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[9]);
    out[10] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[10]);
    out[11] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[11]);
    out[12] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[12]);
    out[13] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[13]);
    out[14] = ap_fixed<9,10,AP_RND,AP_WRAP>(inp[14]);
    out[15] = ap_fixed<7,9,AP_RND,AP_WRAP>(inp[15]);
}

template<typename input_t, typename output_t>
void q_dense_1_iq(input_t *inp, output_t *out) {
    #pragma HLS INLINE

    out[0] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[0]);
    out[1] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[1]);
    out[2] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[2]);
    out[3] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[3]);
    out[4] = 0;
    out[5] = 0;
    out[6] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[6]);
    out[7] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[7]);
    out[8] = 0;
    out[9] = ap_fixed<5,7,AP_RND,AP_WRAP>(inp[9]);
    out[10] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[10]);
    out[11] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[11]);
    out[12] = ap_fixed<3,7,AP_RND,AP_WRAP>(inp[12]);
    out[13] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[13]);
    out[14] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[14]);
    out[15] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[15]);
    out[16] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[16]);
    out[17] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[17]);
    out[18] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[18]);
    out[19] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[19]);
    out[20] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[20]);
    out[21] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[21]);
    out[22] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[22]);
    out[23] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[23]);
    out[24] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[24]);
    out[25] = ap_fixed<3,6,AP_RND,AP_WRAP>(inp[25]);
    out[26] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[26]);
    out[27] = 0;
    out[28] = ap_fixed<1,3,AP_RND,AP_WRAP>(inp[28]);
    out[29] = ap_fixed<7,8,AP_RND,AP_WRAP>(inp[29]);
    out[30] = 0;
    out[31] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[31]);
    out[32] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[32]);
    out[33] = 0;
    out[34] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[34]);
    out[35] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[35]);
    out[36] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[36]);
    out[37] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[37]);
    out[38] = 0;
    out[39] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[39]);
    out[40] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[40]);
    out[41] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[41]);
    out[42] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[42]);
    out[43] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[43]);
    out[44] = ap_fixed<9,8,AP_RND,AP_WRAP>(inp[44]);
    out[45] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[45]);
    out[46] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[46]);
    out[47] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[47]);
    out[48] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[48]);
    out[49] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[49]);
    out[50] = ap_fixed<10,9,AP_RND,AP_WRAP>(inp[50]);
    out[51] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[51]);
    out[52] = ap_fixed<1,8,AP_RND,AP_WRAP>(inp[52]);
    out[53] = 0;
    out[54] = ap_fixed<3,7,AP_RND,AP_WRAP>(inp[54]);
    out[55] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[55]);
    out[56] = ap_fixed<2,7,AP_RND,AP_WRAP>(inp[56]);
    out[57] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[57]);
    out[58] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[58]);
    out[59] = ap_fixed<4,3,AP_RND,AP_WRAP>(inp[59]);
    out[60] = 0;
    out[61] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[61]);
    out[62] = 0;
    out[63] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[63]);
}

template<typename input_t, typename output_t>
void q_dense_2_iq(input_t *inp, output_t *out) {
    #pragma HLS INLINE

    out[0] = ap_fixed<10,8,AP_RND,AP_WRAP>(inp[0]);
    out[1] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[1]);
    out[2] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[2]);
    out[3] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[3]);
    out[4] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[4]);
    out[5] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[5]);
    out[6] = 0;
    out[7] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[7]);
    out[8] = ap_fixed<6,8,AP_RND,AP_WRAP>(inp[8]);
    out[9] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[9]);
    out[10] = 0;
    out[11] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[11]);
    out[12] = ap_fixed<2,7,AP_RND,AP_WRAP>(inp[12]);
    out[13] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[13]);
    out[14] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[14]);
    out[15] = ap_fixed<1,1,AP_RND,AP_WRAP>(inp[15]);
    out[16] = ap_fixed<7,7,AP_RND,AP_WRAP>(inp[16]);
    out[17] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[17]);
    out[18] = ap_fixed<2,6,AP_RND,AP_WRAP>(inp[18]);
    out[19] = ap_fixed<1,3,AP_RND,AP_WRAP>(inp[19]);
    out[20] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[20]);
    out[21] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[21]);
    out[22] = ap_fixed<5,7,AP_RND,AP_WRAP>(inp[22]);
    out[23] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[23]);
    out[24] = 0;
    out[25] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[25]);
    out[26] = 0;
    out[27] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[27]);
    out[28] = ap_fixed<8,8,AP_RND,AP_WRAP>(inp[28]);
    out[29] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[29]);
    out[30] = ap_fixed<1,7,AP_RND,AP_WRAP>(inp[30]);
    out[31] = 0;
}

template<typename input_t, typename output_t>
void q_dense_3_iq(input_t *inp, output_t *out) {
    #pragma HLS INLINE

    out[0] = ap_fixed<7,3,AP_RND,AP_WRAP>(inp[0]);
    out[1] = ap_fixed<1,3,AP_RND,AP_WRAP>(inp[1]);
    out[2] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[2]);
    out[3] = ap_fixed<10,7,AP_RND,AP_WRAP>(inp[3]);
    out[4] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[4]);
    out[5] = ap_fixed<4,3,AP_RND,AP_WRAP>(inp[5]);
    out[6] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[6]);
    out[7] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[7]);
    out[8] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[8]);
    out[9] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[9]);
    out[10] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[10]);
    out[11] = ap_fixed<1,3,AP_RND,AP_WRAP>(inp[11]);
    out[12] = ap_fixed<1,2,AP_RND,AP_WRAP>(inp[12]);
    out[13] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[13]);
    out[14] = ap_fixed<2,3,AP_RND,AP_WRAP>(inp[14]);
    out[15] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[15]);
    out[16] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[16]);
    out[17] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[17]);
    out[18] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[18]);
    out[19] = ap_fixed<7,7,AP_RND,AP_WRAP>(inp[19]);
    out[20] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[20]);
    out[21] = ap_fixed<1,6,AP_RND,AP_WRAP>(inp[21]);
    out[22] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[22]);
    out[23] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[23]);
    out[24] = ap_fixed<7,6,AP_RND,AP_WRAP>(inp[24]);
    out[25] = ap_fixed<1,4,AP_RND,AP_WRAP>(inp[25]);
    out[26] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[26]);
    out[27] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[27]);
    out[28] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[28]);
    out[29] = ap_fixed<1,5,AP_RND,AP_WRAP>(inp[29]);
    out[30] = ap_fixed<10,7,AP_RND,AP_WRAP>(inp[30]);
    out[31] = ap_fixed<6,5,AP_RND,AP_WRAP>(inp[31]);
}

} // namespace nnet

#endif
