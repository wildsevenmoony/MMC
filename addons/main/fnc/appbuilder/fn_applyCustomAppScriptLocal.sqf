#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Executes a custom app script locally and applies metadata used by the launcher.
 *
 * Arguments:
 * 0: Computer or mobile device object <OBJECT>
 * 1: Script path <STRING>
 * 2: Launcher priority <NUMBER, default: 100>
 * 3: Source module id <STRING, default: "">
 * 4: Profile/config passed to the script <HASHMAP, default: createHashMap>
 *
 * Return Value:
 * Added or updated app ids <ARRAY>
 *
 * Example:
 * [_computer, "myCustomApp.sqf", 50, "module_1"] call MMC_fnc_applyCustomAppScriptLocal
 */

params [
	["_object", objNull, [objNull]],
	["_script", "", [""]],
	["_priority", 100, [0, ""]],
	["_sourceModule", "", [""]],
	["_profile", createHashMap, [createHashMap]]
];

if (!hasInterface || {isNull _object}) exitWith {[]};

_script = [_script] call CBA_fnc_trim;
if (_script isEqualTo "") exitWith {[]};
if !(_priority isEqualType 0) then {
	_priority = parseNumber str _priority;
};

if !(fileExists _script) exitWith {
	diag_log format ["[MMC] Custom app script not found: %1", _script];
	["CustomApps", "Custom app script not found", createHashMapFromArray [
		["target", _object],
		["script", _script],
		["priority", _priority],
		["sourceModule", _sourceModule]
	]] call FUNC(debugLog);
	[]
};

private _beforeIds = [];
{
	if (_x isEqualType createHashMap) then {
		private _id = toLowerANSI (_x getOrDefault ["id", ""]);
		if (_id isNotEqualTo "") then {
			_beforeIds pushBackUnique _id;
		};
	};
} forEach (_object getVariable [QGVAR(customApps), []]);

private _result = [_object, player, _profile] call (compile preprocessFileLineNumbers _script);
private _resultIds = [];
if (_result isEqualType "") then {
	_resultIds pushBackUnique (toLowerANSI _result);
} else {
	if (_result isEqualType []) then {
		{
			if (_x isEqualType "") then {
				_resultIds pushBackUnique (toLowerANSI _x);
			};
		} forEach _result;
	};
};

private _apps = _object getVariable [QGVAR(customApps), []];
if !(_apps isEqualType []) then {
	_apps = [];
};

private _appliedIds = [];
{
	if (_x isEqualType createHashMap) then {
		private _id = toLowerANSI (_x getOrDefault ["id", ""]);
		private _isNew = !(_id in _beforeIds);
		private _isReturned = _id in _resultIds;
		private _sameSource = _sourceModule isNotEqualTo "" && {_x getOrDefault ["sourceModule", ""] isEqualTo _sourceModule};
		private _sameScript = _script isEqualTo (_x getOrDefault ["script", ""]);
		private _shouldStamp = _isNew || _isReturned || _sameSource || _sameScript;

		if (_id isNotEqualTo "" && _shouldStamp) then {
			_x set ["priority", _priority];
			_x set ["sourceModule", _sourceModule];
			_x set ["script", _script];
			_appliedIds pushBackUnique _id;
		};
	};
} forEach _apps;

_apps = [_apps] call FUNC(sortCustomApps);
_object setVariable [QGVAR(customApps), _apps];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (!isNull _display && {_object isEqualTo (_display getVariable [QGVAR(computer), objNull])}) then {
	[_display] call FUNC(refreshAppButtons);
};

["CustomApps", "Executed custom app script", createHashMapFromArray [
	["target", _object],
	["script", _script],
	["priority", _priority],
	["sourceModule", _sourceModule],
	["result", _result],
	["appIds", _appliedIds]
]] call FUNC(debugLog);

_appliedIds
