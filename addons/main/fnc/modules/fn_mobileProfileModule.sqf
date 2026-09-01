#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Registers an Eden Mobile Profile module for synced-unit assignment or
 * optional advanced matching of personal inventory MMC devices.
 *
 * Arguments:
 * 0: Module logic or 3DEN callback mode <OBJECT or STRING>
 * 1: Synced objects or 3DEN callback input <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * Registered <BOOL>
 */

private _logic = objNull;
private _objects = [];
private _activated = true;

if ((_this param [0, objNull]) isEqualType "") then {
	private _mode = _this param [0, "", [""]];
	private _input = _this param [1, [], [[]]];

	if !(_mode in ["init", "attributesChanged3DEN", "registeredToWorld3DEN", "connectionChanged3DEN"]) exitWith {true};

	_input params [
		["_logicInput", objNull, [objNull]],
		["_activatedInput", true, [true]]
	];

	_logic = _logicInput;
	_activated = _activatedInput;

	if (is3DEN) exitWith {true};
} else {
	_this params [
		["_logicInput", objNull, [objNull]],
		["_objectsInput", [], [[]]],
		["_activatedInput", true, [true]]
	];

	_logic = _logicInput;
	_objects = _objectsInput;
	_activated = _activatedInput;
};

if (!_activated || {isNull _logic}) exitWith {true};

_objects append (synchronizedObjects _logic);
_objects = _objects arrayIntersect _objects;

["MobileProfile", "Module activation", createHashMapFromArray [
	["logic", _logic],
	["objects", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["activated", _activated]
]] call FUNC(debugLog);

private _splitList = {
	params [["_text", "", [""]]];

	private _list = [];
	{
		private _entry = [_x] call CBA_fnc_trim;
		_entry = _entry splitString """'" joinString "";
		if (_entry isNotEqualTo "") then {
			_list pushBackUnique _entry;
		};
	} forEach (_text splitString ",");
	_list
};

private _units = _objects select {_x isKindOf "CAManBase"};
private _id = toLowerANSI ([_logic getVariable [QGVAR(mobileProfileId), ""]] call CBA_fnc_trim);
if (_id isEqualTo "") then {
	_id = format ["mobile_profile_%1", netId _logic];
};

private _useAdvancedSelectors = _logic getVariable [QGVAR(mobileProfileUseAdvancedSelectors), false];
private _sourceSetting = _logic getVariable [QGVAR(mobileProfileSource), "personal"];
private _sources = if (_useAdvancedSelectors) then {
	switch (_sourceSetting) do {
		case "picked": {["picked"]};
		case "both": {["personal", "picked"]};
		default {["personal"]};
	}
} else {
	["personal"]
};

private _unitVars = [];
{
	private _var = vehicleVarName _x;
	if (_var isNotEqualTo "") then {
		_unitVars pushBackUnique _var;
	};
} forEach _units;

private _unitNetIds = _units apply {netId _x} select {_x isNotEqualTo ""};
private _advancedItemClasses = [_logic getVariable [QGVAR(mobileProfileItemClasses), ""]] call _splitList;
private _advancedDeviceIds = [_logic getVariable [QGVAR(mobileProfileDeviceIds), ""]] call _splitList;
private _advancedUIDs = [_logic getVariable [QGVAR(mobileProfileUIDs), ""]] call _splitList;
private _advancedPlayerNames = [_logic getVariable [QGVAR(mobileProfilePlayerNames), ""]] call _splitList;
private _advancedUnitVars = [_logic getVariable [QGVAR(mobileProfileUnitVars), ""]] call _splitList;
private _advancedUnitClasses = [_logic getVariable [QGVAR(mobileProfileUnitClasses), ""]] call _splitList;
private _advancedFactions = [_logic getVariable [QGVAR(mobileProfileFactions), ""]] call _splitList;
private _advancedGroups = [_logic getVariable [QGVAR(mobileProfileGroups), ""]] call _splitList;
private _advancedSide = _logic getVariable [QGVAR(mobileProfileSide), ""];

private _sideList = [];
if (_useAdvancedSelectors && {_advancedSide isNotEqualTo ""}) then {
	_sideList = [_advancedSide];
};

private _selectorUnitVars = +_unitVars;
if (_useAdvancedSelectors) then {
	{
		_selectorUnitVars pushBackUnique _x;
	} forEach _advancedUnitVars;
};
if (!_useAdvancedSelectors && {_units isEqualTo []}) then {
	_selectorUnitVars = ["__mmc_profile_no_synced_unit__"];
};

private _selectorUnitClasses = if (_useAdvancedSelectors) then {_advancedUnitClasses} else {[]};
private _selectorFactions = if (_useAdvancedSelectors) then {_advancedFactions} else {[]};
private _selectorGroups = if (_useAdvancedSelectors) then {_advancedGroups} else {[]};
private _selectorUIDs = if (_useAdvancedSelectors) then {_advancedUIDs} else {[]};
private _selectorPlayerNames = if (_useAdvancedSelectors) then {_advancedPlayerNames} else {[]};
private _selectorItemClasses = if (_useAdvancedSelectors) then {_advancedItemClasses} else {[]};
private _selectorDeviceIds = if (_useAdvancedSelectors) then {_advancedDeviceIds} else {[]};

private _giveDevice = _logic getVariable [QGVAR(mobileProfileGiveDevice), false];
private _deviceItemClass = _logic getVariable [QGVAR(mobileProfileDevice), QGVAR(smartphone)];
if !(_deviceItemClass isEqualType "") then {
	_deviceItemClass = QGVAR(smartphone);
};
if (_deviceItemClass isEqualTo "") then {
	_deviceItemClass = QGVAR(smartphone);
};

private _profile = _logic getVariable [QGVAR(mobileProfileConfig), createHashMap];
if !(_profile isEqualType createHashMap) then {
	_profile = createHashMap;
};

_profile set ["id", _id];
_profile set ["priority", _logic getVariable [QGVAR(mobileProfilePriority), 100]];
_profile set ["sources", _sources];
_profile set ["units", _units];
_profile set ["unitObjects", _units];
_profile set ["unitNetIds", _unitNetIds];
_profile set ["unitVars", _selectorUnitVars];
_profile set ["unitClasses", _selectorUnitClasses];
_profile set ["factions", _selectorFactions];
_profile set ["groups", _selectorGroups];
_profile set ["playerUIDs", _selectorUIDs];
_profile set ["playerNames", _selectorPlayerNames];
_profile set ["itemClasses", _selectorItemClasses];
_profile set ["deviceIds", _selectorDeviceIds];
_profile set ["sides", _sideList];
_profile deleteAt "side";
_profile deleteAt "source";

_profile set ["theme", _logic getVariable [QGVAR(mobileProfileTheme), "default"]];
_profile set ["aliases", [_logic getVariable [QGVAR(mobileProfileAliases), ""]] call _splitList];
private _primaryEmail = [_logic getVariable [QGVAR(mobileProfileEmail), _logic getVariable [QGVAR(assignMobileProfileEmail), ""]]] call CBA_fnc_trim;
if (_primaryEmail isNotEqualTo "") then {
	_profile set ["primaryEmail", _primaryEmail];
} else {
	_profile deleteAt "primaryEmail";
	_profile deleteAt "email";
};
private _emailDomain = [_logic getVariable [QGVAR(mobileProfileEmailDomain), ""]] call CBA_fnc_trim;
if (_emailDomain isNotEqualTo "") then {
	_profile set ["emailDomain", _emailDomain];
} else {
	_profile deleteAt "emailDomain";
};
private _lockCode = [_logic getVariable [QGVAR(mobileLockCode), ""]] call CBA_fnc_trim;
if (_lockCode isNotEqualTo "") then {
	_profile set ["lockCode", _lockCode];
} else {
	_profile deleteAt "lockCode";
};
private _hackFailureCode = [_logic getVariable [QGVAR(hackFailureCode), ""]] call CBA_fnc_trim;
if (_hackFailureCode isNotEqualTo "") then {
	_profile set ["hackFailureCode", _hackFailureCode];
} else {
	_profile deleteAt "hackFailureCode";
};
private _messengerName = [_logic getVariable [QGVAR(messengerName), ""]] call CBA_fnc_trim;
if (_messengerName isNotEqualTo "") then {
	_profile set ["displayName", _messengerName];
	_profile set ["messengerName", _messengerName];
} else {
	_profile deleteAt "displayName";
	_profile deleteAt "messengerName";
};

private _appScripts = [_logic getVariable [QGVAR(mobileProfileAppScripts), ""]] call _splitList;
if (_appScripts isNotEqualTo []) then {
	_profile set ["appScripts", _appScripts];
};

_profile set ["disabledApps", [_logic] call FUNC(getDisabledAppsFromConfig)];
_profile = [_profile, _objects, _logic] call FUNC(enrichMobileProfileFromModules);

["MobileProfile", "Profile built", createHashMapFromArray [
	["id", _id],
	["sources", _profile getOrDefault ["sources", []]],
	["useAdvancedSelectors", _useAdvancedSelectors],
	["giveDevice", _giveDevice],
	["deviceItemClass", _deviceItemClass],
	["syncedUnits", _units apply {format ["%1:%2", name _x, typeOf _x]}],
	["theme", _profile getOrDefault ["theme", ""]],
	["hasLockCode", (_profile getOrDefault ["lockCode", ""]) isNotEqualTo ""],
	["primaryEmail", _profile getOrDefault ["primaryEmail", ""]],
	["aliases", _profile getOrDefault ["aliases", []]],
	["itemClasses", _profile getOrDefault ["itemClasses", []]],
	["deviceIds", _profile getOrDefault ["deviceIds", []]],
	["unitVars", _profile getOrDefault ["unitVars", []]],
	["unitNetIds", _profile getOrDefault ["unitNetIds", []]],
	["sides", _profile getOrDefault ["sides", []]],
	["files", count (_profile getOrDefault ["files", []])],
	["mails", count (_profile getOrDefault ["mails", []])],
	["notes", count (_profile getOrDefault ["notes", []])],
	["messages", count (_profile getOrDefault ["messages", []])],
	["hasLayout", count (_profile getOrDefault ["layout", createHashMap]) > 0],
	["hasDesktop", ("desktopContent" in (keys _profile)) || {"desktopScript" in (keys _profile)}]
]] call FUNC(debugLog);

_logic setVariable [QGVAR(isMobileProfileModule), true, true];
_logic setVariable [QGVAR(mobileProfileId), _id, true];
_logic setVariable [QGVAR(mobileProfileConfig), _profile, true];

{
	private _assignedProfiles = _x getVariable [QGVAR(assignedMobileProfileIds), []];
	if !(_assignedProfiles isEqualType []) then {
		_assignedProfiles = [];
	};
	_assignedProfiles pushBackUnique _id;
	_x setVariable [QGVAR(assignedMobileProfileIds), _assignedProfiles, true];

	private _assignedConfigs = _x getVariable [QGVAR(assignedMobileProfileConfigs), []];
	if !(_assignedConfigs isEqualType []) then {
		_assignedConfigs = [];
	};
	private _assignedProfile = +_profile;
	_assignedProfile deleteAt "units";
	_assignedProfile deleteAt "unitObjects";
	private _configIndex = _assignedConfigs findIf {
		_x isEqualType createHashMap && {toLowerANSI (_x getOrDefault ["id", ""]) isEqualTo _id}
	};
	if (_configIndex < 0) then {
		_assignedConfigs pushBack _assignedProfile;
	} else {
		_assignedConfigs set [_configIndex, _assignedProfile];
	};
	_x setVariable [QGVAR(assignedMobileProfileConfigs), _assignedConfigs, true];
} forEach _units;

[_id, _profile] call FUNC(registerMobileProfile);
[_id, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _id]];

["MobileProfile", "Profile registered", createHashMapFromArray [
	["id", _id],
	["registeredProfiles", count GVAR(mobileProfiles)]
]] call FUNC(debugLog);

if (_units isNotEqualTo []) then {
	["MobileProfile", "Preparing profile devices for synced units", createHashMapFromArray [
		["id", _id],
		["giveDevice", _giveDevice],
		["itemClass", _deviceItemClass],
		["units", _units apply {name _x}]
	]] call FUNC(debugLog);

	{
		private _unit = _x;
		private _deviceAssignments = [];
		{
			private _deviceType = [_x] call FUNC(getMobileDeviceType);
			if (count _deviceType > 0) then {
				_deviceAssignments pushBackUnique [_x, false];
			};
		} forEach ((items _unit) + (assignedItems _unit));
		if (_giveDevice) then {
			_deviceAssignments pushBackUnique [_deviceItemClass, true];
		};

		{
			_x params [
				["_assignmentClass", "", [""]],
				["_createIfMissing", false, [true]]
			];
			[_unit, _assignmentClass, _profile, _createIfMissing] call FUNC(assignProfileDeviceServer);
		} forEach _deviceAssignments;
	} forEach _units;
};

// Keep the logic alive so synced content modules can enrich this profile.
true
