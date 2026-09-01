#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a scripted custom app to synced MMC computers or mobile profiles.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synced objects <ARRAY, default: []>
 * 2: Activated <BOOL, default: true>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [_logic, synchronizedObjects _logic, true] call MMC_fnc_addCustomAppModule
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

private _script = [_logic getVariable [QGVAR(customAppScript), ""]] call CBA_fnc_trim;
private _priority = _logic getVariable [QGVAR(customAppPriority), 100];
if !(_priority isEqualType 0) then {
	_priority = parseNumber str _priority;
};
private _sourceModule = netId _logic;
if (_sourceModule isEqualTo "") then {
	_sourceModule = format ["%1", _logic];
};

if (_script isEqualTo "") exitWith {
	["Modules", "Add Custom App ignored because no script was configured", createHashMapFromArray [
		["module", _logic],
		["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}]
	]] call FUNC(debugLog);
	if (!is3DEN) then {
		deleteVehicle _logic;
	};
	true
};

private _profileModules = _objects select {
	private _type = typeOf _x;
	(_x getVariable [QGVAR(isMobileProfileModule), false]) || {_type in [QGVAR(mobileProfile), QGVAR(assignMobileProfile)]}
};

["Modules", "Add Custom App module resolving targets", createHashMapFromArray [
	["module", _logic],
	["script", _script],
	["priority", _priority],
	["sourceModule", _sourceModule],
	["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["profileModules", count _profileModules]
]] call FUNC(debugLog);

{
	private _profile = _x getVariable [QGVAR(mobileProfileConfig), createHashMap];
	if !(_profile isEqualType createHashMap) then {
		_profile = createHashMap;
	};

	private _scripts = +(_profile getOrDefault ["appScripts", []]);
	if !(_scripts isEqualType []) then {
		_scripts = [];
	};

	_scripts = _scripts select {
		if (_x isEqualType createHashMap) then {
			_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule
		} else {
			true
		}
	};
	_scripts pushBack createHashMapFromArray [
		["sourceModule", _sourceModule],
		["script", _script],
		["priority", _priority]
	];

	_profile set ["appScripts", _scripts];
	_x setVariable [QGVAR(mobileProfileConfig), _profile, true];
	private _profileId = _profile getOrDefault ["id", _x getVariable [QGVAR(mobileProfileId), "mobile_profile"]];
	[_profileId, _profile] call FUNC(registerMobileProfile);
	[_profileId, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _profileId]];
	["Modules", "Add Custom App enriched mobile profile", createHashMapFromArray [
		["profileModule", _x],
		["profileId", _profileId],
		["script", _script],
		["priority", _priority],
		["scriptCount", count _scripts]
	]] call FUNC(debugLog);
} forEach _profileModules;

private _targets = _objects select {
	!(_x isKindOf "Logic")
	&& {!(_x getVariable [QGVAR(isMobileDeviceObject), false])}
};
private _registerModules = _objects select {typeOf _x isEqualTo QGVAR(registerComputer)};
{
	private _registeredObjects = _x getVariable [QGVAR(registeredComputerObjects), []];
	if (_registeredObjects isEqualTo []) then {
		_registeredObjects = (synchronizedObjects _x) select {!(_x isKindOf "Logic")};
	};
	_targets append _registeredObjects;
} forEach _registerModules;
_targets = _targets arrayIntersect _targets;

{
	if (!isNull _x) then {
		private _targetKey = (netId _x) splitString ":/" joinString "_";
		private _sourceKey = _sourceModule splitString ":/" joinString "_";
		[_x, _script, _priority, _sourceModule, createHashMap] remoteExecCall [
			QFUNC(applyCustomAppScriptLocal),
			0,
			format [QGVAR(customApp_%1_%2), _targetKey, _sourceKey]
		];
	};
} forEach _targets;

if (!is3DEN) then {
	deleteVehicle _logic;
};

true
