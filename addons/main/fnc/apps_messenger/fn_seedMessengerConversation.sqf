#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a pre-authored Messenger message to the shared message store.
 *
 * Arguments:
 * 0: Target identity the message is authored relative to <HASHMAP>
 * 1: Counterpart identity <HASHMAP>
 * 2: Direction relative to target identity, "received" or "sent" <STRING>
 * 3: Message body <STRING>
 * 4: Date, YYYY-MM-DD. Empty string uses current date <STRING>
 * 5: Time, HH:MM. Empty string uses current time <STRING>
 * 6: Unique source id used to replace previous seeded copies <STRING>
 * 7: Sender has already read the message <BOOL>
 * 8: Recipient has already read the message <BOOL>
 *
 * Return Value:
 * Message was added <BOOL>
 *
 * Example:
 * [_target, _contact, "received", "Status?", "", "", "module:1", true, false] call MMC_fnc_seedMessengerConversation
 *
 * Public: No
 */

params [
	["_targetIdentity", createHashMap, [createHashMap]],
	["_counterpartIdentity", createHashMap, [createHashMap]],
	["_direction", "received", [""]],
	["_body", "", [""]],
	["_date", "", [""]],
	["_time", "", [""]],
	["_sourceId", "", [""]],
	["_senderRead", true, [true]],
	["_recipientRead", false, [false]]
];

if (!isServer) exitWith {
	_this remoteExecCall [QFUNC(seedMessengerConversation), 2];
	true
};

_body = [_body] call CBA_fnc_trim;
if (_body isEqualTo "" || {count _targetIdentity == 0}) exitWith {false};

_direction = toLowerANSI ([_direction] call CBA_fnc_trim);
if !(_direction in ["received", "sent"]) then {
	_direction = "received";
};

private _fallbackDateTime = call FUNC(formatMailDate);
_fallbackDateTime params ["_fallbackDate", "_fallbackTime"];

private _dateParts = (_date splitString "-") apply {parseNumber _x};
if ((count _dateParts) isNotEqualTo 3) then {
	_date = _fallbackDate;
};

private _timeParts = (_time splitString ":") apply {parseNumber _x};
if ((count _timeParts) < 2) then {
	_time = _fallbackTime;
};

private _identityString = {
	params ["_identity", "_key", ["_fallback", ""]];

	private _value = _identity getOrDefault [_key, _fallback];
	if !(_value isEqualType "") then {
		_value = str _value;
	};

	[_value] call CBA_fnc_trim
};

private _buildVirtualId = {
	params ["_prefix", "_identity"];

	private _seed = "";
	{
		private _value = [_identity, _x, ""] call _identityString;
		if (_value isNotEqualTo "" && {_seed isEqualTo ""}) then {
			_seed = _value;
		};
	} forEach ["email", "username", "name"];

	if (_seed isEqualTo "") then {
		_seed = str diag_tickTime;
	};

	private _safeSeed = toLowerANSI _seed;
	_safeSeed = (_safeSeed splitString " @.:/\'""[]{}()<>|,;") joinString "_";
	format ["%1:%2", _prefix, _safeSeed]
};

private _normaliseIdentity = {
	params ["_identity", "_prefix"];

	private _id = [_identity, "id", ""] call _identityString;
	private _name = [_identity, "name", ""] call _identityString;
	private _email = toLowerANSI ([_identity, "email", ""] call _identityString);
	private _username = [_identity, "username", ""] call _identityString;
	private _side = [_identity, "side", ""] call _identityString;

	if (_id isEqualTo "") then {
		_id = [_prefix, _identity] call _buildVirtualId;
	};
	if (_name isEqualTo "") then {
		_name = _username;
	};
	if (_name isEqualTo "") then {
		_name = _email;
	};
	if (_name isEqualTo "") then {
		_name = "Unknown";
	};

	createHashMapFromArray [
		["id", _id],
		["name", _name],
		["email", _email],
		["username", _username],
		["side", _side]
	]
};

private _target = [_targetIdentity, "target"] call _normaliseIdentity;
private _counterpart = [_counterpartIdentity, "contact"] call _normaliseIdentity;

private _from = _counterpart;
private _to = _target;
if (_direction isEqualTo "sent") then {
	_from = _target;
	_to = _counterpart;
};

private _readBy = [];
private _addReadIdentity = {
	params ["_identity"];

	private _id = [_identity, "id", ""] call _identityString;
	private _email = toLowerANSI ([_identity, "email", ""] call _identityString);
	private _username = toLowerANSI ([_identity, "username", ""] call _identityString);

	if (_id isNotEqualTo "") then {_readBy pushBackUnique _id};
	if (_email isNotEqualTo "") then {_readBy pushBackUnique _email};
	if (_username isNotEqualTo "") then {_readBy pushBackUnique _username};
};

if (_senderRead) then {
	[_from] call _addReadIdentity;
};
if (_recipientRead) then {
	[_to] call _addReadIdentity;
};

private _messageIdSeed = _sourceId;
if (_messageIdSeed isEqualTo "") then {
	_messageIdSeed = format ["seed:%1:%2:%3", [_from, "id", ""] call _identityString, [_to, "id", ""] call _identityString, diag_tickTime];
};

private _message = createHashMapFromArray [
	["id", _messageIdSeed],
	["sourceModule", _sourceId],
	["from", [_from, "id", ""] call _identityString],
	["fromName", [_from, "name", "Unknown"] call _identityString],
	["fromEmail", toLowerANSI ([_from, "email", ""] call _identityString)],
	["fromUsername", [_from, "username", ""] call _identityString],
	["to", [_to, "id", ""] call _identityString],
	["toName", [_to, "name", "Unknown"] call _identityString],
	["toEmail", toLowerANSI ([_to, "email", ""] call _identityString)],
	["toUsername", [_to, "username", ""] call _identityString],
	["body", _body],
	["date", _date],
	["time", _time],
	["readBy", _readBy]
];

if !(GVAR(messengerMessages) isEqualType []) then {
	GVAR(messengerMessages) = [];
};

private _messages = +GVAR(messengerMessages);
if (_sourceId isNotEqualTo "") then {
	_messages = _messages select {
		!(_x isEqualType createHashMap) || {
			(_x getOrDefault ["sourceModule", ""]) isNotEqualTo _sourceId
		}
	};
};

_messages pushBack _message;
_messages = [_messages] call FUNC(sortMessengerMessages);
GVAR(messengerMessages) = _messages;
missionNamespace setVariable [QGVAR(messengerMessages), _messages, true];

[_messages] remoteExecCall [QFUNC(syncMessengerMessagesLocal), 0];

[
	"Seeded Messenger conversation from %1 to %2 (source %3)",
	[_from, "name", "Unknown"] call _identityString,
	[_to, "name", "Unknown"] call _identityString,
	_sourceId
] call FUNC(debugLog);

true
