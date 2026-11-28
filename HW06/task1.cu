#include "matmul.cuh"
#include <random>
#include <cstdio>
#include <cstdlib>

int main(int argc, char** argv) {
    unsigned int n = std::atoi(argv[1]);
    unsigned int threads_per_block = std::atoi(argv[2]);

    // allocate host memory
    float* hA = new float[n * n];
    float* hB = new float[n * n];
    float* hC = new float[n * n];


    std::random_device rd;
    std::mt19937 gen(rd());
    // rng float values from -10.0 to 10.
    std::uniform_real_distribution<float> dist(-1.0f, 1.0f);

    // initialize host arrays
    for (unsigned int i = 0; i < n * n; i++) {
        hA[i] = dist(gen);
        hB[i] = dist(gen);
    }

    // allocate device memory
    float* dA;
    float* dB;
    float* dC;
    cudaMalloc(&dA, n * n * sizeof(float));
    cudaMalloc(&dB, n * n * sizeof(float));
    cudaMalloc(&dC, n * n * sizeof(float));

    // copy host arrays to device
    cudaMemcpy(dA, hA, n * n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(dB, hB, n * n * sizeof(float), cudaMemcpyHostToDevice);

    // create time
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);

    // run matmul
    matmul(dA, dB, dC, n, threads_per_block);

    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    // get time
    float ms = 0;
    cudaEventElapsedTime(&ms, start, stop);

    // copy result back to host
    cudaMemcpy(hC, dC, n * n * sizeof(float), cudaMemcpyDeviceToHost);

    // print out time, first element, and last element
    std::printf("%f\n", hC[n * n - 1]);
    std::printf("%f\n", ms);

    // clean up events
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    // free device memory
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);

    // free host memory
    delete[] hA;
    delete[] hB;
    delete[] hC;

}