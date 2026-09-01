#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Checks whether a live Messenger identity matches a stored contact reference.
 *
 * Arguments:
 * 0: Messenger identity <HASHMAP>
 * 1: Contact reference <HASHMAP>
 *
 * Return Value:
 * Matches <BOOL>
 */

params [
	["_identity", createHashMap, [createHashMap]],
	["_ref", createHashMap, [createHashMap]]
];

if (count _identity == 0 || {count _ref == 0}) exitWith {false};

private _identityRef = [_identity] call FUNC(contactRefFromIdentity);
private _matched = false;
{
	private _identityValues = _identityRef getOrDefault [_x, []];
	private _refValues = _ref getOrDefault [_x, []];
	if (_identityValues isNotEqualTo [] && {_refValues isNotEqualTo []}) then {
		if ((_identityValues findIf {_x in _refValues}) >= 0) exitWith {
			_matched = true;
		};
	};
	if (_matched) exitWith {};
} forEach [
	"messengerIds",
	"emails",
	"usernames",
	"profileIds",
	"unitNetIds",
	"unitVars",
	"objectNetIds",
	"objectVars",
	"deviceIds"
];

_matched
