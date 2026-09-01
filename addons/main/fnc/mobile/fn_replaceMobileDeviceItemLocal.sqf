#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Replaces one local prototype MMC mobile inventory item with a prepared unique item.
 *
 * Arguments:
 * 0: Unit receiving the item <OBJECT>
 * 1: Prototype/base mobile item class to remove <STRING>
 * 2: Unique mobile item class to add <STRING>
 *
 * Return Value:
 * Replacement applied or queued <BOOL>
 */

params [
	["_unit", objNull, [objNull]],
	["_baseClass", "", [""]],
	["_uniqueClass", "", [""]]
];

if (isNull _unit || {_uniqueClass isEqualTo ""}) exitWith {false};
if (!local _unit) exitWith {
	[_unit, _baseClass, _uniqueClass] remoteExecCall [QFUNC(replaceMobileDeviceItemLocal), _unit];
	true
};

private _inventoryBefore = (items _unit) + (assignedItems _unit);
private _assigned = false;
private _removedBase = false;

if (_baseClass isNotEqualTo "" && {_baseClass in (assignedItems _unit)}) then {
	_unit unlinkItem _baseClass;
	_assigned = true;
	_removedBase = true;
} else {
	if (_baseClass isNotEqualTo "" && {_baseClass in (items _unit)}) then {
		_unit removeItem _baseClass;
		_removedBase = true;
	};
};

if !(_uniqueClass in ((items _unit) + (assignedItems _unit))) then {
	if (_assigned) then {
		_unit linkItem _uniqueClass;
	} else {
		_unit addItem _uniqueClass;
	};
};

["Mobile", "Replaced mobile inventory device", createHashMapFromArray [
	["unit", format ["%1:%2", name _unit, typeOf _unit]],
	["baseClass", _baseClass],
	["uniqueClass", _uniqueClass],
	["removedBase", _removedBase],
	["local", local _unit],
	["inventoryBefore", _inventoryBefore],
	["inventoryAfter", (items _unit) + (assignedItems _unit)]
]] call FUNC(debugLog);

true
