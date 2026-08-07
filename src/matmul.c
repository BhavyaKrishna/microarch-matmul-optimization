#include <stdio.h>
#include <stdlib.h>

#define N 512

void matmul_naive(double *A, double *B, double *C, int n) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++) {
            double sum = 0.0;
            for (int k = 0; k < n; k++)
                sum += A[i*n + k] * B[k*n + j];
            C[i*n + j] = sum;
        }
}

int main() {
    double *A = malloc(N*N*sizeof(double));
    double *B = malloc(N*N*sizeof(double));
    double *C = malloc(N*N*sizeof(double));

    for (int i = 0; i < N*N; i++) { A[i] = 1.0; B[i] = 2.0; }

    matmul_naive(A, B, C, N);

    printf("C[0]=%f C[last]=%f\n", C[0], C[N*N-1]);
    free(A); free(B); free(C);
    return 0;
}
