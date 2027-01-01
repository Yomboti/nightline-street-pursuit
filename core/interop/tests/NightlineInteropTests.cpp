#include "nightline/interop/NightlineInterop.h"
#include <cstring>
#include <iostream>
#define CHECK(x) do { if(!(x)){std::cerr<<"FAIL: "<<#x<<" line "<<__LINE__<<"\n";return 1;} } while(false)

int main() {
    CHECK(nl_interop_abi_version() == NL_INTEROP_ABI_VERSION);
    NLPoliceHandle* handle = nullptr;
    CHECK(nl_police_create(0U, &handle) == NL_INTEROP_INVALID_ARGUMENT);
    CHECK(handle == nullptr);
    CHECK(nl_police_create(3U, &handle) == NL_INTEROP_OK);
    CHECK(handle != nullptr);

    NLPoliceSituationV1 situation{};
    situation.struct_size = sizeof(situation);
    situation.direct_visual = 1U;
    situation.delta_seconds = 1.0;
    situation.player_speed_kmh = 40.0;
    NLPoliceUpdateV1 update{};
    update.struct_size = sizeof(update);
    CHECK(nl_police_update(handle, &situation, &update) == NL_INTEROP_OK);
    CHECK(update.phase == 1U);
    CHECK(update.workshop_allowed == 0U);

    situation.struct_size = 0U;
    CHECK(nl_police_update(handle, &situation, &update) == NL_INTEROP_ABI_MISMATCH);
    situation.struct_size = sizeof(situation);
    situation.hideout = 2U;
    CHECK(nl_police_update(handle, &situation, &update) == NL_INTEROP_INVALID_ARGUMENT);
    situation.hideout = 0U;

    const char garage[] = "LOC-MET-02";
    NLPoliceArrestRequestV1 request{};
    request.struct_size = sizeof(request);
    request.credits = 100;
    request.requested_fine = 900;
    request.safe_garage_utf8 = garage;
    request.safe_garage_bytes = static_cast<uint32_t>(std::strlen(garage));
    NLPoliceArrestResultV1 arrest{};
    arrest.struct_size = sizeof(arrest);
    CHECK(nl_police_resolve_arrest(handle, &request, &arrest) == NL_INTEROP_OK);
    CHECK(arrest.arrested == 1U && arrest.resulting_heat == 1U);
    CHECK(arrest.fine_paid == 100 && arrest.remaining_credits == 0);

    const char invalidUtf8[] = {static_cast<char>(0xc0), static_cast<char>(0xaf)};
    request.safe_garage_utf8 = invalidUtf8;
    request.safe_garage_bytes = 2U;
    CHECK(nl_police_resolve_arrest(handle, &request, &arrest) == NL_INTEROP_INVALID_ARGUMENT);

    nl_police_destroy(handle);
    nl_police_destroy(nullptr);
    CHECK(nl_police_update(nullptr, &situation, &update) == NL_INTEROP_INVALID_ARGUMENT);
    std::cout << "NightlineInteropTests: all checks passed\n";
    return 0;
}
