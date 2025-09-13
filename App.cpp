#include <stdio.h>
#include <sgx_urts.h>
#include "Enclave_u.h"

static const char* ENCLAVE_FILE = "enclave.signed.so";

void ocall_print(const char* msg) {
    printf("%s\n", msg);
}

int main() {
    sgx_enclave_id_t eid = 0;

    sgx_status_t ret = sgx_create_enclave(ENCLAVE_FILE, SGX_DEBUG_FLAG, nullptr, nullptr, &eid, nullptr);
    if (ret != SGX_SUCCESS) { printf("Create enclave failed: 0x%x\n", ret); return 1; }

    int retval = -1; // receives ECALL return value
    // Prototype: sgx_status_t ecall_add(sgx_enclave_id_t, int* retval, int a, int b);
    sgx_status_t ec = ecall_add(eid, &retval, 2, 40);
    if (ec != SGX_SUCCESS) { printf("ECALL failed: 0x%x\n", ec); sgx_destroy_enclave(eid); return 1; }

    printf("Host: result from enclave = %d\n", retval);

    sgx_destroy_enclave(eid);
    return 0;
}
