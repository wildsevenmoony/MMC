#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a pre-authored Messenger conversation entry to synced MMC users, computers,
 * devices, or mobile profiles.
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
 * [_logic, synchronizedObjects _logic, true] call MMC_fnc_addMessengerConversationModule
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

private _direction = toLowerANSI ([_logic getVariable [QGVAR(messengerDirection), "received"]] call CBA_fnc_trim);
if !(_direction in ["received", "sent"]) then {
	_direction = "received";
};
private _counterpartName = [_logic getVariable [QGVAR(messengerCounterpartName), "Unknown Contact"]] call CBA_fnc_trim;
private _counterpartEmail = toLowerANSI ([_logic getVariable [QGVAR(messengerCounterpartEmail), ""]] call CBA_fnc_trim);
private _counterpartUsername = [_logic getVariable [QGVAR(messengerCounterpartUsername), ""]] call CBA_fnc_trim;
private _body = _logic getVariable [QGVAR(messengerBody), "Message body goes here."];
private _date = _logic getVariable [QGVAR(messengerDate), ""];
private _time = _logic getVariable [QGVAR(messengerTime), ""];
private _senderRead = _logic getVariable [QGVAR(messengerSenderRead), true];
private _recipientRead = _logic getVariable [QGVAR(messengerRecipientRead), false];
private _sourceModule = netId _logic;
if (_sourceModule isEqualTo "") then {
	_sourceModule = format ["%1", _logic];
};

private _safeText = {
	params [["_text", "", [""]]];

	private _safe = toLowerANSI ([_text] call CBA_fnc_trim);
	_safe = (_safe splitString " @.:/\'""[]{}()<>|,;") joinString "_";
	if (_safe isEqualTo "") then {
		_safe = "unknown";
	};
	_safe
};

private _buildIdentity = {
	params [
		["_name", "", [""]],
		["_email", "", [""]],
		["_username", "", [""]],
		["_side", "", [""]],
		["_prefix", "seed", [""]]
	];

	_name = [_name] call CBA_fnc_trim;
	_email = toLowerANSI ([_email] call CBA_fnc_trim);
	_username = [_username] call CBA_fnc_trim;
	_side = [_side] call CBA_fnc_trim;

	if (_name isEqualTo "") then {
		_name = _username;
	};
	if (_name isEqualTo "") then {
		_name = _email;
	};
	if (_name isEqualTo "") then {
		_name = "Unknown Contact";
	};

	private _idSeed = _email;
	if (_idSeed isEqualTo "") then {
		_idSeed = _username;
	};
	if (_idSeed isEqualTo "") then {
		_idSeed = _name;
	};

	createHashMapFromArray [
		["id", format ["%1:%2", _prefix, [_idSeed] call _safeText]],
		["name", _name],
		["email", _email],
		["username", _username],
		["side", _side]
	]
};

if (_counterpartName isEqualTo "") then {
	_counterpartName = _counterpartUsername;
};
if (_counterpartName isEqualTo "") then {
	_counterpartName = _counterpartEmail;
};
if (_counterpartName isEqualTo "") then {
	_counterpartName = "Unknown Contact";
};

private _counterpart = [_counterpartName, _counterpartEmail, _counterpartUsername, "", "contact"] call _buildIdentity;
private _profileModules = _objects select {
	private _type = typeOf _x;
	(_x getVariable [QGVAR(isMobileProfileModule), false]) || {_type in [QGVAR(mobileProfile), QGVAR(assignMobileProfile)]}
};
private _userModules = _objects select {_x getVariable [QGVAR(isUserModule), false]};

["Modules", "Add Messenger Conversation module resolving targets", createHashMapFromArray [
	["module", _logic],
	["direction", _direction],
	["counterpartName", _counterpartName],
	["counterpartEmail", _counterpartEmail],
	["counterpartUsername", _counterpartUsername],
	["bodyLength", count _body],
	["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["profileModules", count _profileModules],
	["userModules", count _userModules]
]] call FUNC(debugLog);

private _profileMessage = createHashMapFromArray [
	["sourceModule", _sourceModule],
	["direction", _direction],
	["counterpartName", _counterpartName],
	["counterpartEmail", _counterpartEmail],
	["counterpartUsername", _counterpartUsername],
	["body", _body],
	["date", _date],
	["time", _time],
	["senderRead", _senderRead],
	["recipientRead", _recipientRead]
];

{
	private _profile = _x getVariable [QGVAR(mobileProfileConfig), createHashMap];
	if !(_profile isEqualType createHashMap) then {
		_profile = createHashMap;
	};

	private _messages = _profile getOrDefault ["messages", []];
	if !(_messages isEqualType []) then {
		_messages = [];
	};
	_messages = _messages select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
	_messages pushBack _profileMessage;
	_messages = [_messages] call FUNC(sortMessengerMessages);
	_profile set ["messages", _messages];
	_x setVariable [QGVAR(mobileProfileConfig), _profile, true];

	private _profileId = _profile getOrDefault ["id", _x getVariable [QGVAR(mobileProfileId), "mobile_profile"]];
	[_profileId, _profile] call FUNC(registerMobileProfile);
	[_profileId, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _profileId]];

	["Modules", "Add Messenger Conversation enriched mobile profile", createHashMapFromArray [
		["profileModule", _x],
		["profileId", _profileId],
		["messageCount", count _messages]
	]] call FUNC(debugLog);
} forEach _profileModules;

private _seedForUser = {
	params [
		["_userConfig", createHashMap, [createHashMap]],
		["_targetObject", objNull, [objNull]]
	];

	private _username = _userConfig getOrDefault ["username", ""];
	private _email = _userConfig getOrDefault ["email", ""];
	private _name = _userConfig getOrDefault ["messengerName", _userConfig getOrDefault ["displayName", _username]];
	private _side = _userConfig getOrDefault ["messengerSide", _userConfig getOrDefault ["side", ""]];
	private _targetIdentity = createHashMap;

	if (!isNull _targetObject) then {
		_targetIdentity = [_targetObject, _userConfig] call FUNC(getMessengerIdentityForUser);
	};
	if (count _targetIdentity == 0) then {
		_targetIdentity = [_name, _email, _username, _side, "user"] call _buildIdentity;
	};

	private _targetKey = _email;
	if (_targetKey isEqualTo "") then {
		_targetKey = _username;
	};
	if (_targetKey isEqualTo "" && {!isNull _targetObject}) then {
		_targetKey = netId _targetObject;
	};
	private _sourceId = format ["%1:%2", _sourceModule, [_targetKey] call _safeText];

	[
		_targetIdentity,
		_counterpart,
		_direction,
		_body,
		_date,
		_time,
		_sourceId,
		_senderRead,
		_recipientRead
	] call FUNC(seedMessengerConversation)
};

if (_userModules isNotEqualTo []) then {
	{
		private _userConfig = _x getVariable [QGVAR(userConfig), createHashMap];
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
			[_userConfig, objNull] call _seedForUser;
		} else {
			{
				[_userConfig, _x] call _seedForUser;
			} forEach _targets;
		};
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
		private _target = _x;
		if (!isNull _target) then {
			private _data = _target getVariable [QGVAR(data), createHashMap];
			private _users = (_data getOrDefault ["users", []]) select {_x isEqualType createHashMap};
			{
				[_x, _target] call _seedForUser;
			} forEach _users;
		};
	} forEach _targets;
};

if (!is3DEN) then {
	deleteVehicle _logic;
};

true
