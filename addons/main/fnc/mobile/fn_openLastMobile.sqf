#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Opens the last used inventory device if the player still carries it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Keybind handled <BOOL>
 */

if (!hasInterface || {!alive player} || {dialog}) exitWith {false};

private _itemClass = missionNamespace getVariable [QGVAR(lastMobileItemClass), ""];
if (_itemClass isEqualTo "") exitWith {
	["Open a carried MMC mobile device first.", 1.5, player, 12] call ace_common_fnc_displayTextStructured;
	true
};

private _devices = call FUNC(getMobileInventoryDevices);
private _index = _devices findIf {(_x getOrDefault ["itemClass", ""]) isEqualTo _itemClass};
if (_index < 0) exitWith {
	["You are no longer carrying your last used MMC device.", 1.5, player, 12] call ace_common_fnc_displayTextStructured;
	true
};

[_devices select _index] call FUNC(openMobile);
true
