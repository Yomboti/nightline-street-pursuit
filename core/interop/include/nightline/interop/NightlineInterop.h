#pragma once
#include <stdint.h>
#if defined(_WIN32)
  #if defined(NIGHTLINE_INTEROP_BUILD)
    #define NL_INTEROP_API __declspec(dllexport)
  #else
    #define NL_INTEROP_API __declspec(dllimport)
  #endif
#else
  #define NL_INTEROP_API __attribute__((visibility("default")))
#endif
#ifdef __cplusplus
extern "C" {
#endif

typedef struct NLPoliceHandle NLPoliceHandle;

typedef enum NLInteropStatus {
    NL_INTEROP_OK = 0,
    NL_INTEROP_INVALID_ARGUMENT = 1,
    NL_INTEROP_ABI_MISMATCH = 2,
    NL_INTEROP_OUT_OF_MEMORY = 3,
    NL_INTEROP_INTERNAL_ERROR = 4
} NLInteropStatus;

typedef struct NLPoliceSituationV1 {
    uint32_t struct_size;
    uint8_t direct_visual;
    uint8_t recent_camera_trigger;
    uint8_t hideout;
    uint8_t surrounded_by_patrols;
    double seconds_since_visual;
    double delta_seconds;
    double player_speed_kmh;
} NLPoliceSituationV1;

typedef struct NLPoliceUpdateV1 {
    uint32_t struct_size;
    uint8_t phase;
    uint8_t workshop_allowed;
    uint8_t arrest_triggered;
    uint8_t reserved;
    double cooldown_progress_seconds;
} NLPoliceUpdateV1;

typedef struct NLPoliceArrestRequestV1 {
    uint32_t struct_size;
    int64_t credits;
    int64_t requested_fine;
    const char* safe_garage_utf8;
    uint32_t safe_garage_bytes;
} NLPoliceArrestRequestV1;

typedef struct NLPoliceArrestResultV1 {
    uint32_t struct_size;
    uint8_t arrested;
    uint8_t resulting_heat;
    uint8_t reserved[2];
    int64_t fine_paid;
    int64_t remaining_credits;
} NLPoliceArrestResultV1;

#define NL_INTEROP_ABI_VERSION 1U

NL_INTEROP_API uint32_t nl_interop_abi_version(void);
NL_INTEROP_API NLInteropStatus nl_police_create(uint8_t heat, NLPoliceHandle** out_handle);
NL_INTEROP_API void nl_police_destroy(NLPoliceHandle* handle);
NL_INTEROP_API NLInteropStatus nl_police_update(
    NLPoliceHandle* handle,
    const NLPoliceSituationV1* situation,
    NLPoliceUpdateV1* out_result);
NL_INTEROP_API NLInteropStatus nl_police_resolve_arrest(
    NLPoliceHandle* handle,
    const NLPoliceArrestRequestV1* request,
    NLPoliceArrestResultV1* out_result);

#ifdef __cplusplus
}
#endif
