#pragma once
#include <cstddef>
#include <cstdint>
#include <vector>
namespace nightline::traffic {
struct Vec2 { double x{0.0}; double y{0.0}; };
enum class RoadKind : std::uint8_t { City, Highway };
struct TrafficProfile { std::size_t maxActiveVehicles{12}; };
struct PlayerFrame { Vec2 position; Vec2 forward{1.0,0.0}; RoadKind road{RoadKind::City}; };
struct SpawnCandidate { Vec2 position; std::uint32_t laneId{0}; };
struct TrafficVehicle { std::uint64_t id{0}; Vec2 position; std::uint32_t laneId{0}; bool active{true}; };
struct TrafficDirective { bool requestsLaneChange{false}; bool indicatorAcknowledged{false}; bool crossingConflict{false}; bool blindCurve{false}; bool raceActive{false}; bool requestsHardBrake{false}; };
struct TrafficResponse { bool indicatorOn{false}; bool laneChangeAllowed{false}; bool hornCue{false}; bool brakeLightsCue{false}; bool hardBrakeAllowed{true}; };
class TrafficSystem {
public:
 explicit TrafficSystem(TrafficProfile profile);
 bool canSpawn(const PlayerFrame& player,const SpawnCandidate& candidate) const noexcept;
 bool add(const PlayerFrame& player,const SpawnCandidate& candidate,std::uint64_t id);
 void deactivate(std::uint64_t id) noexcept;
 TrafficResponse evaluate(const TrafficDirective& directive) const noexcept;
 std::size_t activeCount() const noexcept;
 std::size_t capacity() const noexcept { return profile_.maxActiveVehicles; }
 const std::vector<TrafficVehicle>& vehicles() const noexcept { return vehicles_; }
private: TrafficProfile profile_; std::vector<TrafficVehicle> vehicles_;
};
}