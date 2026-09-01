#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Registers or updates a contact rule used by Mail address books and Messenger.
 *
 * Arguments:
 * 0: Rule ID <STRING>
 * 1: Contact rule <HASHMAP>
 *
 * Return Value:
 * Registered <BOOL>
 */

params [
	["_id", "", [""]],
	["_rule", createHashMap, [createHashMap]]
];

_id = toLowerANSI ([_id] call CBA_fnc_trim);
if (_id isEqualTo "" || {count _rule == 0}) exitWith {false};

if !(GVAR(contactRules) isEqualType []) then {
	GVAR(contactRules) = [];
};

_rule set ["id", _id];

private _index = GVAR(contactRules) findIf {
	_x isEqualType createHashMap && {toLowerANSI (_x getOrDefault ["id", ""]) isEqualTo _id}
};
if (_index < 0) then {
	GVAR(contactRules) pushBack _rule;
} else {
	GVAR(contactRules) set [_index, _rule];
};

["Contacts", "Registered contact rule", createHashMapFromArray [
	["id", _id],
	["rules", count GVAR(contactRules)],
	["owners", count (_rule getOrDefault ["owners", []])],
	["contacts", count (_rule getOrDefault ["contacts", []])],
	["addSyncedContacts", _rule getOrDefault ["addSyncedContacts", true]],
	["showSideContacts", _rule getOrDefault ["showSideContacts", false]],
	["showFriendlyContacts", _rule getOrDefault ["showFriendlyContacts", false]]
]] call FUNC(debugLog);

true
