#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Sorts Messenger messages by their configured or saved date and time.
 *
 * Arguments:
 * 0: Messenger messages <ARRAY>
 *
 * Return Value:
 * Chronologically sorted Messenger messages <ARRAY>
 *
 * Example:
 * [_messages] call MMC_fnc_sortMessengerMessages
 *
 * Public: No
 */

params [["_messages", [], [[]]]];

private _messageHashMaps = _messages select {_x isEqualType createHashMap};
private _otherEntries = _messages select {!(_x isEqualType createHashMap)};

private _sortKey = {
	private _date = [_x getOrDefault ["date", ""]] call CBA_fnc_trim;
	private _time = [_x getOrDefault ["time", ""]] call CBA_fnc_trim;
	private _id = _x getOrDefault ["id", _x getOrDefault ["sourceModule", ""]];

	if (_date isEqualTo "") then {
		_date = "0000-00-00";
	};
	if (_time isEqualTo "") then {
		_time = "00:00";
	};
	if !(_id isEqualType "") then {
		_id = str _id;
	};

	format ["%1 %2 %3", _date, _time, _id]
};

private _sorted = [_messageHashMaps, [], _sortKey, "ASCEND"] call BIS_fnc_sortBy;
_sorted append _otherEntries;

_sorted
