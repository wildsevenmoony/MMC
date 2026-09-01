#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Reads the current lockout state for a mobile device hack or desktop account hack.
 *
 * Arguments:
 * 0: Computer or mobile device object <OBJECT>
 * 1: Hacking mode, "mobile" or "account" <STRING>
 * 2: Target user or username for account hacking <HASHMAP or STRING, default: createHashMap>
 *
 * Return Value:
 * Lockout data as [is locked, unlock time, seconds left] <ARRAY>
 */

params [
	["_computer", objNull, [objNull]],
	["_mode", "mobile", [""]],
	["_target", createHashMap, [createHashMap, ""]]
];

if (isNull _computer) exitWith {[false, 0, 0]};

private _data = _computer getVariable [QGVAR(data), createHashMap];
private _unlockTime = 0;

if (_mode isEqualTo "mobile") then {
	_unlockTime = (_computer getVariable [QGVAR(hackLockoutUntil), 0]) max (_data getOrDefault ["hackLockoutUntil", 0]);
} else {
	private _username = if (_target isEqualType createHashMap) then {
		_target getOrDefault ["username", ""]
	} else {
		_target
	};
	private _targetUnlock = if (_target isEqualType createHashMap) then {
		_target getOrDefault ["hackLockoutUntil", 0]
	} else {
		0
	};

	_unlockTime = _targetUnlock;
	if (_username isNotEqualTo "") then {
		private _lookup = toLowerANSI _username;
		private _users = _data getOrDefault ["users", []];
		private _userIndex = _users findIf {
			_x isEqualType createHashMap
			&& {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo _lookup}
		};
		if (_userIndex >= 0) then {
			_unlockTime = _unlockTime max ((_users select _userIndex) getOrDefault ["hackLockoutUntil", 0]);
		};
	};
};

if !(_unlockTime isEqualType 0) then {
	_unlockTime = parseNumber str _unlockTime;
};

private _remaining = ceil ((_unlockTime - serverTime) max 0);
[_remaining > 0, _unlockTime, _remaining]
