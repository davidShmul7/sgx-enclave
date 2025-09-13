#include "Enclave_t.h"
#include <string>

int ecall_add(int a, int b) {
    int sum = a + b;
    std::string msg = "Enclave: computed sum = " + std::to_string(sum);
    ocall_print(msg.c_str());
    return sum;
}
