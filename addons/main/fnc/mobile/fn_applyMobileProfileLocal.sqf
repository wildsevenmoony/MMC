#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Applies local scripted app content from matching mobile profiles.
 *
 * Arguments:
 * 0: Mobile computer object <OBJECT>
 * 1: Player <OBJECT>
 * 2: Matching profiles <ARRAY>
 *
 * Return Value:
 * Applied <BOOL>
 */

params [
	["_device", objNull, [objNull]],
	["_player", player, [objNull]],
	["_profiles", [], [[]]]
];

if (isNull _device) exitWith {false};

["MobileProfile", "Applying local mobile profile apps", createHashMapFromArray [
	["device", _device],
	["profiles", _profiles apply {
		if (_x isEqualType createHashMap) then {
			createHashMapFromArray [
				["id", _x getOrDefault ["id", ""]],
				["apps", count (_x getOrDefault ["apps", []])],
				["appScripts", _x getOrDefault ["appScripts", []]]
			]
		} else {
			str _x
		}
	}]
]] call FUNC(debugLog);

private _asArray = {
	params ["_value"];
	if (isNil "_value") exitWith {[]};
	if (_value isEqualType []) exitWith {_value};
	if (_value isEqualType "") exitWith {[_value]};
	[_value]
};

private _normalizeAppScript = {
	params ["_entry"];

	private _script = "";
	private _priority = 100;
	private _sourceModule = "";

	if (_entry isEqualType "") then {
		_script = _entry;
	} else {
		if (_entry isEqualType createHashMap) then {
			_script = _entry getOrDefault ["script", ""];
			_priority = _entry getOrDefault ["priority", 100];
			_sourceModule = _entry getOrDefault ["sourceModule", ""];
		} else {
			if (_entry isEqualType []) then {
				if (_entry isNotEqualTo [] && {(_entry select 0) isEqualType ""}) then {
					_script = _entry param [0, "", [""]];
					_priority = _entry param [1, 100, [0, ""]];
					_sourceModule = _entry param [2, "", [""]];
				} else {
					private _map = createHashMapFromArray _entry;
					_script = _map getOrDefault ["script", ""];
					_priority = _map getOrDefault ["priority", 100];
					_sourceModule = _map getOrDefault ["sourceModule", ""];
				};
			};
		};
	};

	_script = [_script] call CBA_fnc_trim;
	if !(_priority isEqualType 0) then {
		_priority = parseNumber str _priority;
	};

	createHashMapFromArray [
		["script", _script],
		["priority", _priority],
		["sourceModule", _sourceModule]
	]
};

{
	[_device, _x] call FUNC(removeApp);
} forEach (_device getVariable [QGVAR(mobileProfileAppIds), []]);

private _appIds = [];
{
	private _profile = _x;
	if (_profile isEqualType createHashMap) then {
		{
			private _app = if (_x isEqualType createHashMap) then {_x} else {createHashMapFromArray _x};
			private _id = _app getOrDefault ["id", ""];
			if (_id isNotEqualTo "") then {
				[
					_device,
					_id,
					_app getOrDefault ["label", _id],
					_app getOrDefault ["content", ""],
					_app getOrDefault ["actions", []],
					_app getOrDefault ["extra", createHashMap]
				] call FUNC(addApp);
				_appIds pushBackUnique (toLowerANSI _id);
				["MobileProfile", "Added inline mobile profile app", createHashMapFromArray [
					["profileId", _profile getOrDefault ["id", ""]],
					["appId", _id],
					["label", _app getOrDefault ["label", _id]]
				]] call FUNC(debugLog);
			};
		} forEach (_profile getOrDefault ["apps", []]);

		{
			private _scriptConfig = [_x] call _normalizeAppScript;
			private _script = _scriptConfig getOrDefault ["script", ""];
			private _ids = [
				_device,
				_script,
				_scriptConfig getOrDefault ["priority", 100],
				_scriptConfig getOrDefault ["sourceModule", ""],
				_profile
			] call FUNC(applyCustomAppScriptLocal);
			{
				_appIds pushBackUnique _x;
			} forEach _ids;
		} forEach ([_profile getOrDefault ["appScripts", []]] call _asArray);
	};
} forEach _profiles;

_device setVariable [QGVAR(mobileProfileAppIds), _appIds];
["MobileProfile", "Applied local mobile profile apps result", createHashMapFromArray [
	["device", _device],
	["appIds", _appIds],
	["customApps", (_device getVariable [QGVAR(customApps), []]) apply {_x getOrDefault ["id", ""]}]
]] call FUNC(debugLog);
true
