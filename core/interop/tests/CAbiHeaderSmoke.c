#include "nightline/interop/NightlineInterop.h"

uint32_t nightline_c_abi_header_smoke(void) {
    NLPoliceSituationV1 police = {0};
    NLTrafficPlayerFrameV1 traffic = {0};
    police.struct_size = (uint32_t)sizeof(police);
    traffic.struct_size = (uint32_t)sizeof(traffic);
    return (uint32_t)(NL_INTEROP_ABI_VERSION + police.struct_size + traffic.struct_size);
}
