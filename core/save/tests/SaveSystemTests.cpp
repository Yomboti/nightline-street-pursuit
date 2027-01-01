#include <fstream>
#include "nightline/save/SaveSystem.h"
#include <filesystem>
#include <iostream>
using namespace nightline::save;
#define CHECK(x) do { if(!(x)){std::cerr<<"FAIL: "<<#x<<" line "<<__LINE__<<"\n";return 1;} } while(false)
struct Migrator final:SaveMigrator { bool migrate(std::uint32_t from,std::uint32_t to,ProgressionState& s) const override { if(from!=1||to!=2)return false;s.narrativeVariables["VAR_MIGRATED"]="1";return true; } };
struct OversizedMigrator final:SaveMigrator { bool migrate(std::uint32_t from,std::uint32_t to,ProgressionState& s) const override { if(from!=1||to!=2)return false;s.character.name.assign(16U*1024U*1024U+1U,'x');return true; } };
int main(){
 const auto root=std::filesystem::temp_directory_path()/"nightline_sys07_tests";std::error_code ec;std::filesystem::remove_all(root,ec);
 SaveSystem store(root,1);std::string slotError;
 CHECK(!store.save(static_cast<Slot>(0),ProgressionState{},&slotError));
 CHECK(!store.load(static_cast<Slot>(4),&slotError));
 CHECK(!slotError.empty());
 ProgressionState s;s.character={"Piloto","F","Voz-F","apariencia-v1"};s.completedEvents={"EV-01","EV-02"};s.narrativeVariables["VAR_REL_NATALIA"]="1";s.ownedVehicles.push_back({"CAR-01","motor=base","pintura=negra","config=1"});s.credits=1500;s.regionalReputation["LOC-MET"]=5;s.globalReputation=5;s.activeGreyCards={"TG-01"};s.collectibles={"COL-01"};s.hiddenWorkshops={"WS-01"};s.viewpoints={"VIEW-01"};s.personalRecords["EV-02"]=12345;s.currentCityId="LOC-MET";s.lastSafeGarageId="LOC-MET-02";
 CHECK(!store.save(static_cast<Slot>(0),s));
 CHECK(!store.load(static_cast<Slot>(4)));
 ProgressionState oversized=s;oversized.character.name.assign(16U*1024U*1024U+1U,'x');
 CHECK(!store.save(Slot::Slot3,oversized));
 CHECK(store.save(Slot::Slot1,s));auto loaded=store.load(Slot::Slot1);CHECK(loaded.has_value());CHECK(loaded->state.character.name=="Piloto");CHECK(loaded->state.credits==1500);CHECK(loaded->state.ownedVehicles.size()==1);CHECK(loaded->state.lastSafeGarageId=="LOC-MET-02");
 ProgressionState other=s;other.credits=900;CHECK(store.save(Slot::Slot2,other));auto l2=store.load(Slot::Slot2);CHECK(l2&&l2->state.credits==900);
 UserSettings settings{"subtitulos=grandes;daltonismo=alto"};CHECK(store.saveUserSettings(settings));auto sl=store.loadUserSettings();CHECK(sl&&sl->accessibilityPayload==settings.accessibilityPayload);
 CHECK(store.save(Slot::Slot1,s));{std::ofstream f(root/"Slot_1.sav",std::ios::binary|std::ios::trunc);f<<"corrupt";}std::filesystem::create_directory(root/"Slot_1.sav.restore.tmp",ec);CHECK(!store.load(Slot::Slot1));std::filesystem::remove_all(root/"Slot_1.sav.restore.tmp",ec);auto recovered=store.load(Slot::Slot1);CHECK(recovered&&recovered->recoveredFromBackup);CHECK(recovered->state.credits==1500);
 SaveSystem migrationBlocked(root,2);CHECK(!migrationBlocked.load(Slot::Slot1));
 auto oldSchemaStillReadable=store.load(Slot::Slot1);CHECK(oldSchemaStillReadable&&oldSchemaStillReadable->state.credits==1500);
 Migrator migrator;SaveSystem newer(root,2,&migrator);auto migrated=newer.load(Slot::Slot1);CHECK(migrated&&migrated->migrated);CHECK(migrated->state.narrativeVariables["VAR_MIGRATED"]=="1");SaveSystem migratedReader(root,2);auto persisted=migratedReader.load(Slot::Slot1);CHECK(persisted&&!persisted->migrated);CHECK(persisted->state.narrativeVariables["VAR_MIGRATED"]=="1");
 const auto crcRoot=root/"crc";SaveSystem crcStore(crcRoot,1);CHECK(crcStore.save(Slot::Slot1,s));
 ProgressionState newest=s;newest.credits=1800;CHECK(crcStore.save(Slot::Slot1,newest));
 {std::fstream f(crcRoot/"Slot_1.sav",std::ios::binary|std::ios::in|std::ios::out);CHECK(static_cast<bool>(f));f.seekp(20);char byte='X';f.write(&byte,1);CHECK(static_cast<bool>(f));}
 auto crcRecovered=crcStore.load(Slot::Slot1);CHECK(crcRecovered&&crcRecovered->recoveredFromBackup);CHECK(crcRecovered->state.credits==1500);
 const auto migrationRoot=root/"invalid_migration";SaveSystem oldSchema(migrationRoot,1);CHECK(oldSchema.save(Slot::Slot1,s));
 OversizedMigrator oversizedMigrator;SaveSystem invalidMigration(migrationRoot,2,&oversizedMigrator);
 CHECK(!invalidMigration.load(Slot::Slot1));auto originalStillReadable=oldSchema.load(Slot::Slot1);
 CHECK(originalStillReadable&&originalStillReadable->state.credits==1500);
 const auto damaged=root/"damaged";SaveSystem damagedStore(damaged,1);CHECK(damagedStore.save(Slot::Slot3,s));ProgressionState third=s;third.credits=1600;CHECK(damagedStore.save(Slot::Slot3,third));{std::ofstream f(damaged/"Slot_3.sav",std::ios::binary|std::ios::trunc);f<<"truncated";}{std::ofstream f(damaged/"Slot_3.sav.bak",std::ios::binary|std::ios::trunc);f<<"bad-bak";}{std::ofstream f(damaged/"Slot_Backup"/"Slot_3.sav",std::ios::binary|std::ios::trunc);f<<"bad-mirror";}{std::ofstream f(damaged/"Slot_Backup.sav",std::ios::binary|std::ios::trunc);f<<"bad-global";}CHECK(!damagedStore.load(Slot::Slot3));
 std::filesystem::remove_all(root,ec);std::cout<<"SaveSystemTests: all checks passed\n";return 0;
}
