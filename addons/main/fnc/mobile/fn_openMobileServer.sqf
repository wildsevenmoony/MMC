#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Creates or refreshes a server-owned personal MMC mobile computer for a player.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Selected mobile device record <HASHMAP>
 *
 * Return Value:
 * Mobile computer <OBJECT>
 */

params [
	["_player", objNull, [objNull]],
	["_deviceInfo", createHashMap, [createHashMap]],
	["_openDisplay", true, [true]]
];

if (!isServer || {isNull _player}) exitWith {objNull};

["Mobile", "Open mobile request on server", createHashMapFromArray [
	["player", format ["%1:%2:%3", name _player, getPlayerUID _player, typeOf _player]],
	["itemClass", _deviceInfo getOrDefault ["itemClass", ""]],
	["key", _deviceInfo getOrDefault ["key", ""]],
	["source", _deviceInfo getOrDefault ["source", "personal"]],
	["hasClientLockCode", (_deviceInfo getOrDefault ["clientLockCode", ""]) isNotEqualTo ""],
	["openDisplay", _openDisplay]
]] call FUNC(debugLog);

private _uid = getPlayerUID _player;
if (_uid isEqualTo "") exitWith {objNull};

private _itemClass = _deviceInfo getOrDefault ["itemClass", ""];
private _type = [_itemClass] call FUNC(getMobileDeviceType);
if (count _type == 0) exitWith {objNull};
private _source = _deviceInfo getOrDefault ["source", "personal"];
private _isUniqueInventoryDevice = _type getOrDefault ["unique", false];
private _usesPersistentItemStore = _isUniqueInventoryDevice && {_source in ["personal", "picked"]};

private _inventory = (items _player) + (assignedItems _player);
if !(_itemClass in _inventory) exitWith {objNull};

["Mobile", "Validated mobile item", createHashMapFromArray [
	["itemClass", _itemClass],
	["type", _type],
	["source", _source],
	["usesPersistentStore", _usesPersistentItemStore],
	["inventoryCount", count _inventory]
]] call FUNC(debugLog);

if !(GVAR(mobileDevices) isEqualType createHashMap) then {
	GVAR(mobileDevices) = createHashMap;
};

private _deviceKey = _deviceInfo getOrDefault ["key", ""];
if (_deviceKey isEqualTo "") then {
	_deviceKey = if (_usesPersistentItemStore) then {
		_itemClass
	} else {
		if (_source isEqualTo "picked") then {
			_deviceInfo getOrDefault ["id", format ["picked_%1", _itemClass]]
		} else {
			"personal"
		}
	};
};
private _storeKey = if (_usesPersistentItemStore) then {_deviceKey} else {format ["%1:%2", _uid, _deviceKey]};
private _requestedOrientation = _deviceInfo getOrDefault ["orientation", _type getOrDefault ["orientation", "horizontal"]];
if !(_requestedOrientation in ["horizontal", "vertical"]) then {
	_requestedOrientation = _type getOrDefault ["orientation", "horizontal"];
};
private _label = _deviceInfo getOrDefault ["label", _type getOrDefault ["label", "Mobile Device"]];

private _device = GVAR(mobileDevices) getOrDefault [_storeKey, objNull];
private _createdDevice = isNull _device;
if (isNull _device) then {
	private _logicGroup = createGroup sideLogic;
	_device = _logicGroup createUnit ["Logic", [0, 0, 0], [], 0, "NONE"];
	_device setVariable [QGVAR(isComputer), true, true];
	_device setVariable [QGVAR(isMobileComputer), true, true];
	_device setVariable [QGVAR(mobileOwnerUid), _uid, true];
	_device setVariable [QGVAR(mobileDeviceKey), _deviceKey, true];
	_device setVariable [QGVAR(destroyed), false, true];
	_device setVariable [QGVAR(poweredOn), true, true];
	_device setVariable [QGVAR(booting), false, true];
	_device setVariable [QGVAR(activeUser), createHashMap, true];
};
private _sourceOwnerUid = [_deviceInfo getOrDefault ["ownerUid", ""]] call CBA_fnc_trim;
if (_source isEqualTo "picked" && {_sourceOwnerUid isNotEqualTo ""}) then {
	_device setVariable [QGVAR(mobileOwnerUid), _sourceOwnerUid, true];
};
if (_source isEqualTo "personal" && {_createdDevice || {!_usesPersistentItemStore}}) then {
	_device setVariable [QGVAR(mobileOwnerName), name _player, true];
	_device setVariable [QGVAR(mobileOwnerIsPlayer), true, true];
};
["Mobile", "Resolved mobile logic object", createHashMapFromArray [
	["storeKey", _storeKey],
	["deviceKey", _deviceKey],
	["device", _device],
	["existingDataKeys", keys (_device getVariable [QGVAR(data), createHashMap])]
]] call FUNC(debugLog);
GVAR(mobileDevices) set [_storeKey, _device];
private _orientation = _device getVariable [QGVAR(mobileDefaultOrientation), _requestedOrientation];
if !(_orientation in ["horizontal", "vertical"]) then {
	_orientation = _requestedOrientation;
};
private _publicMobileDevices = missionNamespace getVariable [QGVAR(mobileDeviceObjects), []];
_publicMobileDevices pushBackUnique _device;
missionNamespace setVariable [QGVAR(mobileDeviceObjects), _publicMobileDevices, true];

private _publicComputers = missionNamespace getVariable [QGVAR(registeredComputerObjects), []];
_publicComputers pushBackUnique _device;
missionNamespace setVariable [QGVAR(registeredComputerObjects), _publicComputers, true];
_player setVariable [QGVAR(mobileComputer), _device, true];
_device setVariable [QGVAR(destroyed), false, true];
_device setVariable [QGVAR(poweredOn), true, true];
_device setVariable [QGVAR(booting), false, true];
_device setVariable [QGVAR(mobileDefaultOrientation), _orientation, true];
_device setVariable [QGVAR(mobileDeviceLabel), _label, true];
_device setVariable [QGVAR(mobileItemClass), _itemClass, true];
_device setVariable [QGVAR(mobileSource), _source, true];

private _rawName = name _player;
private _localPart = toLowerANSI _rawName;
private _allowed = toArray "abcdefghijklmnopqrstuvwxyz0123456789._-";
private _chars = [];
{
	private _char = toLowerANSI toString [_x];
	if ((toArray _char) param [0, -1] in _allowed) then {
		_chars pushBack _char;
	} else {
		if (_chars isEqualTo [] || {_chars select -1 isNotEqualTo "."}) then {
			_chars pushBack ".";
		};
	};
} forEach toArray _localPart;
_localPart = _chars joinString "";
while {_localPart isNotEqualTo "" && {(_localPart select [0, 1]) isEqualTo "."}} do {
	_localPart = _localPart select [1];
};
while {_localPart isNotEqualTo "" && {(_localPart select [((count _localPart) - 1), 1]) isEqualTo "."}} do {
	_localPart = _localPart select [0, (count _localPart) - 1];
};
if (_localPart isEqualTo "") then {
	_localPart = format ["user%1", _uid select [((count _uid) - 4) max 0]];
};

private _username = _rawName;
private _email = format ["%1@mmcsystems.com", _localPart];
private _playerSideText = str (side group _player);
private _sourceData = _deviceInfo getOrDefault ["data", createHashMap];
private _data = createHashMap;
private _dataWasEmpty = false;
private _existingData = _device getVariable [QGVAR(data), createHashMap];

if (_sourceData isEqualType createHashMap && {count _sourceData > 0} && {!_usesPersistentItemStore || {count _existingData == 0}}) then {
	_data = _sourceData;
	_device setVariable [QGVAR(data), _data, true];
	_device setVariable [QGVAR(activeUser), createHashMap, true];
} else {
	_data = _existingData;
	_dataWasEmpty = count _data == 0;
	if (count _data == 0) then {
		_data = [createHashMapFromArray [
			["systemName", format ["%1 Mobile", _rawName]],
			["closedSystem", true],
			["loginRequired", false],
			["autoLoginUsername", _username],
			["desktopTitle", "Mobile Device"],
			["desktopContent", "Personal mobile MMC session.<br/><br/>Files and mail linked to this player are available here."],
			["disabledApps", []]
		]] call FUNC(createDefaultData);
		_device setVariable [QGVAR(data), _data, true];
		[_device, _username, "", _email, "default", createHashMap, "direct", []] call FUNC(addUser);
	} else {
		if (!_usesPersistentItemStore) then {
			_data set ["systemName", format ["%1 Mobile", _rawName]];
			_data set ["loginRequired", false];
			_data set ["closedSystem", true];
			_data set ["autoLoginUsername", _username];
			_device setVariable [QGVAR(data), _data, true];
		};
	};
};

_data = _device getVariable [QGVAR(data), createHashMap];
if (_source isEqualTo "personal" && {_createdDevice || {!_usesPersistentItemStore}}) then {
	_data set ["mobileOwnerName", name _player];
	_data set ["mobileOwnerIsPlayer", true];
	_device setVariable [QGVAR(data), _data, true];
} else {
	if (_source isEqualTo "picked" && {_sourceOwnerUid isNotEqualTo ""}) then {
		_data set ["mobileOwnerUid", _sourceOwnerUid];
		_device setVariable [QGVAR(data), _data, true];
	};
};
private _mobileUsers = _data getOrDefault ["users", []];
private _mobileUserIndex = _mobileUsers findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
private _preserveStoredIdentity = _source isEqualTo "picked" || {_usesPersistentItemStore && {!_dataWasEmpty}};
if (!_preserveStoredIdentity) then {
	_device setVariable [QGVAR(messengerSide), _playerSideText, true];
	_device setVariable [QGVAR(messengerName), name _player, true];
};
if (_mobileUserIndex >= 0 && {!_preserveStoredIdentity}) then {
	private _mobileUser = _mobileUsers select _mobileUserIndex;
	_mobileUser set ["side", _playerSideText];
	_mobileUser set ["messengerSide", _playerSideText];
	_mobileUser set ["displayName", name _player];
	_mobileUser set ["messengerName", name _player];
	_mobileUsers set [_mobileUserIndex, _mobileUser];
	_data set ["users", _mobileUsers];
	_device setVariable [QGVAR(data), _data, true];
};

if (_source isNotEqualTo "picked" && {!_usesPersistentItemStore}) then {
	_data = _device getVariable [QGVAR(data), createHashMap];
	_data set ["systemName", format ["%1 Mobile", _rawName]];
	_data set ["loginRequired", false];
	_data set ["closedSystem", true];
	_data set ["autoLoginUsername", _username];
	_data set ["disabledApps", []];
	_device setVariable [QGVAR(data), _data, true];
};

private _profileUsername = _username;
_data = _device getVariable [QGVAR(data), createHashMap];
if (_source isEqualTo "picked" || {_usesPersistentItemStore && {!_dataWasEmpty}}) then {
	_profileUsername = _data getOrDefault ["autoLoginUsername", ""];
	if (_profileUsername isEqualTo "") then {
		private _users = _data getOrDefault ["users", []];
		if (_users isNotEqualTo []) then {
			_profileUsername = (_users select 0) getOrDefault ["username", _username];
		};
	};
};
if (_profileUsername isEqualTo "") then {
	_profileUsername = _username;
};

[] call FUNC(refreshMobileProfilesFromModules);

private _storedProfileIds = _device getVariable [QGVAR(mobileAppliedProfiles), []];
if !(_storedProfileIds isEqualType []) then {
	_storedProfileIds = [];
};
private _ownerUid = _device getVariable [QGVAR(mobileOwnerUid), ""];
private _canRefreshProfiles = !_usesPersistentItemStore || {_source isNotEqualTo "picked" && {_dataWasEmpty || {_ownerUid isEqualTo "" || {_ownerUid isEqualTo _uid}}}};
private _profilesFromIds = {
	params [["_ids", [], [[]]]];

	private _profilesById = [];
	if (GVAR(mobileProfiles) isEqualType []) then {
		{
			private _lookup = toLowerANSI ([_x] call CBA_fnc_trim);
			private _index = GVAR(mobileProfiles) findIf {toLowerANSI (_x getOrDefault ["id", ""]) isEqualTo _lookup};
			if (_index >= 0) then {
				_profilesById pushBack (GVAR(mobileProfiles) select _index);
			};
		} forEach _ids;
	};
	_profilesById
};

private _profileMode = "selected";
private _profiles = [];
private _profileIds = [];
if (_canRefreshProfiles) then {
	_profiles = [_player, _deviceInfo] call FUNC(selectMobileProfiles);
	_profileIds = _profiles apply {_x getOrDefault ["id", ""]} select {_x isNotEqualTo ""};
} else {
	_profileMode = "stored";
	_profileIds = +_storedProfileIds;
	_profiles = [_profileIds] call _profilesFromIds;
};
private _lockCodeSet = false;
private _lockCode = "";
private _lockCodeSource = "none";
{
	if ("lockCode" in keys _x) then {
		private _profileLockCode = [_x getOrDefault ["lockCode", ""]] call CBA_fnc_trim;
		if (_profileLockCode isNotEqualTo "") then {
			_lockCodeSet = true;
			_lockCode = _profileLockCode;
			_lockCodeSource = "profile";
		};
	};
} forEach _profiles;

_data = _device getVariable [QGVAR(data), createHashMap];
if (!_lockCodeSet && {"mobileLockCode" in keys _data}) then {
	private _dataLockCode = [_data getOrDefault ["mobileLockCode", ""]] call CBA_fnc_trim;
	if (_dataLockCode isNotEqualTo "") then {
		_lockCodeSet = true;
		_lockCode = _dataLockCode;
		_lockCodeSource = "deviceData";
	};
};
if (!_lockCodeSet && {_canRefreshProfiles && {"clientLockCode" in keys _deviceInfo}}) then {
	_lockCodeSet = true;
	_lockCode = [_deviceInfo getOrDefault ["clientLockCode", ""]] call CBA_fnc_trim;
	_lockCodeSource = "clientSetting";
};
if (_lockCodeSet) then {
	_data set ["mobileLockCode", _lockCode];
	_device setVariable [QGVAR(data), _data, true];
	_device setVariable [QGVAR(mobileLockCode), _lockCode, true];
	_device setVariable [QGVAR(mobileLockCodeSet), true, true];
	_device setVariable [QGVAR(mobileLockCodeSource), _lockCodeSource, true];
} else {
	_device setVariable [QGVAR(mobileLockCode), "", true];
	_device setVariable [QGVAR(mobileLockCodeSet), false, true];
	_device setVariable [QGVAR(mobileLockCodeSource), "none", true];
};

["Mobile", "Profiles selected for mobile open", createHashMapFromArray [
	["profileUsername", _profileUsername],
	["profileIds", _profileIds],
	["profileMode", _profileMode],
	["canRefreshProfiles", _canRefreshProfiles],
	["ownerUid", _ownerUid],
	["requestUid", _uid],
	["lockCodeSource", _lockCodeSource],
	["hasLockCode", _lockCodeSet && {_lockCode isNotEqualTo ""}],
	["profiles", _profiles apply {
		createHashMapFromArray [
			["id", _x getOrDefault ["id", ""]],
			["theme", _x getOrDefault ["theme", ""]],
			["hasLockCode", ("lockCode" in keys _x) && {(_x getOrDefault ["lockCode", ""]) isNotEqualTo ""}],
			["files", count (_x getOrDefault ["files", []])],
			["mails", count (_x getOrDefault ["mails", []])],
			["notes", count (_x getOrDefault ["notes", []])],
			["messages", count (_x getOrDefault ["messages", []])],
			["appScripts", _x getOrDefault ["appScripts", []]],
			["hasLayout", count (_x getOrDefault ["layout", createHashMap]) > 0]
		]
	}]
]] call FUNC(debugLog);
private _appliedContentProfiles = _device getVariable [QGVAR(mobileAppliedContentProfiles), []];
if !(_appliedContentProfiles isEqualType []) then {
	_appliedContentProfiles = [];
};

if (_canRefreshProfiles) then {
	["Mobile", "Applying selected profiles", createHashMapFromArray [
		["canRefreshProfiles", _canRefreshProfiles],
		["appliedContentProfilesBefore", _appliedContentProfiles]
	]] call FUNC(debugLog);
	{
		private _profileId = _x getOrDefault ["id", ""];
		private _hasSeedContent = (_x getOrDefault ["files", []]) isNotEqualTo []
			|| {(_x getOrDefault ["mails", _x getOrDefault ["mail", []]]) isNotEqualTo []
			|| {(_x getOrDefault ["notes", []]) isNotEqualTo []
			|| {(_x getOrDefault ["messages", _x getOrDefault ["messengerMessages", []]]) isNotEqualTo []}}};
		private _shouldApplySeedContent = !(_profileId in _appliedContentProfiles) || {_x getOrDefault ["reapplyContent", false]};
		[_device, _player, _x, _profileUsername, _shouldApplySeedContent] call FUNC(applyMobileProfile);
		private _hasProfileId = _profileId isNotEqualTo "";
		if (_shouldApplySeedContent && _hasProfileId && _hasSeedContent) then {
			_appliedContentProfiles pushBackUnique _profileId;
		};
	} forEach _profiles;
	_device setVariable [QGVAR(mobileAppliedProfiles), _profileIds, true];
} else {
	_profileIds = _device getVariable [QGVAR(mobileAppliedProfiles), []];
	["Mobile", "Skipped profile refresh for persistent device", createHashMapFromArray [
		["ownerUid", _ownerUid],
		["requestUid", _uid],
		["profileIds", _profileIds]
	]] call FUNC(debugLog);
};
_device setVariable [QGVAR(mobileAppliedContentProfiles), _appliedContentProfiles, true];

[_device] call FUNC(ensureAutoLoginUser);

if !(GVAR(registeredComputers) isEqualType []) then {
	GVAR(registeredComputers) = [];
};
GVAR(registeredComputers) pushBackUnique _device;

private _aliases = [];
{
	_aliases pushBackUnique _x;
} forEach (_player getVariable [QGVAR(mobilePendingAliases), []]);

private _shouldApplyPendingAliases = _source isNotEqualTo "picked" && (!_usesPersistentItemStore || _dataWasEmpty) && {_aliases isNotEqualTo []};
if (_shouldApplyPendingAliases) then {
	[_device, _username, _aliases, false] call FUNC(setUserEmailAliases);
};

if (_openDisplay) then {
	private _deviceData = _device getVariable [QGVAR(data), createHashMap];
	private _localProfiles = _profiles apply {
		createHashMapFromArray [
			["id", _x getOrDefault ["id", ""]],
			["apps", _x getOrDefault ["apps", []]],
			["appScripts", _x getOrDefault ["appScripts", []]]
		]
	};
	["Mobile", "Sending mobile data to client", createHashMapFromArray [
		["device", _device],
		["lockCodeSource", _device getVariable [QGVAR(mobileLockCodeSource), "clientSetting"]],
		["hasLockCode", (_device getVariable [QGVAR(mobileLockCodeSet), false]) && {(_device getVariable [QGVAR(mobileLockCode), ""]) isNotEqualTo ""}],
		["users", (_deviceData getOrDefault ["users", []]) apply {
			createHashMapFromArray [
				["username", _x getOrDefault ["username", ""]],
				["email", _x getOrDefault ["email", ""]],
				["theme", _x getOrDefault ["theme", ""]],
				["files", count (_x getOrDefault ["files", []])],
				["mail", count (_x getOrDefault ["mail", []])],
				["outbox", count (_x getOrDefault ["outbox", []])],
				["notes", count (_x getOrDefault ["notes", []])],
				["aliases", _x getOrDefault ["emailAliases", []]]
			]
		}],
		["localProfiles", _localProfiles]
	]] call FUNC(debugLog);
	// An unowned, picked-up device can have the holder's UID without being a personal device.
	private _isDeviceOwner = _ownerUid isEqualTo _uid && {_device getVariable [QGVAR(mobileOwnerIsPlayer), false]};
	[_device, _deviceData, _orientation, _label, _localProfiles, _itemClass, _isDeviceOwner] remoteExecCall [QFUNC(openMobileLocal), _player];
};

_device
