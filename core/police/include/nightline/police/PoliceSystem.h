#pragma once
#include <cstdint>
#include <string>
namespace nightline::police {
enum class Heat : std::uint8_t { H1=1,H2=2,H3=3,H4=4,H5=5 };
enum class Phase : std::uint8_t { Cooldown, Pursuit, Search };
struct HeatProfile { std::uint8_t unitCount; std::uint16_t cooldownSeconds; bool brumaShield; bool vantaPursuit; };
struct Situation { bool directVisual{false}; bool recentCameraTrigger{false}; bool hideout{false}; double secondsSinceVisual{0.0}; double deltaSeconds{0.0}; double playerSpeedKmh{0.0}; bool surroundedByPatrols{false}; };
struct UpdateResult { Phase phase{Phase::Cooldown}; double cooldownProgressSeconds{0.0}; bool workshopAllowed{false}; bool arrestTriggered{false}; };
struct ArrestResult { bool arrested{false}; std::int64_t finePaid{0}; std::int64_t remainingCredits{0}; Heat resultingHeat{Heat::H1}; std::string safeGarageId; };
class PoliceSystem {
public:
 explicit PoliceSystem(Heat heat=Heat::H1) noexcept;
 static HeatProfile profile(Heat heat) noexcept;
 bool maySpawnUnit(double visibleDistanceMetres) const noexcept;
 bool barricadeHasReadableGap(bool gapSignalled) const noexcept;
 UpdateResult update(const Situation& situation) noexcept;
 ArrestResult resolveArrest(std::int64_t credits,std::int64_t requestedFine,const std::string& safeGarageId) noexcept;
 Heat heat() const noexcept { return heat_; }
 Phase phase() const noexcept { return phase_; }
private:
 Heat heat_; Phase phase_{Phase::Cooldown}; double cooldownProgress_{0.0}; double lowSpeedSurroundedSeconds_{0.0};
};
}