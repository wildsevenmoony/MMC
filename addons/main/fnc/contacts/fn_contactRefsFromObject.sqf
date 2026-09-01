#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Builds contact matching references from synced units, computers, users, and mobile profile modules.
 *
 * Arguments:
 * 0: Synced object or module <OBJECT>
 *
 * Return Value:
 * Contact references <ARRAY>
 */

params [["_target", objNull, [objNull]]];

if (isNull _target) exitWith {[]};

private _ref = createHashMapFromArray [
	["emails", []],
	["usernames", []],
	["messengerIds", []],
	["profileIds", []],
	["unitNetIds", []],
	["unitVars", []],
	["objectNetIds", []],
	["objectVars", []],
	["deviceIds", []]
];

private _push = {
	params [["_key", "", [""]], ["_value", []]];

	private _values = if (_value isEqualType []) then {_value} else {[_value]};
	private _list = _ref getOrDefault [_key, []];
	{
		private _entry = if (_x isEqualType "") then {[_x] call CBA_fnc_trim} else {str _x};
		_entry = toLowerANSI _entry;
		if (_entry isNotEqualTo "" && {!(_entry in _list)}) then {
			_list pushBack _entry;
		};
	} forEach _values;
	_ref set [_key, _list];
};

private _pushProfile = {
	params [["_profile", createHashMap, [createHashMap]]];

	if (count _profile == 0) exitWith {};

	["profileIds", _profile getOrDefault ["id", ""]] call _push;
	["emails", _profile getOrDefault ["primaryEmail", _profile getOrDefault ["email", ""]]] call _push;
	["emails", _profile getOrDefault ["aliases", _profile getOrDefault ["emailAliases", []]]] call _push;
	["usernames", _profile getOrDefault ["username", ""]] call _push;
	["unitNetIds", _profile getOrDefault ["unitNetIds", []]] call _push;
	["unitVars", _profile getOrDefault ["unitVars", _profile getOrDefault ["unitVar", []]]] call _push;
	["deviceIds", _profile getOrDefault ["deviceIds", _profile getOrDefault ["deviceId", []]]] call _push;
};

private _objectNetId = netId _target;
if (_objectNetId isNotEqualTo "") then {
	["objectNetIds", _objectNetId] call _push;
};
private _objectVar = vehicleVarName _target;
if (_objectVar isNotEqualTo "") then {
	["objectVars", _objectVar] call _push;
	if (_target isKindOf "CAManBase") then {
		["unitVars", _objectVar] call _push;
	};
};

if (_target isKindOf "CAManBase") then {
	private _unitNetId = netId _target;
	if (_unitNetId isNotEqualTo "") then {
		["unitNetIds", _unitNetId] call _push;
	};
	{
		["profileIds", _x] call _push;
	} forEach (_target getVariable [QGVAR(assignedMobileProfileIds), []]);
	{
		if (_x isEqualType createHashMap) then {
			[_x] call _pushProfile;
		};
	} forEach (_target getVariable [QGVAR(assignedMobileProfileConfigs), []]);
};

private _userConfig = _target getVariable [QGVAR(userConfig), createHashMap];
if (_userConfig isEqualType createHashMap && {count _userConfig > 0}) then {
	["emails", _userConfig getOrDefault ["email", ""]] call _push;
	["emails", _userConfig getOrDefault ["emailAliases", []]] call _push;
	["usernames", _userConfig getOrDefault ["username", ""]] call _push;
	["messengerIds", _target getVariable [QGVAR(messengerId), ""]] call _push;
};

private _profile = _target getVariable [QGVAR(mobileProfileConfig), createHashMap];
if (_profile isEqualType createHashMap && {count _profile > 0}) then {
	[_profile] call _pushProfile;
};
private _profileId = _target getVariable [QGVAR(mobileProfileId), ""];
if (_profileId isNotEqualTo "") then {
	["profileIds", _profileId] call _push;
};

private _data = _target getVariable [QGVAR(data), createHashMap];
if (_data isEqualType createHashMap && {count _data > 0}) then {
	["deviceIds", _data getOrDefault ["deviceId", ""]] call _push;
	{
		if (_x isEqualType createHashMap) then {
			["emails", _x getOrDefault ["email", ""]] call _push;
			["emails", _x getOrDefault ["emailAliases", []]] call _push;
			["usernames", _x getOrDefault ["username", ""]] call _push;
			["profileIds", _x getOrDefault ["mobileProfileIds", _x getOrDefault ["profileIds", []]]] call _push;
			["unitNetIds", _x getOrDefault ["unitNetIds", []]] call _push;
			["unitVars", _x getOrDefault ["unitVars", []]] call _push;
		};
	} forEach (_data getOrDefault ["users", []]);
};

if (((keys _ref) findIf {(_ref getOrDefault [_x, []]) isNotEqualTo []}) < 0) exitWith {[]};

[_ref]
