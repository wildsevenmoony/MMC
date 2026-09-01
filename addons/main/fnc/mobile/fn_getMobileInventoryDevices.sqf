#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Builds a list of MMC mobile devices currently available from the local player's inventory.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Available device records <ARRAY>
 */

if (!hasInterface || {isNull player}) exitWith {[]};

private _inventory = (items player) + (assignedItems player);
private _records = player getVariable [QGVAR(carriedMobileDevices), []];
if !(_records isEqualType []) then {
	_records = [];
};

private _available = [];
private _usedCounts = createHashMap;
private _keptRecords = [];
private _getOwnerName = {
	params [
		["_itemClass", "", [""]],
		["_source", "personal", [""]],
		["_type", createHashMap, [createHashMap]]
	];

	private _ownerName = "";
	private _publicDevices = missionNamespace getVariable [QGVAR(mobileDeviceObjects), []];
	private _index = _publicDevices findIf {
		!isNull _x
		&& {
			(_x getVariable [QGVAR(mobileItemClass), ""]) isEqualTo _itemClass
			|| {(_x getVariable [QGVAR(mobileDeviceKey), ""]) isEqualTo _itemClass}
		}
	};
	if (_index >= 0) then {
		private _device = _publicDevices select _index;
		_ownerName = [_device getVariable [QGVAR(mobileOwnerName), ""]] call CBA_fnc_trim;
		if (_ownerName isEqualTo "") then {
			private _data = _device getVariable [QGVAR(data), createHashMap];
			_ownerName = [_data getOrDefault ["mobileOwnerName", ""]] call CBA_fnc_trim;
		};
		if (_ownerName isEqualTo "") then {
			private _data = _device getVariable [QGVAR(data), createHashMap];
			private _autoUser = _data getOrDefault ["autoLoginUsername", ""];
			private _users = _data getOrDefault ["users", []];
			private _userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _autoUser};
			if (_userIndex >= 0) then {
				private _user = _users select _userIndex;
				_ownerName = [_user getOrDefault ["displayName", _user getOrDefault ["messengerName", _autoUser]]] call CBA_fnc_trim;
			};
		};
	};

	if (_ownerName isEqualTo "" && {_source isEqualTo "personal" && {!(_type getOrDefault ["unique", false])}}) then {
		_ownerName = name player;
	};

	_ownerName
};

{
	if (_x isEqualType createHashMap) then {
		private _itemClass = _x getOrDefault ["itemClass", ""];
		private _type = [_itemClass] call FUNC(getMobileDeviceType);
		if (count _type > 0) then {
			private _ownedCount = {_x isEqualTo _itemClass} count _inventory;
			private _usedCount = _usedCounts getOrDefault [_itemClass, 0];
			if (_usedCount < _ownedCount) then {
				private _record = +_x;
				private _source = _record getOrDefault ["source", "picked"];
				private _ownerName = [_record getOrDefault ["ownerName", ""]] call CBA_fnc_trim;
				if (_ownerName isEqualTo "") then {
					_ownerName = [_itemClass, _source, _type] call _getOwnerName;
				};
				_record set ["type", _type];
				_record set ["source", _source];
				_record set ["label", _record getOrDefault ["label", _type getOrDefault ["label", _itemClass]]];
				_record set ["ownerName", _ownerName];
				_record set ["orientation", _record getOrDefault ["orientation", _type getOrDefault ["orientation", "horizontal"]]];
				_record set ["icon", _record getOrDefault ["icon", _type getOrDefault ["icon", ""]]];
				_available pushBack _record;
				_keptRecords pushBack _x;
				_usedCounts set [_itemClass, _usedCount + 1];
			};
		};
	};
} forEach _records;

if (_keptRecords isNotEqualTo _records) then {
	player setVariable [QGVAR(carriedMobileDevices), _keptRecords, true];
};

{
	private _itemClass = _x;
	private _usedCount = _usedCounts getOrDefault [_itemClass, 0];
	if (_usedCount > 0) then {
		_usedCounts set [_itemClass, _usedCount - 1];
	} else {
		private _type = [_itemClass] call FUNC(getMobileDeviceType);
		if (count _type > 0) then {
			private _isUnique = _type getOrDefault ["unique", false];
			private _baseLabel = _type getOrDefault ["label", _itemClass];
			private _label = if (_isUnique) then {
				getText (configFile >> "CfgWeapons" >> _itemClass >> "displayName")
			} else {
				_baseLabel
			};
			if (_label isEqualTo "") then {
				_label = _baseLabel;
			};
			private _key = ["personal", _itemClass] select _isUnique;
			private _ownerName = [_itemClass, "personal", _type] call _getOwnerName;
			_available pushBack createHashMapFromArray [
				["id", [_type getOrDefault ["id", _itemClass], _itemClass] select _isUnique],
				["key", _key],
				["itemClass", _itemClass],
				["baseItemClass", _type getOrDefault ["baseItemClass", _itemClass]],
				["label", _label],
				["ownerName", _ownerName],
				["orientation", _type getOrDefault ["orientation", "horizontal"]],
				["icon", _type getOrDefault ["icon", ""]],
				["source", "personal"],
				["type", _type]
			];
		};
	};
} forEach _inventory;

["Mobile", "Built mobile inventory device list", createHashMapFromArray [
	["inventory", _inventory],
	["carriedRecords", _records apply {
		if (_x isEqualType createHashMap) then {
			createHashMapFromArray [
				["itemClass", _x getOrDefault ["itemClass", ""]],
				["key", _x getOrDefault ["key", ""]],
				["source", _x getOrDefault ["source", ""]]
			]
		} else {
			str _x
		}
	}],
	["available", _available apply {
		createHashMapFromArray [
			["itemClass", _x getOrDefault ["itemClass", ""]],
			["baseItemClass", _x getOrDefault ["baseItemClass", ""]],
			["key", _x getOrDefault ["key", ""]],
			["source", _x getOrDefault ["source", ""]],
			["label", _x getOrDefault ["label", ""]],
			["ownerName", _x getOrDefault ["ownerName", ""]]
		]
	}]
]] call FUNC(debugLog);

_available
