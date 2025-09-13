# Use '>' instead of a Tab for recipe lines
.RECIPEPREFIX := >

SGX_SDK ?= /opt/intel/sgxsdk
EDGER8R := $(SGX_SDK)/bin/x64/sgx_edger8r
SIGNER  := $(SGX_SDK)/bin/x64/sgx_sign

SGX_INC := -I$(SGX_SDK)/include
TRUSTED_INC := -I$(SGX_SDK)/include/tlibc -I$(SGX_SDK)/include/libcxx
SGX_LIB := -L$(SGX_SDK)/lib64

# Host (simulation)
URTS_LIB := -lsgx_urts_sim
UAESVC_LIB := -lsgx_uae_service_sim

# Enclave link flags/libs (simulation) -- C only
ENCLAVE_LINK_FLAGS := \
  -Wl,--no-undefined -nostdlib -nodefaultlibs -nostartfiles \
  -Wl,-Bsymbolic -Wl,-pie -Wl,--export-dynamic -Wl,-z,relro,-z,now -Wl,--defsym,__ImageBase=0
ENCLAVE_LIBS := \
  -Wl,--whole-archive -lsgx_trts_sim -Wl,--no-whole-archive \
  -Wl,--start-group -lsgx_tstdc -lsgx_tcrypto -lsgx_tservice_sim -Wl,--end-group

CFLAGS_TRUSTED := -O2 -fPIC -fvisibility=hidden -Wl,-Bsymbolic -std=c11
CXXFLAGS_HOST := -std=c++17 -O2

all: enclave.signed.so app

# --- Generate glue from EDL (must happen before compiling) ---
Enclave_t.c Enclave_t.h: Enclave.edl
> $(EDGER8R) --trusted Enclave.edl --search-path $(SGX_SDK)/include

Enclave_u.c Enclave_u.h: Enclave.edl
> $(EDGER8R) --untrusted Enclave.edl --search-path $(SGX_SDK)/include

# --- Enclave (C) ---
# Make Enclave.o depend on Enclave_t.h so edger8r runs first
Enclave.o: Enclave.c Enclave_t.h
> gcc $(CFLAGS_TRUSTED) -c Enclave.c $(SGX_INC) $(TRUSTED_INC)

Enclave_t.o: Enclave_t.c Enclave_t.h
> gcc $(CFLAGS_TRUSTED) -c Enclave_t.c $(SGX_INC) $(TRUSTED_INC)

enclave.so: Enclave.o Enclave_t.o
> gcc -o enclave.so Enclave.o Enclave_t.o $(SGX_LIB) $(ENCLAVE_LINK_FLAGS) $(ENCLAVE_LIBS)

enclave.signed.so: enclave.so Enclave.config.xml
> $(SIGNER) sign -key Enclave_private.pem \
>   -enclave enclave.so -out $@ -config Enclave.config.xml

# --- Host (C++) ---
Enclave_u.o: Enclave_u.c Enclave_u.h
> g++ $(CXXFLAGS_HOST) -c Enclave_u.c $(SGX_INC)

App.o: App.cpp
> g++ $(CXXFLAGS_HOST) -c App.cpp $(SGX_INC)

app: Enclave_u.o App.o
> g++ Enclave_u.o App.o -o app $(SGX_LIB) $(URTS_LIB) $(UAESVC_LIB) -lpthread -ldl

clean:
> rm -f *.o app enclave.so enclave.signed.so Enclave_u.* Enclave_t.*
