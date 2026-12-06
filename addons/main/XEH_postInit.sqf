#include "script_component.hpp"

/*
 * Author: Moony
 * Registers local controls and replays ACE interactions on clients/JIP.
 */

if (!hasInterface) exitWith {};

[] call FUNC(addZeusActions);
[] call FUNC(addMobileActions);

[
	"Moony's Magnificent Computers",
	QGVAR(openLastMobile),
	["Open Last Mobile Device", "Reopen the last MMC phone or tablet you used from your inventory."],
	{call FUNC(openLastMobile)}
] call CBA_fnc_addKeybind;

[] spawn {
	waitUntil {!isNull player};

	while {true} do {
		call FUNC(ensureUniqueMobileDevicesLocal);
		uiSleep 2;
	};
};

[] spawn {
	waitUntil {
		!isNull player
	};

	for "_i" from 0 to 20 do {
		{
			if (_x getVariable [QGVAR(isComputer), false]) then {
				[_x] call FUNC(addActions);
			};
		} forEach (allMissionObjects "All");

		uiSleep 1;
	};
};
