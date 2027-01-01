#include "nightline/traffic/TrafficSystem.h"
#include <iostream>
#include <limits>
#include <stdexcept>
using namespace nightline::traffic;
#define CHECK(x) do { if(!(x)){std::cerr<<"FAIL: "<<#x<<" line "<<__LINE__<<"\n";return 1;} } while(false)
int main(){
 TrafficSystem city({12});PlayerFrame p{{0,0},{1,0},RoadKind::City};
 CHECK(!city.canSpawn(p,{{89,0},1}));CHECK(city.canSpawn(p,{{0,-10},1}));CHECK(city.canSpawn(p,{{-10,0},1}));CHECK(city.canSpawn(p,{{-90,0},1}));CHECK(!city.canSpawn(p,{{89.9,0},1}));CHECK(city.canSpawn(p,{{90,0},1}));
 CHECK(city.add(p,{{-100,0},1},1));CHECK(!city.add(p,{{-110,0},2},1));
 for(std::uint64_t id=2;id<=12;++id) CHECK(city.add(p,{{-100.0-static_cast<double>(id),static_cast<double>(id)},static_cast<std::uint32_t>(id)},id));
 CHECK(city.activeCount()==12U);CHECK(!city.add(p,{{-200,30},3},13));city.deactivate(1);CHECK(city.activeCount()==11U);CHECK(city.add(p,{{-200,40},4},13));CHECK(city.vehicles().size()==12U);CHECK(!city.canSpawn(p,{{std::numeric_limits<double>::quiet_NaN(),0},5}));
 TrafficSystem highway({22});PlayerFrame h{{0,0},{1,0},RoadKind::Highway};CHECK(!highway.canSpawn(h,{{159,0},1}));CHECK(highway.canSpawn(h,{{160,0},1}));
 const auto pending=city.evaluate({true,false,false,false,false,false});CHECK(pending.indicatorOn&&!pending.laneChangeAllowed);const auto signalled=city.evaluate({true,true,false,false,false,false});CHECK(signalled.laneChangeAllowed);
 const auto crossing=city.evaluate({false,false,true,false,false,false});CHECK(crossing.hornCue&&crossing.brakeLightsCue);
 const auto curve=city.evaluate({false,false,false,true,true,true});CHECK(!curve.hardBrakeAllowed);
 bool rejected=false;try{TrafficSystem invalid({23});}catch(const std::invalid_argument&){rejected=true;}CHECK(rejected);
 std::cout<<"TrafficSystemTests: all checks passed\n";return 0;
}