#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Sorts scripted custom apps by their configured launcher priority.
 *
 * Arguments:
 * 0: Custom app configs <ARRAY>
 *
 * Return Value:
 * Sorted custom app configs <ARRAY>
 *
 * Example:
 * [_apps] call MMC_fnc_sortCustomApps
 */

params [["_apps", [], [[]]]];

private _rows = [];
{
	private _priority = 100;
	if (_x isEqualType createHashMap) then {
		_priority = _x getOrDefault ["priority", 100];
	};
	if !(_priority isEqualType 0) then {
		_priority = parseNumber str _priority;
	};

	_rows pushBack [_priority, _forEachIndex, _x];
} forEach _apps;

_rows sort true;
_rows apply {_x select 2}
