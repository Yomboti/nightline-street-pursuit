#pragma once
#include <cstdint>
#include <filesystem>
#include <map>
#include <optional>
#include <string>
#include <vector>
namespace nightline::save {
enum class Slot : std::uint8_t { Slot1=1, Slot2=2, Slot3=3 };
struct CharacterState { std::string name, gender, voice, appearance; };
struct VehicleState { std::string vehicleId, mechanicalTuning, visualTuning, savedConfigurations; };
struct ProgressionState {
 CharacterState character;
 std::vector<std::string> completedEvents;
 bool postGameState{false};
 std::map<std::string,std::string> narrativeVariables;
 std::vector<VehicleState> ownedVehicles;
 std::int64_t credits{0};
 std::map<std::string,std::int64_t> regionalReputation;
 std::int64_t globalReputation{0};
 std::vector<std::string> activeGreyCards, collectibles, hiddenWorkshops, viewpoints;
 std::map<std::string,std::int64_t> personalRecords;
 std::string currentCityId, lastSafeGarageId;
};
struct UserSettings { std::string accessibilityPayload; };
struct LoadResult { ProgressionState state; bool recoveredFromBackup{false}; bool migrated{false}; };
class SaveMigrator {
public:
 virtual ~SaveMigrator()=default;
 virtual bool migrate(std::uint32_t fromVersion,std::uint32_t toVersion,ProgressionState& state) const=0;
};
class SaveSystem {
public:
 SaveSystem(std::filesystem::path root,std::uint32_t schemaVersion,const SaveMigrator* migrator=nullptr);
 bool save(Slot slot,const ProgressionState& state,std::string* error=nullptr) const;
 std::optional<LoadResult> load(Slot slot,std::string* error=nullptr) const;
 bool saveUserSettings(const UserSettings& settings,std::string* error=nullptr) const;
 std::optional<UserSettings> loadUserSettings(std::string* error=nullptr) const;
 static std::uint32_t crc32(const std::uint8_t* data,std::size_t size) noexcept;
private:
 std::filesystem::path slotPath(Slot slot) const;
 std::filesystem::path root_;
 std::uint32_t schemaVersion_;
 const SaveMigrator* migrator_;
};
}
