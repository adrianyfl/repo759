#include "matmul.cuh"
#include <random>
#include <cstdio>
#include <cstdlib>

int main(int argc, char** argv) {
    unsigned int n = std::atoi(argv[1]);
    unsigned int block_dim = std::atoi(argv[2]);

    std::random_device rd;
    std::mt19937 gen(rd());
    // rng float values from -1.0 to 1.0
    std::uniform_real_distribution<float> dist(-1.0f, 1.0f);

    // create CUDA events for timing
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    float ms = 0;

    // RUN MATMUL1
    // allocate unified memory
    int *hA1, *hB1, *hC1;
    cudaMallocManaged(&hA1, n * n * sizeof(int));
    cudaMallocManaged(&hB1, n * n * sizeof(int));
    cudaMallocManaged(&hC1, n * n * sizeof(int));
    for (unsigned int i = 0; i < n * n; i++) {
        hA1[i] = static_cast<int>(dist(gen) * 100);
        hB1[i] = static_cast<int>(dist(gen) * 100);
        hC1[i] = 0;
    }
    // record start
    cudaEventRecord(start);
    // run matmul
    matmul_1(hA1, hB1, hC1, n, block_dim);
    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    // get time
    cudaEventElapsedTime(&ms, start, stop);
    // print out time, first element, and last element
    std::printf("%d\n", hC1[0]);
    std::printf("%d\n", hC1[n * n - 1]);
    std::printf("%f\n", ms);
    // free unified memory
    cudaFree(hA1);
    cudaFree(hB1);
    cudaFree(hC1);

    // RUN MATMUL2
    // allocate unified memory
    float *hA2, *hB2, *hC2;
    cudaMallocManaged(&hA2, n * n * sizeof(float));
    cudaMallocManaged(&hB2, n * n * sizeof(float));
    cudaMallocManaged(&hC2, n * n * sizeof(float));
    for (unsigned int i = 0; i < n * n; i++) {
        hA2[i] = dist(gen);
        hB2[i] = dist(gen);
        hC2[i] = 0.0f;
    }
    // record start
    cudaEventRecord(start);
    // run matmul
    matmul_2(hA2, hB2, hC2, n, block_dim);
    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    // get time
    cudaEventElapsedTime(&ms, start, stop);
    // print out time, first element, and last element
    std::printf("%f\n", hC2[0]);
    std::printf("%f\n", hC2[n * n - 1]);
    std::printf("%f\n", ms);
    // free unified memory
    cudaFree(hA2);
    cudaFree(hB2);
    cudaFree(hC2);

    // RUN MATMUL3
    // allocate unified memory
    double *hA3, *hB3, *hC3;
    cudaMallocManaged(&hA3, n * n * sizeof(double));
    cudaMallocManaged(&hB3, n * n * sizeof(double));
    cudaMallocManaged(&hC3, n * n * sizeof(double));
    for (unsigned int i = 0; i < n * n; i++) {
        hA3[i] = dist(gen);
        hB3[i] = dist(gen);
        hC3[i] = 0.0;
    }
    // record start
    cudaEventRecord(start);
    // run matmul
    matmul_3(hA3, hB3, hC3, n, block_dim);
    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    // get time
    cudaEventElapsedTime(&ms, start, stop);
    // print out time, first element, and last element
    std::printf("%f\n", hC3[0]);
    std::printf("%f\n", hC3[n * n - 1]);
    std::printf("%f\n", ms);
    // free unified memory
    cudaFree(hA3);
    cudaFree(hB3);
    cudaFree(hC3);

    // clean up events
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

}