#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Creates and initializes a persistent inventory mobile device for a unit-bound profile.
 *
 * Arguments:
 * 0: Unit that owns or carries the device <OBJECT>
 * 1: Base or unique mobile device item class <STRING>
 * 2: Mobile profile data <HASHMAP>
 * 3: Create a new unique device if none can be claimed <BOOL, default: true>
 *
 * Return Value:
 * Prepared unique device item class, or empty string on failure <STRING>
 */

params [
	["_unit", objNull, [objNull]],
	["_itemClass", "", [""]],
	["_profile", createHashMap, [createHashMap]],
	["_createIfMissing", true, [true]]
];

if (!isServer) exitWith {
	_this remoteExecCall [QFUNC(assignProfileDeviceServer), 2];
	""
};
if (isNull _unit || {_itemClass isEqualTo "" || {count _profile == 0}}) exitWith {""};

private _type = [_itemClass] call FUNC(getMobileDeviceType);
if (count _type == 0) exitWith {""};

private _baseClass = _type getOrDefault ["baseItemClass", _type getOrDefault ["itemClass", _itemClass]];
if (_baseClass isEqualTo "") exitWith {""};

private _profileId = _profile getOrDefault ["id", ""];
private _ownerUid = if (isPlayer _unit) then {
	getPlayerUID _unit
} else {
	format ["AI:%1", netId _unit]
};
if (_ownerUid isEqualTo "AI:") then {
	_ownerUid = format ["AI:%1:%2", typeOf _unit, round random 1000000];
};
private _ownerName = name _unit;
if (_ownerName isEqualTo "") then {
	_ownerName = typeOf _unit;
};

if !(GVAR(mobileUniqueCounters) isEqualType createHashMap) then {
	GVAR(mobileUniqueCounters) = createHashMap;
};
if !(GVAR(mobileDevices) isEqualType createHashMap) then {
	GVAR(mobileDevices) = createHashMap;
};

private _inventory = (items _unit) + (assignedItems _unit);
private _uniqueClass = "";
private _requestedIsUnique = _type getOrDefault ["unique", false];
private _hasBasePrototype = _baseClass in _inventory;
private _canCreateFromBasePrototype = !_requestedIsUnique && _hasBasePrototype;
private _givenDeviceProfiles = _unit getVariable [QGVAR(mobileProfileGivenDeviceIds), []];
if !(_givenDeviceProfiles isEqualType []) then {
	_givenDeviceProfiles = [];
};
private _alreadyGaveProfileDevice = _profileId isNotEqualTo "" && {_profileId in _givenDeviceProfiles};
private _canCreateExplicitDevice = _createIfMissing && {!_alreadyGaveProfileDevice};
private _canClaimUnique = {
	params [
		["_candidate", "", [""]],
		["_expectedOwnerUid", "", [""]],
		["_expectedProfileId", "", [""]]
	];

	private _existingDevice = GVAR(mobileDevices) getOrDefault [_candidate, objNull];
	if (isNull _existingDevice) exitWith {true};

	private _existingOwnerUid = _existingDevice getVariable [QGVAR(mobileOwnerUid), ""];
	private _existingProfiles = _existingDevice getVariable [QGVAR(mobileAppliedProfiles), []];
	if !(_existingProfiles isEqualType []) then {
		_existingProfiles = [];
	};

	_existingOwnerUid isEqualTo ""
	|| {_existingOwnerUid isEqualTo _expectedOwnerUid}
	|| {_expectedProfileId isNotEqualTo "" && {_expectedProfileId in _existingProfiles}}
};

if (_requestedIsUnique && {_itemClass in _inventory && {[_itemClass, _ownerUid, _profileId] call _canClaimUnique}}) then {
	_uniqueClass = _itemClass;
};

{
	private _candidateType = [_x] call FUNC(getMobileDeviceType);
	if (
		_uniqueClass isEqualTo ""
		&& {
		count _candidateType > 0
		&& {_candidateType getOrDefault ["unique", false]}
		&& {toLowerANSI (_candidateType getOrDefault ["baseItemClass", _candidateType getOrDefault ["itemClass", ""]]) isEqualTo toLowerANSI _baseClass}
		&& {[_x, _ownerUid, _profileId] call _canClaimUnique}
		}
	) exitWith {
		_uniqueClass = _x;
	};
} forEach _inventory;

if (_uniqueClass isEqualTo "" && {_canCreateExplicitDevice || _canCreateFromBasePrototype}) then {
	private _counter = GVAR(mobileUniqueCounters) getOrDefault [_baseClass, 0];
	while {_counter < 200 && {_uniqueClass isEqualTo ""}} do {
		_counter = _counter + 1;
		private _candidate = format ["%1_%2", _baseClass, _counter];
		if (isClass (configFile >> "CfgWeapons" >> _candidate)) then {
			_uniqueClass = _candidate;
		};
	};
	GVAR(mobileUniqueCounters) set [_baseClass, _counter];
};

if (_uniqueClass isEqualTo "") exitWith {
	["MobileProfile", "Skipped profile mobile device because no claimable device was available", createHashMapFromArray [
		["unit", format ["%1:%2", name _unit, typeOf _unit]],
		["baseClass", _baseClass],
		["itemClass", _itemClass],
		["profileId", _profileId],
		["ownerUid", _ownerUid],
		["createIfMissing", _createIfMissing],
		["hasBasePrototype", _hasBasePrototype],
		["requestedIsUnique", _requestedIsUnique],
		["alreadyGaveProfileDevice", _alreadyGaveProfileDevice]
	]] call FUNC(debugLog);
	""
};

[_unit, _baseClass, _uniqueClass] call FUNC(replaceMobileDeviceItemLocal);

private _storeKey = _uniqueClass;
private _deviceKey = _uniqueClass;
private _device = GVAR(mobileDevices) getOrDefault [_storeKey, objNull];
if (isNull _device) then {
	private _logicGroup = createGroup sideLogic;
	_device = _logicGroup createUnit ["Logic", [0, 0, 0], [], 0, "NONE"];
};

private _existingOwnerUid = _device getVariable [QGVAR(mobileOwnerUid), ""];
private _existingProfiles = _device getVariable [QGVAR(mobileAppliedProfiles), []];
if !(_existingProfiles isEqualType []) then {
	_existingProfiles = [];
};
if (
	_existingOwnerUid isNotEqualTo ""
	&& {_existingOwnerUid isNotEqualTo _ownerUid}
	&& {_profileId isEqualTo "" || {!(_profileId in _existingProfiles)}}
) exitWith {
	["MobileProfile", "Refused to overwrite a mobile device owned by another profile", createHashMapFromArray [
		["unit", format ["%1:%2", name _unit, typeOf _unit]],
		["profileId", _profileId],
		["uniqueClass", _uniqueClass],
		["ownerUid", _ownerUid],
		["existingOwnerUid", _existingOwnerUid],
		["existingProfiles", _existingProfiles]
	]] call FUNC(debugLog);
	""
};

private _label = getText (configFile >> "CfgWeapons" >> _uniqueClass >> "displayName");
if (_label isEqualTo "") then {
	_label = _type getOrDefault ["label", "Mobile Device"];
};
private _orientation = _type getOrDefault ["orientation", "horizontal"];
if !(_orientation in ["horizontal", "vertical"]) then {
	_orientation = "horizontal";
};

private _username = [_profile getOrDefault ["username", ""]] call CBA_fnc_trim;
if (_username isEqualTo "") then {
	_username = [_profile getOrDefault ["displayName", _profile getOrDefault ["messengerName", ""]]] call CBA_fnc_trim;
};
if (_username isEqualTo "") then {
	_username = name _unit;
};
if (_username isEqualTo "") then {
	_username = _label;
};

private _localPart = toLowerANSI _username;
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
	_localPart = "operator";
};

private _email = [_profile getOrDefault ["primaryEmail", _profile getOrDefault ["email", ""]]] call CBA_fnc_trim;
if (_email isEqualTo "") then {
	private _emailDomain = [_profile getOrDefault ["emailDomain", ""]] call CBA_fnc_trim;
	if (_emailDomain isEqualTo "") then {
		_emailDomain = "mmcsystems.com";
	} else {
		if ((_emailDomain select [0, 1]) isEqualTo "@") then {
			_emailDomain = _emailDomain select [1];
		};
	};
	_email = format ["%1@%2", _localPart, _emailDomain];
};

_device setVariable [QGVAR(isComputer), true, true];
_device setVariable [QGVAR(isMobileComputer), true, true];
_device setVariable [QGVAR(mobileOwnerUid), _ownerUid, true];
_device setVariable [QGVAR(mobileOwnerUnit), _unit, true];
_device setVariable [QGVAR(mobileOwnerName), _ownerName, true];
_device setVariable [QGVAR(mobileOwnerIsPlayer), isPlayer _unit, true];
_device setVariable [QGVAR(mobileDeviceKey), _deviceKey, true];
_device setVariable [QGVAR(destroyed), false, true];
_device setVariable [QGVAR(poweredOn), true, true];
_device setVariable [QGVAR(booting), false, true];
_device setVariable [QGVAR(mobileDefaultOrientation), _orientation, true];
_device setVariable [QGVAR(mobileDeviceLabel), _label, true];
_device setVariable [QGVAR(mobileItemClass), _uniqueClass, true];
_device setVariable [QGVAR(mobileSource), "personal", true];

private _data = _device getVariable [QGVAR(data), createHashMap];
if (count _data == 0) then {
	_data = [createHashMapFromArray [
		["systemName", format ["%1 Mobile", _username]],
		["closedSystem", true],
		["loginRequired", false],
		["autoLoginUsername", _username],
		["desktopTitle", "Mobile Device"],
		["desktopContent", "Personal mobile MMC session.<br/><br/>Files, mail, messages, and notes linked to this profile are available here."],
		["disabledApps", []]
	]] call FUNC(createDefaultData);
	_device setVariable [QGVAR(data), _data, true];
	[_device, _username, "", _email, _profile getOrDefault ["theme", "default"], createHashMap, "direct", _profile getOrDefault ["disabledApps", []]] call FUNC(addUser);
} else {
	_data set ["systemName", _data getOrDefault ["systemName", format ["%1 Mobile", _username]]];
	_data set ["loginRequired", false];
	_data set ["closedSystem", true];
	_data set ["autoLoginUsername", _data getOrDefault ["autoLoginUsername", _username]];
	_device setVariable [QGVAR(data), _data, true];
};

private _profileUsername = (_device getVariable [QGVAR(data), createHashMap]) getOrDefault ["autoLoginUsername", _username];
if (_profileUsername isEqualTo "") then {
	_profileUsername = _username;
};

private _lockCode = [_profile getOrDefault ["lockCode", ""]] call CBA_fnc_trim;
_data = _device getVariable [QGVAR(data), createHashMap];
_data set ["mobileOwnerUid", _ownerUid];
_data set ["mobileOwnerName", _ownerName];
_data set ["mobileOwnerIsPlayer", isPlayer _unit];
_device setVariable [QGVAR(data), _data, true];
if (_lockCode isNotEqualTo "") then {
	_data set ["mobileLockCode", _lockCode];
	_device setVariable [QGVAR(data), _data, true];
	_device setVariable [QGVAR(mobileLockCode), _lockCode, true];
	_device setVariable [QGVAR(mobileLockCodeSet), true, true];
	_device setVariable [QGVAR(mobileLockCodeSource), "profile", true];
} else {
	if ("mobileLockCode" in keys _data) then {
		_device setVariable [QGVAR(mobileLockCode), _data getOrDefault ["mobileLockCode", ""], true];
		_device setVariable [QGVAR(mobileLockCodeSet), (_data getOrDefault ["mobileLockCode", ""]) isNotEqualTo "", true];
		_device setVariable [QGVAR(mobileLockCodeSource), "deviceData", true];
	} else {
		_device setVariable [QGVAR(mobileLockCode), "", true];
		_device setVariable [QGVAR(mobileLockCodeSet), false, true];
		_device setVariable [QGVAR(mobileLockCodeSource), "none", true];
	};
};

private _appliedContentProfiles = _device getVariable [QGVAR(mobileAppliedContentProfiles), []];
if !(_appliedContentProfiles isEqualType []) then {
	_appliedContentProfiles = [];
};
private _hasSeedContent = (_profile getOrDefault ["files", []]) isNotEqualTo []
	|| {(_profile getOrDefault ["mails", _profile getOrDefault ["mail", []]]) isNotEqualTo []
	|| {(_profile getOrDefault ["notes", []]) isNotEqualTo []
	|| {(_profile getOrDefault ["messages", _profile getOrDefault ["messengerMessages", []]]) isNotEqualTo []}}};
private _shouldApplySeedContent = _profileId isEqualTo "" || {!(_profileId in _appliedContentProfiles) || {_profile getOrDefault ["reapplyContent", false]}};

[_device, _unit, _profile, _profileUsername, _shouldApplySeedContent] call FUNC(applyMobileProfile);
if (_shouldApplySeedContent && {_profileId isNotEqualTo "" && _hasSeedContent}) then {
	_appliedContentProfiles pushBackUnique _profileId;
};

private _appliedProfiles = _device getVariable [QGVAR(mobileAppliedProfiles), []];
if !(_appliedProfiles isEqualType []) then {
	_appliedProfiles = [];
};
if (_profileId isNotEqualTo "") then {
	_appliedProfiles pushBackUnique _profileId;
};
_device setVariable [QGVAR(mobileAppliedProfiles), _appliedProfiles, true];
_device setVariable [QGVAR(mobileAppliedContentProfiles), _appliedContentProfiles, true];
if (_createIfMissing && {_profileId isNotEqualTo ""}) then {
	_givenDeviceProfiles pushBackUnique _profileId;
	_unit setVariable [QGVAR(mobileProfileGivenDeviceIds), _givenDeviceProfiles, true];
};
[_device] call FUNC(ensureAutoLoginUser);

GVAR(mobileDevices) set [_storeKey, _device];
if !(GVAR(registeredComputers) isEqualType []) then {
	GVAR(registeredComputers) = [];
};
GVAR(registeredComputers) pushBackUnique _device;

private _publicMobileDevices = missionNamespace getVariable [QGVAR(mobileDeviceObjects), []];
_publicMobileDevices pushBackUnique _device;
missionNamespace setVariable [QGVAR(mobileDeviceObjects), _publicMobileDevices, true];

private _publicComputers = missionNamespace getVariable [QGVAR(registeredComputerObjects), []];
_publicComputers pushBackUnique _device;
missionNamespace setVariable [QGVAR(registeredComputerObjects), _publicComputers, true];

["MobileProfile", "Prepared profile inventory device", createHashMapFromArray [
	["unit", format ["%1:%2", name _unit, typeOf _unit]],
	["profileId", _profileId],
	["baseClass", _baseClass],
	["uniqueClass", _uniqueClass],
	["ownerUid", _ownerUid],
	["ownerName", _ownerName],
	["username", _profileUsername],
	["email", _email],
	["seedContent", _shouldApplySeedContent],
	["files", count (_profile getOrDefault ["files", []])],
	["mails", count (_profile getOrDefault ["mails", _profile getOrDefault ["mail", []]])],
	["notes", count (_profile getOrDefault ["notes", []])],
	["messages", count (_profile getOrDefault ["messages", _profile getOrDefault ["messengerMessages", []]])]
]] call FUNC(debugLog);

_uniqueClass
