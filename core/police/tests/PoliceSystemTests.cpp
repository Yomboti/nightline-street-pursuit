#include "nightline/police/PoliceSystem.h"
#include <iostream>
#include <limits>
using namespace nightline::police;
#define CHECK(x) do { if(!(x)){std::cerr<<"FAIL: "<<#x<<" line "<<__LINE__<<"\n";return 1;} } while(false)
int main(){
 const auto h1=PoliceSystem::profile(Heat::H1);CHECK(h1.unitCount==2&&h1.cooldownSeconds==20);
 const auto h2=PoliceSystem::profile(Heat::H2);CHECK(h2.unitCount==3&&h2.cooldownSeconds==25);
 const auto h3=PoliceSystem::profile(Heat::H3);CHECK(h3.unitCount==4&&h3.brumaShield&&h3.cooldownSeconds==35);
 const auto h4=PoliceSystem::profile(Heat::H4);CHECK(h4.unitCount==5&&h4.vantaPursuit&&h4.cooldownSeconds==45);
 const auto h5=PoliceSystem::profile(Heat::H5);CHECK(h5.unitCount==6&&h5.cooldownSeconds==60);
 PoliceSystem p(Heat::H3);CHECK(!p.maySpawnUnit(219.9));CHECK(p.maySpawnUnit(220));CHECK(!p.barricadeHasReadableGap(false));CHECK(p.barricadeHasReadableGap(true));
 auto r=p.update({true,false,false,0,1,20,false});CHECK(r.phase==Phase::Pursuit&&!r.workshopAllowed);
 r=p.update({false,false,false,1,1,20,false});CHECK(r.phase==Phase::Search&&!r.workshopAllowed);
 r=p.update({false,false,true,2,10,20,false});CHECK(r.phase==Phase::Search&&r.cooldownProgressSeconds==19.0);
 r=p.update({false,false,false,6,0,20,false});CHECK(r.workshopAllowed);
 const auto beforeInvalid=p.phase();
 r=p.update({false,false,false,std::numeric_limits<double>::quiet_NaN(),1,20,false});
 CHECK(r.phase==beforeInvalid&&!r.arrestTriggered&&!r.workshopAllowed);
 r=p.update({false,false,false,1,std::numeric_limits<double>::infinity(),20,false});
 CHECK(r.phase==beforeInvalid&&!r.arrestTriggered);
 r=p.update({false,false,false,0,1,11.9,true});CHECK(!r.arrestTriggered);r=p.update({false,false,false,0,2.0,11.9,true});CHECK(!r.arrestTriggered);r=p.update({false,false,false,0,1.5,11.9,true});CHECK(r.arrestTriggered);
 const auto arrest=p.resolveArrest(100,1500,"GARAGE-TEST");CHECK(arrest.finePaid==100&&arrest.remainingCredits==0&&arrest.resultingHeat==Heat::H1&&arrest.safeGarageId=="GARAGE-TEST");
 std::cout<<"PoliceSystemTests: all checks passed\n";return 0;
}