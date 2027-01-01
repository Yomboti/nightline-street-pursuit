#include <algorithm>
#include <bit>
#include "nightline/save/SaveSystem.h"
#include <array>
#include <fstream>
#include <system_error>
namespace nightline::save {
namespace {
constexpr std::array<std::uint8_t,8> kMagic{'N','L','S','A','V','E','0','1'};
constexpr std::array<std::uint8_t,8> kSettingsMagic{'N','L','S','E','T','T','0','1'};
constexpr std::uint32_t kMaxString=16U*1024U*1024U,kMaxItems=100000U;
void putU32(std::vector<std::uint8_t>& o,std::uint32_t v){for(unsigned i=0;i<4;++i)o.push_back(static_cast<std::uint8_t>(v>>(i*8U)));}
void putU64(std::vector<std::uint8_t>& o,std::uint64_t v){for(unsigned i=0;i<8;++i)o.push_back(static_cast<std::uint8_t>(v>>(i*8U)));}
void putString(std::vector<std::uint8_t>& o,const std::string& s){putU32(o,static_cast<std::uint32_t>(s.size()));o.insert(o.end(),s.begin(),s.end());}
void putStrings(std::vector<std::uint8_t>& o,const std::vector<std::string>& v){putU32(o,static_cast<std::uint32_t>(v.size()));for(const auto& s:v)putString(o,s);}
void putStringMap(std::vector<std::uint8_t>& o,const std::map<std::string,std::string>& m){putU32(o,static_cast<std::uint32_t>(m.size()));for(const auto&[k,v]:m){putString(o,k);putString(o,v);}}
void putIntMap(std::vector<std::uint8_t>& o,const std::map<std::string,std::int64_t>& m){putU32(o,static_cast<std::uint32_t>(m.size()));for(const auto&[k,v]:m){putString(o,k);putU64(o,std::bit_cast<std::uint64_t>(v));}}
struct Reader{
 const std::vector<std::uint8_t>& b;std::size_t p{0};
 bool raw(std::uint8_t*d,std::size_t n){if(p>b.size()||n>b.size()-p)return false;for(std::size_t i=0;i<n;++i)d[i]=b[p++];return true;}
 bool u32(std::uint32_t&v){std::array<std::uint8_t,4>a{};if(!raw(a.data(),4))return false;v=0;for(unsigned i=0;i<4;++i)v|=std::uint32_t(a[i])<<(i*8U);return true;}
 bool u64(std::uint64_t&v){std::array<std::uint8_t,8>a{};if(!raw(a.data(),8))return false;v=0;for(unsigned i=0;i<8;++i)v|=std::uint64_t(a[i])<<(i*8U);return true;}
 bool str(std::string&s){std::uint32_t n;if(!u32(n)||n>kMaxString||n>b.size()-p)return false;s.assign(reinterpret_cast<const char*>(b.data()+p),n);p+=n;return true;}
 bool strings(std::vector<std::string>&v){std::uint32_t n;if(!u32(n)||n>kMaxItems)return false;v.clear();v.reserve(n);for(std::uint32_t i=0;i<n;++i){std::string s;if(!str(s))return false;v.push_back(std::move(s));}return true;}
 bool stringMap(std::map<std::string,std::string>&m){std::uint32_t n;if(!u32(n)||n>kMaxItems)return false;m.clear();for(std::uint32_t i=0;i<n;++i){std::string k,v;if(!str(k)||!str(v)||!m.emplace(std::move(k),std::move(v)).second)return false;}return true;}
 bool intMap(std::map<std::string,std::int64_t>&m){std::uint32_t n;if(!u32(n)||n>kMaxItems)return false;m.clear();for(std::uint32_t i=0;i<n;++i){std::string k;std::uint64_t v;if(!str(k)||!u64(v)||!m.emplace(std::move(k),std::bit_cast<std::int64_t>(v)).second)return false;}return true;}
};
std::vector<std::uint8_t> encodeState(const ProgressionState&s,std::uint32_t version,Slot slot){
 std::vector<std::uint8_t>o(kMagic.begin(),kMagic.end());putU32(o,version);o.push_back(static_cast<std::uint8_t>(slot));
 putString(o,s.character.name);putString(o,s.character.gender);putString(o,s.character.voice);putString(o,s.character.appearance);putStrings(o,s.completedEvents);o.push_back(s.postGameState?1:0);putStringMap(o,s.narrativeVariables);
 putU32(o,static_cast<std::uint32_t>(s.ownedVehicles.size()));for(const auto&v:s.ownedVehicles){putString(o,v.vehicleId);putString(o,v.mechanicalTuning);putString(o,v.visualTuning);putString(o,v.savedConfigurations);}
 putU64(o,std::bit_cast<std::uint64_t>(s.credits));putIntMap(o,s.regionalReputation);putU64(o,std::bit_cast<std::uint64_t>(s.globalReputation));putStrings(o,s.activeGreyCards);putStrings(o,s.collectibles);putStrings(o,s.hiddenWorkshops);putStrings(o,s.viewpoints);putIntMap(o,s.personalRecords);putString(o,s.currentCityId);putString(o,s.lastSafeGarageId);
 putU32(o,SaveSystem::crc32(o.data(),o.size()));return o;
}
bool decodeState(const std::vector<std::uint8_t>&b,std::uint32_t&version,Slot&slot,ProgressionState&s){
 if(b.size()<17||!std::equal(kMagic.begin(),kMagic.end(),b.begin()))return false;
 const auto end=b.size()-4;Reader tail{b};tail.p=end;std::uint32_t sum;if(!tail.u32(sum)||sum!=SaveSystem::crc32(b.data(),end))return false;
 Reader r{b};r.p=8;if(!r.u32(version)||r.p>=end)return false;slot=static_cast<Slot>(b[r.p++]);
 if(!r.str(s.character.name)||!r.str(s.character.gender)||!r.str(s.character.voice)||!r.str(s.character.appearance)||!r.strings(s.completedEvents)||r.p>=end)return false;
 s.postGameState=b[r.p++]!=0;
 if(!r.stringMap(s.narrativeVariables))return false;
 std::uint32_t count;if(!r.u32(count)||count>kMaxItems)return false;s.ownedVehicles.clear();s.ownedVehicles.reserve(count);
 for(std::uint32_t i=0;i<count;++i){VehicleState v;if(!r.str(v.vehicleId)||!r.str(v.mechanicalTuning)||!r.str(v.visualTuning)||!r.str(v.savedConfigurations))return false;s.ownedVehicles.push_back(std::move(v));}
 std::uint64_t n;if(!r.u64(n))return false;s.credits=std::bit_cast<std::int64_t>(n);if(!r.intMap(s.regionalReputation)||!r.u64(n))return false;s.globalReputation=static_cast<std::int64_t>(n);
 if(!r.strings(s.activeGreyCards)||!r.strings(s.collectibles)||!r.strings(s.hiddenWorkshops)||!r.strings(s.viewpoints)||!r.intMap(s.personalRecords)||!r.str(s.currentCityId)||!r.str(s.lastSafeGarageId))return false;
 return r.p==end;
}
std::vector<std::uint8_t> readFile(const std::filesystem::path&p){std::ifstream f(p,std::ios::binary);if(!f)return{};f.seekg(0,std::ios::end);const auto n=f.tellg();if(n<0||n>static_cast<std::streamoff>(128U*1024U*1024U))return{};f.seekg(0);std::vector<std::uint8_t>b(static_cast<std::size_t>(n));if(!b.empty()&&!f.read(reinterpret_cast<char*>(b.data()),static_cast<std::streamsize>(b.size())))return{};return b;}
bool writeFile(const std::filesystem::path&p,const std::vector<std::uint8_t>&b,std::string*e){std::ofstream f(p,std::ios::binary|std::ios::trunc);if(!f){if(e)*e="No se pudo abrir el temporal";return false;}f.write(reinterpret_cast<const char*>(b.data()),static_cast<std::streamsize>(b.size()));f.flush();if(!f){if(e)*e="Escritura temporal incompleta";return false;}f.close();return true;}
bool atomicReplace(const std::filesystem::path&a,const std::vector<std::uint8_t>&b,std::string*e){
 const auto tmp=a.string()+".tmp",bak=a.string()+".bak";std::error_code ec;std::filesystem::create_directories(a.parent_path(),ec);if(ec){if(e)*e="No se pudo crear directorio de respaldo";return false;}
 if(!writeFile(tmp,b,e)||readFile(tmp)!=b){if(e&&e->empty())*e="Verificación del temporal fallida";return false;}
 const bool had=std::filesystem::exists(a,ec)&&!ec;if(had){std::filesystem::remove(bak,ec);ec.clear();std::filesystem::rename(a,bak,ec);if(ec){if(e)*e="No se pudo rotar actual a .bak";return false;}}
 std::filesystem::rename(tmp,a,ec);if(ec){if(had){std::error_code restore;std::filesystem::rename(bak,a,restore);}if(e)*e="No se pudo promover .tmp";return false;}return true;
}
bool restore(const std::filesystem::path&a,const std::vector<std::uint8_t>&b){const auto t=a.string()+".restore.tmp";if(!writeFile(t,b,nullptr)||readFile(t)!=b)return false;std::error_code ec;std::filesystem::remove(a,ec);ec.clear();std::filesystem::rename(t,a,ec);if(ec){std::filesystem::remove(t,ec);return false;}return true;}
bool validSlot(Slot s) noexcept {
 return s==Slot::Slot1||s==Slot::Slot2||s==Slot::Slot3;
}
bool validString(const std::string& value) noexcept {
 return value.size()<=kMaxString;
}
bool validStrings(const std::vector<std::string>& values) noexcept {
 if(values.size()>kMaxItems)return false;
 for(const auto& value:values)if(!validString(value))return false;
 return true;
}
bool validStringMap(const std::map<std::string,std::string>& values) noexcept {
 if(values.size()>kMaxItems)return false;
 for(const auto& [key,value]:values)if(!validString(key)||!validString(value))return false;
 return true;
}
bool validIntMap(const std::map<std::string,std::int64_t>& values) noexcept {
 if(values.size()>kMaxItems)return false;
 for(const auto& [key,value]:values){(void)value;if(!validString(key))return false;}
 return true;
}
bool validState(const ProgressionState& state) noexcept {
 if(!validString(state.character.name)||!validString(state.character.gender)||
    !validString(state.character.voice)||!validString(state.character.appearance)||
    !validStrings(state.completedEvents)||!validStringMap(state.narrativeVariables)||
    state.ownedVehicles.size()>kMaxItems||!validIntMap(state.regionalReputation)||
    !validStrings(state.activeGreyCards)||!validStrings(state.collectibles)||
    !validStrings(state.hiddenWorkshops)||!validStrings(state.viewpoints)||
    !validIntMap(state.personalRecords)||!validString(state.currentCityId)||
    !validString(state.lastSafeGarageId))return false;
 for(const auto& vehicle:state.ownedVehicles)
  if(!validString(vehicle.vehicleId)||!validString(vehicle.mechanicalTuning)||
     !validString(vehicle.visualTuning)||!validString(vehicle.savedConfigurations))return false;
 return true;
}
std::vector<std::uint8_t> encodeSettings(const UserSettings&s){std::vector<std::uint8_t>o(kSettingsMagic.begin(),kSettingsMagic.end());putString(o,s.accessibilityPayload);putU32(o,SaveSystem::crc32(o.data(),o.size()));return o;}
bool decodeSettings(const std::vector<std::uint8_t>&b,UserSettings&s){if(b.size()<16||!std::equal(kSettingsMagic.begin(),kSettingsMagic.end(),b.begin()))return false;Reader t{b};t.p=b.size()-4;std::uint32_t sum;if(!t.u32(sum)||sum!=SaveSystem::crc32(b.data(),b.size()-4))return false;Reader r{b};r.p=8;return r.str(s.accessibilityPayload)&&r.p==b.size()-4;}
}
SaveSystem::SaveSystem(std::filesystem::path root,std::uint32_t version,const SaveMigrator*m):root_(std::move(root)),schemaVersion_(version),migrator_(m){}
std::filesystem::path SaveSystem::slotPath(Slot s)const{return root_/("Slot_"+std::to_string(static_cast<unsigned>(s))+".sav");}
std::uint32_t SaveSystem::crc32(const std::uint8_t*d,std::size_t n)noexcept{std::uint32_t c=0xffffffffU;for(std::size_t i=0;i<n;++i){c^=d[i];for(unsigned k=0;k<8;++k)c=(c>>1U)^(0xedb88320U&static_cast<std::uint32_t>(-static_cast<std::int32_t>(c&1U)));}return~c;}
bool SaveSystem::save(Slot s,const ProgressionState&state,std::string*e)const{
 if(!validSlot(s)){if(e)*e="Ranura de guardado no válida";return false;}
 if(!validState(state)){if(e)*e="El estado supera los límites del formato de guardado";return false;}
 std::error_code ec;std::filesystem::create_directories(root_,ec);if(ec){if(e)*e="No se pudo crear directorio de guardado";return false;}const auto b=encodeState(state,schemaVersion_,s);if(!atomicReplace(slotPath(s),b,e))return false;
 const auto mirror=root_/"Slot_Backup"/("Slot_"+std::to_string(static_cast<unsigned>(s))+".sav");if(!atomicReplace(mirror,b,e))return false;if(!atomicReplace(root_/"Slot_Backup.sav",b,e))return false;return true;
}
std::optional<LoadResult> SaveSystem::load(Slot s,std::string*e)const{
 if(!validSlot(s)){if(e)*e="Ranura de guardado no válida";return std::nullopt;}
 const auto actual=slotPath(s),bak=std::filesystem::path(actual.string()+".bak"),mirror=root_/"Slot_Backup"/("Slot_"+std::to_string(static_cast<unsigned>(s))+".sav");
 for(const auto&p:{actual,bak,mirror,root_/"Slot_Backup.sav"}){auto b=readFile(p);if(b.empty())continue;std::uint32_t v=0;Slot stored=Slot::Slot1;ProgressionState state;if(!decodeState(b,v,stored,state)||stored!=s)continue;
  bool migrated=false;if(v!=schemaVersion_){if(!migrator_||!migrator_->migrate(v,schemaVersion_,state)){if(e)*e="Migración de guardado no disponible";return std::nullopt;}migrated=true;}
  if(p!=actual&&!restore(actual,b)){if(e)*e="Se encontró un respaldo válido, pero no se pudo restaurar en la ranura";return std::nullopt;}
  if(migrated){if(!validState(state)){if(e)*e="La migración produjo un estado fuera de los límites del formato";return std::nullopt;}const auto upgraded=encodeState(state,schemaVersion_,s);if(!atomicReplace(actual,upgraded,e))return std::nullopt;atomicReplace(mirror,upgraded,nullptr);atomicReplace(root_/"Slot_Backup.sav",upgraded,nullptr);}return LoadResult{std::move(state),p!=actual,migrated};
 }
 if(e)*e="No existe guardado válido en la ranura ni en respaldos";
 return std::nullopt;
}
bool SaveSystem::saveUserSettings(const UserSettings&s,std::string*e)const{if(!validString(s.accessibilityPayload)){if(e)*e="Los ajustes superan el límite del formato";return false;}std::error_code ec;std::filesystem::create_directories(root_,ec);if(ec){if(e)*e="No se pudo crear directorio de ajustes";return false;}return atomicReplace(root_/"UserSettings.sav",encodeSettings(s),e);}
std::optional<UserSettings> SaveSystem::loadUserSettings(std::string*e)const{UserSettings s;auto b=readFile(root_/"UserSettings.sav");if(b.empty()||!decodeSettings(b,s)){if(e)*e="Ajustes ausentes o dañados";return std::nullopt;}return s;}
}
