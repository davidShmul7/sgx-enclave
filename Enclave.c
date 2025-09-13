#include "Enclave_t.h"
#include <stdio.h>

int ecall_add(int a, int b) {
    int sum = a + b;
    char msg[64];
    snprintf(msg, sizeof(msg), "Enclave: computed sum = %d", sum);
    ocall_print(msg);   // OCALL to host
    return sum;
}
