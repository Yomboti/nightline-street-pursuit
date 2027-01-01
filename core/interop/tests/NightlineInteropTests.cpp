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

    NLTrafficHandle* traffic = nullptr;
    CHECK(nl_traffic_create(11U, &traffic) == NL_INTEROP_INVALID_ARGUMENT);
    CHECK(traffic == nullptr);
    CHECK(nl_traffic_create(12U, &traffic) == NL_INTEROP_OK);
    CHECK(traffic != nullptr);
    NLTrafficPlayerFrameV1 player{};
    player.struct_size = sizeof(player);
    player.forward_x = 1.0;
    player.road_kind = 0U;
    NLTrafficSpawnCandidateV1 candidate{};
    candidate.struct_size = sizeof(candidate);
    candidate.position_x = -100.0;
    candidate.lane_id = 7U;
    uint8_t allowed = 0U;
    CHECK(nl_traffic_can_spawn(traffic, &player, &candidate, &allowed) == NL_INTEROP_OK);
    CHECK(allowed == 1U);
    uint8_t added = 0U;
    CHECK(nl_traffic_add(traffic, &player, &candidate, 101U, &added) == NL_INTEROP_OK);
    CHECK(added == 1U);
    uint32_t active = 0U;
    CHECK(nl_traffic_active_count(traffic, &active) == NL_INTEROP_OK && active == 1U);
    CHECK(nl_traffic_add(traffic, &player, &candidate, 101U, &added) == NL_INTEROP_OK);
    CHECK(added == 0U);
    NLTrafficDirectiveV1 directive{};
    directive.struct_size = sizeof(directive);
    directive.blind_curve = 1U;
    directive.race_active = 1U;
    directive.requests_hard_brake = 1U;
    NLTrafficResponseV1 response{};
    response.struct_size = sizeof(response);
    CHECK(nl_traffic_evaluate(traffic, &directive, &response) == NL_INTEROP_OK);
    CHECK(response.hard_brake_allowed == 0U);
    directive.crossing_conflict = 1U;
    CHECK(nl_traffic_evaluate(traffic, &directive, &response) == NL_INTEROP_OK);
    CHECK(response.horn_cue == 1U && response.brake_lights_cue == 1U);
    CHECK(nl_traffic_deactivate(traffic, 101U) == NL_INTEROP_OK);
    CHECK(nl_traffic_active_count(traffic, &active) == NL_INTEROP_OK && active == 0U);
    candidate.struct_size = 0U;
    CHECK(nl_traffic_can_spawn(traffic, &player, &candidate, &allowed) == NL_INTEROP_INVALID_ARGUMENT);
    nl_traffic_destroy(traffic);
    nl_traffic_destroy(nullptr);
    std::cout << "NightlineInteropTests: all checks passed\n";
    return 0;
}
