#include "reduce.cuh"

__global__ void reduce_kernel(float *g_idata, float *g_odata, unsigned int n) {
    extern __shared__ float sdata[];

    // perform first level of reduction upon reading from global memory and writingto shared memory
    unsigned int tid = threadIdx.x;
    unsigned int i = blockIdx.x * (blockDim.x * 2) + threadIdx.x;
    float sum = 0.0f;
    if (i < n) sum = g_idata[i];
    if (i + blockDim.x < n) sum += g_idata[i + blockDim.x];
    sdata[tid] = sum;
    __syncthreads();

    // do reduction in shared mem
    for (unsigned int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s) {
            sdata[tid] += sdata[tid + s];
        }
        __syncthreads();
    }

    // write result for this block to global memory
    if (tid == 0) g_odata[blockIdx.x] = sdata[0];
}

__host__ void reduce(float **input, float **output, unsigned int N, unsigned int threads_per_block) {
    unsigned int n = N;
    size_t shmem = threads_per_block * sizeof(float);

    while (n > 1) {
        // each block reduces multiple elements (2 * threads_per_block) to a single value
        unsigned int blocks = (n + threads_per_block * 2 - 1) / (threads_per_block * 2);
        reduce_kernel<<<blocks, threads_per_block, shmem>>>(*input, *output, n);

        // swap input and output pointers for next iteration
        float *temp = *input;
        *input = *output;
        *output = temp;

        n = blocks;
    }

    cudaDeviceSynchronize();
}