#include "reduce.cuh"
#include <random>
#include <cstdio>
#include <cstdlib>

int main(int argc, char** argv) {
    unsigned int N = std::atoi(argv[1]);
    unsigned int threads_per_block = std::atoi(argv[2]);

    std::random_device rd;
    std::mt19937 gen(rd());
    // rng float values from -1.0 to 1.0
    std::uniform_real_distribution<float> dist(-1.0f, 1.0f);

    // create CUDA events for timing
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    float ms = 0;

    // host array
    float* hinput = new float[N];
    for (unsigned int i = 0; i < N; i++) {
        hinput[i] = dist(gen);
    }

    // device input array
    float *input, *output;
    cudaMalloc(&input, N * sizeof(float));
    cudaMemcpy(input, hinput, N * sizeof(float), cudaMemcpyHostToDevice);

    // device output array
    unsigned int blocks = (N + threads_per_block * 2 - 1) / (threads_per_block * 2);
    cudaMalloc(&output, blocks * sizeof(float));
    

    // record start
    cudaEventRecord(start);

    // run reduce
    reduce(&input, &output, N, threads_per_block);

    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    // get time
    cudaEventElapsedTime(&ms, start, stop);

    // copy the sum back
    float sum;
    cudaMemcpy(&sum, input, sizeof(float), cudaMemcpyDeviceToHost);

    // print resulting sum and time
    std::printf("%f\n", sum);
    std::printf("%f\n", ms);

    // cleanup
    cudaFree(input);
    cudaFree(output);
    delete[] hinput;
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

}