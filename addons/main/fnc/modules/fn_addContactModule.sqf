#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Registers a contact group from synced MMC users, mobile profiles, devices, and units.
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

private _refs = [];
private _refSignatures = [];
{
	private _targetRefs = [_x] call FUNC(contactRefsFromObject);
	{
		private _signature = str _x;
		if !(_signature in _refSignatures) then {
			_refs pushBack _x;
			_refSignatures pushBack _signature;
		};
	} forEach _targetRefs;
} forEach _objects;

private _showSideContacts = _logic getVariable [QGVAR(contactShowSideContacts), false];
private _showFriendlyContacts = _logic getVariable [QGVAR(contactShowFriendlyContacts), false];
private _addSyncedContacts = _logic getVariable [QGVAR(contactAddSyncedContacts), true];
private _excludeCivilians = _logic getVariable [QGVAR(contactExcludeCivilians), true];

if (_refs isEqualTo []) exitWith {
	["Contacts", "Add Contact module ignored because no contact-capable synced objects were found", createHashMapFromArray [
		["logic", _logic],
		["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}]
	]] call FUNC(debugLog);
	true
};

private _id = format ["contact_%1", netId _logic];
if (_id isEqualTo "contact_") then {
	_id = format ["contact_%1", _logic];
};
_id = toLowerANSI _id;

private _rule = createHashMapFromArray [
	["id", _id],
	["owners", _refs],
	["contacts", _refs],
	["addSyncedContacts", _addSyncedContacts],
	["showSideContacts", _showSideContacts],
	["showFriendlyContacts", _showFriendlyContacts],
	["excludeCivilians", _excludeCivilians]
];

_logic setVariable [QGVAR(isContactModule), true, true];
_logic setVariable [QGVAR(contactRuleId), _id, true];
_logic setVariable [QGVAR(contactRule), _rule, true];

[_id, _rule] call FUNC(registerContactRule);
[_id, _rule] remoteExecCall [QFUNC(registerContactRule), 0, format [QGVAR(contactRule_%1), _id]];

["Contacts", "Add Contact module registered", createHashMapFromArray [
	["id", _id],
	["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["refs", count _refs],
	["addSyncedContacts", _addSyncedContacts],
	["showSideContacts", _showSideContacts],
	["showFriendlyContacts", _showFriendlyContacts],
	["excludeCivilians", _excludeCivilians]
]] call FUNC(debugLog);

true
