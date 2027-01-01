#include "nightline/police/PoliceSystem.h"
#include <algorithm>
#include <cmath>
namespace nightline::police {
PoliceSystem::PoliceSystem(Heat heat) noexcept:heat_(heat){}
HeatProfile PoliceSystem::profile(Heat heat) noexcept {
 switch(heat){
 case Heat::H1:return {2,20,false,false}; case Heat::H2:return {3,25,false,false};
 case Heat::H3:return {4,35,true,false}; case Heat::H4:return {5,45,false,true}; case Heat::H5:return {6,60,false,false};
 }
 return {2,20,false,false};
}
bool PoliceSystem::maySpawnUnit(double distance) const noexcept { return std::isfinite(distance)&&distance>=220.0; }
bool PoliceSystem::barricadeHasReadableGap(bool signalled) const noexcept { return signalled; }
UpdateResult PoliceSystem::update(const Situation& s) noexcept {
 // Reject invalid adapter data without advancing timers or triggering an arrest.
 if(!std::isfinite(s.secondsSinceVisual)||!std::isfinite(s.deltaSeconds)||!std::isfinite(s.playerSpeedKmh))
  return {phase_,cooldownProgress_,false,false};
 const auto p=profile(heat_); const bool visual=s.directVisual||s.recentCameraTrigger; bool arrested=false;
 if(visual){phase_=Phase::Pursuit;cooldownProgress_=0.0;}
 else if(s.secondsSinceVisual>0.0){phase_=Phase::Search;cooldownProgress_+=std::max(0.0,s.deltaSeconds)*(s.hideout?1.8:1.0);if(cooldownProgress_>=static_cast<double>(p.cooldownSeconds))phase_=Phase::Cooldown;}
 else {phase_=Phase::Cooldown;cooldownProgress_=static_cast<double>(p.cooldownSeconds);}
 if(s.playerSpeedKmh<12.0&&s.surroundedByPatrols)lowSpeedSurroundedSeconds_+=std::max(0.0,s.deltaSeconds);else lowSpeedSurroundedSeconds_=0.0;
 if(lowSpeedSurroundedSeconds_>=3.5){arrested=true;lowSpeedSurroundedSeconds_=0.0;}
 const bool workshop=phase_==Phase::Cooldown||(!visual&&s.secondsSinceVisual>5.0);
 return {phase_,cooldownProgress_,workshop,arrested};
}
ArrestResult PoliceSystem::resolveArrest(std::int64_t credits,std::int64_t requestedFine,const std::string& garage) noexcept {
 const auto balance=std::max<std::int64_t>(0,credits);const auto fine=std::clamp<std::int64_t>(requestedFine,250,1500);const auto paid=std::min(balance,fine);
 heat_=Heat::H1;phase_=Phase::Cooldown;cooldownProgress_=0.0;lowSpeedSurroundedSeconds_=0.0;
 return {true,paid,balance-paid,heat_,garage};
}
}