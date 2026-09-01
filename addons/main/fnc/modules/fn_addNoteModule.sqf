#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a configured note to synced MMC computers, users, and mobile profiles.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synced objects <ARRAY>
 * 2: Module activated <BOOL>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [_logic, synchronizedObjects _logic, true] call MMC_fnc_addNoteModule
 *
 * Public: No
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

private _title = [_logic getVariable [QGVAR(noteTitle), "Personal Note"]] call CBA_fnc_trim;
private _body = _logic getVariable [QGVAR(noteBody), ""];
private _sourceModule = netId _logic;
if (_sourceModule isEqualTo "") then {
	_sourceModule = format ["%1", _logic];
};
private _noteId = format ["%1:note", _sourceModule];

private _profileModules = _objects select {
	private _type = typeOf _x;
	(_x getVariable [QGVAR(isMobileProfileModule), false]) || {_type in [QGVAR(mobileProfile), QGVAR(assignMobileProfile)]}
};
private _userModules = _objects select {_x getVariable [QGVAR(isUserModule), false]};

["Modules", "Add Note module resolving targets", createHashMapFromArray [
	["module", _logic],
	["title", _title],
	["bodyLength", count _body],
	["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["profileModules", count _profileModules],
	["userModules", count _userModules]
]] call FUNC(debugLog);

{
	private _profile = _x getVariable [QGVAR(mobileProfileConfig), createHashMap];
	if !(_profile isEqualType createHashMap) then {
		_profile = createHashMap;
	};

	private _notes = _profile getOrDefault ["notes", []];
	if !(_notes isEqualType []) then {
		_notes = [];
	};
	_notes = _notes select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
	_notes pushBack createHashMapFromArray [
		["sourceModule", _sourceModule],
		["id", _noteId],
		["title", _title],
		["body", _body]
	];
	_profile set ["notes", _notes];
	_x setVariable [QGVAR(mobileProfileConfig), _profile, true];

	private _profileId = _profile getOrDefault ["id", _x getVariable [QGVAR(mobileProfileId), "mobile_profile"]];
	[_profileId, _profile] call FUNC(registerMobileProfile);
	[_profileId, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _profileId]];

	["Modules", "Add Note enriched mobile profile", createHashMapFromArray [
		["profileModule", _x],
		["profileId", _profileId],
		["title", _title],
		["noteCount", count _notes]
	]] call FUNC(debugLog);
} forEach _profileModules;

if (_userModules isNotEqualTo []) then {
	{
		private _userConfig = _x getVariable [QGVAR(userConfig), createHashMap];
		private _username = _userConfig getOrDefault ["username", ""];
		private _userSyncs = synchronizedObjects _x;
		private _targets = _userSyncs select {_x getVariable [QGVAR(isComputer), false]};
		private _registerModules = _userSyncs select {typeOf _x isEqualTo QGVAR(registerComputer)};
		{
			private _registeredObjects = _x getVariable [QGVAR(registeredComputerObjects), []];
			if (_registeredObjects isEqualTo []) then {
				_registeredObjects = (synchronizedObjects _x) select {!(_x isKindOf "Logic")};
			};
			_targets append _registeredObjects;
		} forEach _registerModules;
		_targets = _targets arrayIntersect _targets;
		if (_targets isEqualTo []) then {
			_targets = [] call FUNC(getRegisteredComputers);
		};

		{
			[_x, _title, _body, _username, _noteId, format ["%1:%2:%3", _sourceModule, netId _x, toLowerANSI _username]] call FUNC(addNote);
		} forEach _targets;
	} forEach _userModules;
} else {
	private _targets = _objects select {_x getVariable [QGVAR(isComputer), false]};
	private _registerModules = _objects select {typeOf _x isEqualTo QGVAR(registerComputer)};
	{
		private _registeredObjects = _x getVariable [QGVAR(registeredComputerObjects), []];
		if (_registeredObjects isEqualTo []) then {
			_registeredObjects = (synchronizedObjects _x) select {_x getVariable [QGVAR(isComputer), false]};
		};
		_targets append _registeredObjects;
	} forEach _registerModules;
	_targets = _targets arrayIntersect _targets;

	{
		if (!isNull _x) then {
			[_x, _title, _body, "", _noteId, format ["%1:%2:system", _sourceModule, netId _x]] call FUNC(addNote);
		};
	} forEach _targets;
};

if (!is3DEN) then {
	deleteVehicle _logic;
};

true
