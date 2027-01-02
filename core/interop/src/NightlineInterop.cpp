#define NIGHTLINE_INTEROP_BUILD
#include "nightline/interop/NightlineInterop.h"
#include "nightline/police/PoliceSystem.h"
#include "nightline/traffic/TrafficSystem.h"
#include <new>
#include <string>

struct NLPoliceHandle {
    explicit NLPoliceHandle(nightline::police::Heat heat) noexcept : system(heat) {}
    nightline::police::PoliceSystem system;
};

struct NLTrafficHandle {
    explicit NLTrafficHandle(std::size_t capacity) : system({capacity}) {}
    nightline::traffic::TrafficSystem system;
};

namespace {
bool validUtf8(const char* data, uint32_t size) noexcept {
    if (size == 0) return true;
    if (data == nullptr) return false;
    uint32_t i = 0;
    while (i < size) {
        const auto c = static_cast<unsigned char>(data[i]);
        if (c <= 0x7fU) { ++i; continue; }
        uint32_t count = 0;
        uint32_t code = 0;
        if ((c & 0xe0U) == 0xc0U) { count = 1; code = c & 0x1fU; if (code < 2U) return false; }
        else if ((c & 0xf0U) == 0xe0U) { count = 2; code = c & 0x0fU; }
        else if ((c & 0xf8U) == 0xf0U) { count = 3; code = c & 0x07U; }
        else return false;
        if (i + count >= size) return false;
        for (uint32_t j = 1; j <= count; ++j) {
            const auto next = static_cast<unsigned char>(data[i + j]);
            if ((next & 0xc0U) != 0x80U) return false;
            code = (code << 6U) | (next & 0x3fU);
        }
        if ((count == 2U && code < 0x800U) ||
            (count == 3U && code < 0x10000U) ||
            code > 0x10ffffU || (code >= 0xd800U && code <= 0xdfffU)) return false;
        i += count + 1U;
    }
    return true;
}
namespace {
bool validTrafficInputs(const NLTrafficPlayerFrameV1* player,
                        const NLTrafficSpawnCandidateV1* candidate) noexcept {
    return player != nullptr && candidate != nullptr &&
        player->struct_size >= sizeof(NLTrafficPlayerFrameV1) &&
        candidate->struct_size >= sizeof(NLTrafficSpawnCandidateV1) &&
        player->road_kind <= 1U;
}
nightline::traffic::PlayerFrame toPlayerFrame(const NLTrafficPlayerFrameV1& p) noexcept {
    return {{p.position_x, p.position_y}, {p.forward_x, p.forward_y},
        static_cast<nightline::traffic::RoadKind>(p.road_kind)};
}
nightline::traffic::SpawnCandidate toSpawnCandidate(const NLTrafficSpawnCandidateV1& c) noexcept {
    return {{c.position_x, c.position_y}, c.lane_id};
}
}
}

extern "C" {
uint32_t nl_interop_abi_version(void) { return NL_INTEROP_ABI_VERSION; }

NLInteropStatus nl_police_create(uint8_t heat, NLPoliceHandle** out_handle) {
    if (out_handle == nullptr) return NL_INTEROP_INVALID_ARGUMENT;
    *out_handle = nullptr;
    if (heat < 1U || heat > 5U) return NL_INTEROP_INVALID_ARGUMENT;
    auto* handle = new (std::nothrow) NLPoliceHandle(static_cast<nightline::police::Heat>(heat));
    if (handle == nullptr) return NL_INTEROP_OUT_OF_MEMORY;
    *out_handle = handle;
    return NL_INTEROP_OK;
}

void nl_police_destroy(NLPoliceHandle* handle) { delete handle; }

NLInteropStatus nl_police_update(
    NLPoliceHandle* handle,
    const NLPoliceSituationV1* situation,
    NLPoliceUpdateV1* out_result) {
    if (handle == nullptr || situation == nullptr || out_result == nullptr)
        return NL_INTEROP_INVALID_ARGUMENT;
    if (situation->struct_size < sizeof(NLPoliceSituationV1) ||
        out_result->struct_size < sizeof(NLPoliceUpdateV1))
        return NL_INTEROP_ABI_MISMATCH;
    if (situation->direct_visual > 1U || situation->recent_camera_trigger > 1U ||
        situation->hideout > 1U || situation->surrounded_by_patrols > 1U)
        return NL_INTEROP_INVALID_ARGUMENT;
    try {
        const nightline::police::Situation input{
            situation->direct_visual != 0U,
            situation->recent_camera_trigger != 0U,
            situation->hideout != 0U,
            situation->seconds_since_visual,
            situation->delta_seconds,
            situation->player_speed_kmh,
            situation->surrounded_by_patrols != 0U
        };
        const auto result = handle->system.update(input);
        out_result->phase = static_cast<uint8_t>(result.phase);
        out_result->workshop_allowed = result.workshopAllowed ? 1U : 0U;
        out_result->arrest_triggered = result.arrestTriggered ? 1U : 0U;
        out_result->reserved = 0U;
        out_result->cooldown_progress_seconds = result.cooldownProgressSeconds;
        return NL_INTEROP_OK;
    } catch (...) { return NL_INTEROP_INTERNAL_ERROR; }
}

NLInteropStatus nl_police_resolve_arrest(
    NLPoliceHandle* handle,
    const NLPoliceArrestRequestV1* request,
    NLPoliceArrestResultV1* out_result) {
    if (handle == nullptr || request == nullptr || out_result == nullptr)
        return NL_INTEROP_INVALID_ARGUMENT;
    if (request->struct_size < sizeof(NLPoliceArrestRequestV1) ||
        out_result->struct_size < sizeof(NLPoliceArrestResultV1))
        return NL_INTEROP_ABI_MISMATCH;
    if (!validUtf8(request->safe_garage_utf8, request->safe_garage_bytes))
        return NL_INTEROP_INVALID_ARGUMENT;
    try {
        const std::string garage(request->safe_garage_utf8 == nullptr ? "" : request->safe_garage_utf8,
                                 request->safe_garage_bytes);
        const auto result = handle->system.resolveArrest(request->credits, request->requested_fine, garage);
        out_result->arrested = result.arrested ? 1U : 0U;
        out_result->resulting_heat = static_cast<uint8_t>(result.resultingHeat);
        out_result->reserved[0] = 0U;
        out_result->reserved[1] = 0U;
        out_result->fine_paid = result.finePaid;
        out_result->remaining_credits = result.remainingCredits;
        return NL_INTEROP_OK;
    } catch (...) { return NL_INTEROP_INTERNAL_ERROR; }
}

NLInteropStatus nl_traffic_create(uint32_t capacity, NLTrafficHandle** out_handle) {
    if (out_handle == nullptr) return NL_INTEROP_INVALID_ARGUMENT;
    *out_handle = nullptr;
    if (capacity < 12U || capacity > 22U) return NL_INTEROP_INVALID_ARGUMENT;
    try {
        auto* handle = new (std::nothrow) NLTrafficHandle(static_cast<std::size_t>(capacity));
        if (handle == nullptr) return NL_INTEROP_OUT_OF_MEMORY;
        *out_handle = handle;
        return NL_INTEROP_OK;
    } catch (...) { return NL_INTEROP_INVALID_ARGUMENT; }
}

void nl_traffic_destroy(NLTrafficHandle* handle) { delete handle; }



NLInteropStatus nl_traffic_can_spawn(
    NLTrafficHandle* handle, const NLTrafficPlayerFrameV1* player,
    const NLTrafficSpawnCandidateV1* candidate, uint8_t* out_allowed) {
    if (handle == nullptr || out_allowed == nullptr ||
        !validTrafficInputs(player, candidate)) return NL_INTEROP_INVALID_ARGUMENT;
    *out_allowed = handle->system.canSpawn(toPlayerFrame(*player), toSpawnCandidate(*candidate)) ? 1U : 0U;
    return NL_INTEROP_OK;
}

NLInteropStatus nl_traffic_add(
    NLTrafficHandle* handle, const NLTrafficPlayerFrameV1* player,
    const NLTrafficSpawnCandidateV1* candidate, uint64_t vehicle_id, uint8_t* out_added) {
    if (handle == nullptr || out_added == nullptr ||
        !validTrafficInputs(player, candidate)) return NL_INTEROP_INVALID_ARGUMENT;
    try {
        *out_added = handle->system.add(toPlayerFrame(*player), toSpawnCandidate(*candidate), vehicle_id) ? 1U : 0U;
        return NL_INTEROP_OK;
    } catch (...) { return NL_INTEROP_INTERNAL_ERROR; }
}

NLInteropStatus nl_traffic_deactivate(NLTrafficHandle* handle, uint64_t vehicle_id) {
    if (handle == nullptr) return NL_INTEROP_INVALID_ARGUMENT;
    handle->system.deactivate(vehicle_id);
    return NL_INTEROP_OK;
}

NLInteropStatus nl_traffic_evaluate(
    NLTrafficHandle* handle, const NLTrafficDirectiveV1* directive,
    NLTrafficResponseV1* out_response) {
    if (handle == nullptr || directive == nullptr || out_response == nullptr)
        return NL_INTEROP_INVALID_ARGUMENT;
    if (directive->struct_size < sizeof(NLTrafficDirectiveV1) ||
        out_response->struct_size < sizeof(NLTrafficResponseV1)) return NL_INTEROP_ABI_MISMATCH;
    if (directive->requests_lane_change > 1U || directive->indicator_acknowledged > 1U ||
        directive->crossing_conflict > 1U || directive->blind_curve > 1U ||
        directive->race_active > 1U || directive->requests_hard_brake > 1U)
        return NL_INTEROP_INVALID_ARGUMENT;
    const auto result = handle->system.evaluate({
        directive->requests_lane_change != 0U,
        directive->indicator_acknowledged != 0U,
        directive->crossing_conflict != 0U,
        directive->blind_curve != 0U,
        directive->race_active != 0U,
        directive->requests_hard_brake != 0U
    });
    out_response->indicator_on = result.indicatorOn ? 1U : 0U;
    out_response->lane_change_allowed = result.laneChangeAllowed ? 1U : 0U;
    out_response->horn_cue = result.hornCue ? 1U : 0U;
    out_response->brake_lights_cue = result.brakeLightsCue ? 1U : 0U;
    out_response->hard_brake_allowed = result.hardBrakeAllowed ? 1U : 0U;
    return NL_INTEROP_OK;
}

NLInteropStatus nl_traffic_active_count(NLTrafficHandle* handle, uint32_t* out_count) {
    if (handle == nullptr || out_count == nullptr) return NL_INTEROP_INVALID_ARGUMENT;
    *out_count = static_cast<uint32_t>(handle->system.activeCount());
    return NL_INTEROP_OK;
}
}
