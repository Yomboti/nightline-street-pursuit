#include "nightline/traffic/TrafficSystem.h"
#include <algorithm>
#include <cmath>
#include <stdexcept>
namespace nightline::traffic {
TrafficSystem::TrafficSystem(TrafficProfile profile):profile_(profile) {
 if(profile_.maxActiveVehicles<12U||profile_.maxActiveVehicles>22U) throw std::invalid_argument("Traffic capacity must follow the canonical 12-22 mobile range");
 vehicles_.reserve(profile_.maxActiveVehicles);
}
bool TrafficSystem::canSpawn(const PlayerFrame& player,const SpawnCandidate& candidate) const noexcept {
 const double dx=candidate.position.x-player.position.x,dy=candidate.position.y-player.position.y;
 const double d2=dx*dx+dy*dy;
 const double minDistance=player.road==RoadKind::City?90.0:160.0;
 if(!std::isfinite(player.position.x)||!std::isfinite(player.position.y)||!std::isfinite(candidate.position.x)||!std::isfinite(candidate.position.y)||!std::isfinite(dx)||!std::isfinite(dy)||!std::isfinite(d2)||!std::isfinite(player.forward.x)||!std::isfinite(player.forward.y)||std::hypot(player.forward.x,player.forward.y)<=0.0) return false;
 const double forwardDot=dx*player.forward.x+dy*player.forward.y;
 // The Bible does not specify a cone angle; conservatively protect the entire forward half-plane.
 return !(forwardDot>0.0&&d2<minDistance*minDistance);
}
bool TrafficSystem::add(const PlayerFrame& player,const SpawnCandidate& candidate,std::uint64_t id) {
 if(activeCount()>=profile_.maxActiveVehicles||!canSpawn(player,candidate)) return false;
 const auto duplicate=std::find_if(vehicles_.begin(),vehicles_.end(),[id](const TrafficVehicle& v){return v.active&&v.id==id;});
 if(duplicate!=vehicles_.end()) return false;
 const auto freeSlot=std::find_if(vehicles_.begin(),vehicles_.end(),[](const TrafficVehicle& v){return !v.active;});
 if(freeSlot!=vehicles_.end()) *freeSlot={id,candidate.position,candidate.laneId,true};
 else vehicles_.push_back({id,candidate.position,candidate.laneId,true});
 return true;
}
void TrafficSystem::deactivate(std::uint64_t id) noexcept { for(auto& v:vehicles_) if(v.id==id) v.active=false; }
TrafficResponse TrafficSystem::evaluate(const TrafficDirective& d) const noexcept {
 TrafficResponse r; r.indicatorOn=d.requestsLaneChange; r.laneChangeAllowed=d.requestsLaneChange&&d.indicatorAcknowledged;
 r.hornCue=d.crossingConflict; r.brakeLightsCue=d.crossingConflict; r.hardBrakeAllowed=!(d.requestsHardBrake&&d.blindCurve&&d.raceActive); return r;
}
std::size_t TrafficSystem::activeCount() const noexcept { return static_cast<std::size_t>(std::count_if(vehicles_.begin(),vehicles_.end(),[](const TrafficVehicle& v){return v.active;})); }
}