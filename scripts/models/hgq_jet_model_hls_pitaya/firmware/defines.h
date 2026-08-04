#ifndef DEFINES_H_
#define DEFINES_H_

#include "ap_fixed.h"
#include "ap_int.h"
#include "nnet_utils/nnet_types.h"
#include <array>
#include <cstddef>
#include <cstdio>
#include <tuple>
#include <tuple>


// hls-fpga-machine-learning insert numbers

// hls-fpga-machine-learning insert layer-precision
typedef ap_fixed<13,10> input_layer_t;
typedef ap_fixed<12,10> q_dense_iq_t;
typedef ap_fixed<18,12> q_dense_accum_t;
typedef ap_fixed<14,12> q_dense_t;
typedef ap_fixed<11,4> q_dense_weight_t;
typedef ap_fixed<5,4> q_dense_bias_t;
typedef ap_uint<1> layer3_index;
typedef ap_fixed<11,9> q_dense_relu_t;
typedef ap_fixed<18,8> q_dense_relu_table_t;
typedef ap_fixed<10,9> q_dense_1_iq_t;
typedef ap_fixed<20,11> q_dense_1_accum_t;
typedef ap_fixed<14,11> q_dense_1_t;
typedef ap_fixed<11,3> q_dense_1_weight_t;
typedef ap_fixed<5,4> q_dense_1_bias_t;
typedef ap_uint<1> layer6_index;
typedef ap_fixed<11,8> q_dense_1_relu_t;
typedef ap_fixed<18,8> q_dense_1_relu_table_t;
typedef ap_fixed<10,8> q_dense_2_iq_t;
typedef ap_fixed<19,10> q_dense_2_accum_t;
typedef ap_fixed<15,10> q_dense_2_t;
typedef ap_fixed<9,2> q_dense_2_weight_t;
typedef ap_fixed<8,4> q_dense_2_bias_t;
typedef ap_uint<1> layer9_index;
typedef ap_fixed<12,7> q_dense_2_relu_t;
typedef ap_fixed<18,8> q_dense_2_relu_table_t;
typedef ap_fixed<11,7> q_dense_3_iq_t;
typedef ap_fixed<20,10> q_dense_3_accum_t;
typedef ap_fixed<20,10> result_t;
typedef ap_fixed<10,3> q_dense_3_weight_t;
typedef ap_fixed<10,2> q_dense_3_bias_t;
typedef ap_uint<1> layer12_index;

// hls-fpga-machine-learning insert emulator-defines


#endif
