#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Applies persistent server-side state after an MMC hacking attempt fails.
 *
 * Arguments:
 * 0: Hacked computer or mobile device object <OBJECT>
 * 1: Hacking mode, "mobile" or "account" <STRING>
 * 2: Target username for account hacking <STRING>
 * 3: Hacker unit <OBJECT>
 *
 * Return Value:
 * Failure handled <BOOL>
 */

params [
	["_computer", objNull, [objNull]],
	["_mode", "mobile", [""]],
	["_username", "", [""]],
	["_hacker", objNull, [objNull]]
];

if (!isServer || {isNull _computer}) exitWith {false};

private _duration = round (missionNamespace getVariable [QGVAR(hackingLockoutDuration), 300]) max 0;
private _unlockTime = if (_duration > 0) then {serverTime + _duration} else {0};
private _data = _computer getVariable [QGVAR(data), createHashMap];
private _users = _data getOrDefault ["users", []];
private _failedUser = createHashMap;
private _userIndex = -1;

if (_mode isEqualTo "mobile" && {_username isEqualTo ""}) then {
	_username = _data getOrDefault ["autoLoginUsername", ""];
	if (_username isEqualTo "" && {_users isNotEqualTo []}) then {
		private _firstUser = _users select 0;
		if (_firstUser isEqualType createHashMap) then {
			_username = _firstUser getOrDefault ["username", ""];
		};
	};
};

if (_username isNotEqualTo "") then {
	private _lookup = toLowerANSI _username;
	_userIndex = _users findIf {
		_x isEqualType createHashMap
		&& {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo _lookup}
	};
	if (_userIndex >= 0) then {
		_failedUser = _users select _userIndex;
	};
};

if (_mode isEqualTo "mobile") then {
	if (_duration > 0) then {
		_data set ["hackLockoutUntil", _unlockTime];
		_computer setVariable [QGVAR(hackLockoutUntil), _unlockTime, true];
	} else {
		_data deleteAt "hackLockoutUntil";
		_computer setVariable [QGVAR(hackLockoutUntil), 0, true];
	};
} else {
	if (_userIndex >= 0) then {
		if (_duration > 0) then {
			_failedUser set ["hackLockoutUntil", _unlockTime];
		} else {
			_failedUser deleteAt "hackLockoutUntil";
		};
		_users set [_userIndex, _failedUser];
		_data set ["users", _users];

		private _activeUser = _computer getVariable [QGVAR(activeUser), createHashMap];
		if (
			_activeUser isEqualType createHashMap
			&& {toLowerANSI (_activeUser getOrDefault ["username", ""]) isEqualTo toLowerANSI _username}
		) then {
			_computer setVariable [QGVAR(activeUser), _failedUser, true];
		};
	};
};

_computer setVariable [QGVAR(data), _data, true];

private _codes = [];
private _pushCode = {
	params [["_source", "", [""]], ["_codeText", "", [""]]];

	_codeText = [_codeText] call CBA_fnc_trim;
	if (_codeText isNotEqualTo "" && {(_codes findIf {(_x select 1) isEqualTo _codeText}) < 0}) then {
		_codes pushBack [_source, _codeText];
	};
};

["object", _computer getVariable [QGVAR(hackFailureCode), _data getOrDefault ["hackFailureCode", ""]]] call _pushCode;
if (count _failedUser > 0) then {
	["user", _failedUser getOrDefault ["hackFailureCode", ""]] call _pushCode;
};

{
	_x params ["_source", "_codeText"];

	try {
		private _code = compile _codeText;
		[_computer, _hacker, _mode, _username, _failedUser, _unlockTime, _duration, _source] call _code;
		["Hacking", "Executed hack failure code", createHashMapFromArray [
			["source", _source],
			["mode", _mode],
			["username", _username],
			["target", _computer],
			["hacker", _hacker],
			["lockoutDuration", _duration]
		]] call FUNC(debugLog);
	} catch {
		diag_log format ["[MMC] Hack failure code error on %1 (%2): %3", _computer, _source, _exception];
	};
} forEach _codes;

["Hacking", "Failed hack handled on server", createHashMapFromArray [
	["mode", _mode],
	["username", _username],
	["target", _computer],
	["hacker", _hacker],
	["lockoutDuration", _duration],
	["unlockTime", _unlockTime],
	["failureCodeCount", count _codes]
]] call FUNC(debugLog);

true
