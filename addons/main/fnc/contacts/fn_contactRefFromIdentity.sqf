#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Builds a contact matching reference from a live Messenger identity.
 *
 * Arguments:
 * 0: Messenger identity <HASHMAP>
 *
 * Return Value:
 * Contact reference <HASHMAP>
 */

params [["_identity", createHashMap, [createHashMap]]];

private _ref = createHashMapFromArray [
	["emails", []],
	["usernames", []],
	["messengerIds", []],
	["profileIds", []],
	["unitNetIds", []],
	["unitVars", []],
	["objectNetIds", []],
	["objectVars", []],
	["deviceIds", []]
];

private _push = {
	params [["_key", "", [""]], ["_value", []]];

	private _values = if (_value isEqualType []) then {_value} else {[_value]};
	private _list = _ref getOrDefault [_key, []];
	{
		private _entry = if (_x isEqualType "") then {[_x] call CBA_fnc_trim} else {str _x};
		_entry = toLowerANSI _entry;
		if (_entry isNotEqualTo "" && {!(_entry in _list)}) then {
			_list pushBack _entry;
		};
	} forEach _values;
	_ref set [_key, _list];
};

["emails", _identity getOrDefault ["email", ""]] call _push;
["usernames", _identity getOrDefault ["username", ""]] call _push;
["messengerIds", _identity getOrDefault ["id", ""]] call _push;
["profileIds", _identity getOrDefault ["profileIds", []]] call _push;
["unitNetIds", _identity getOrDefault ["unitNetIds", []]] call _push;
["unitVars", _identity getOrDefault ["unitVars", []]] call _push;
["deviceIds", _identity getOrDefault ["deviceIds", []]] call _push;

private _user = _identity getOrDefault ["user", createHashMap];
if (_user isEqualType createHashMap && {count _user > 0}) then {
	["emails", _user getOrDefault ["emailAliases", []]] call _push;
	["profileIds", _user getOrDefault ["mobileProfileIds", _user getOrDefault ["profileIds", []]]] call _push;
	["unitNetIds", _user getOrDefault ["unitNetIds", []]] call _push;
	["unitVars", _user getOrDefault ["unitVars", []]] call _push;
	["deviceIds", _user getOrDefault ["deviceIds", []]] call _push;
};

private _object = _identity getOrDefault ["object", objNull];
if (!isNull _object) then {
	private _objectNetId = netId _object;
	if (_objectNetId isNotEqualTo "") then {
		["objectNetIds", _objectNetId] call _push;
	};
	private _objectVar = vehicleVarName _object;
	if (_objectVar isNotEqualTo "") then {
		["objectVars", _objectVar] call _push;
	};
};

_ref
