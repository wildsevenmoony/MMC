/*
 * MMC Scripted Text File Example
 *
 * Put this path into the "Building Block Script" field of an MMC: Add Text File module.
 * The normal File Content field remains a fallback if this script is missing.
 */

params [
	["_computer", objNull, [objNull]],
	["_activeUser", createHashMap, [createHashMap]],
	["_app", createHashMap, [createHashMap]],
	["_display", displayNull, [displayNull]],
	["_file", createHashMap, [createHashMap]]
];

private _userName = _activeUser getOrDefault ["username", "unknown"];
private _fileName = _file getOrDefault ["name", "scripted.txt"];

[
	format [
		"<t size='1.35'>%1</t><br/><t color='#9fb6d8'>Rendered with MMC building blocks for %2.</t>",
		_fileName,
		_userName
	]
] call MMC_fnc_addAppStructuredText;

[] call MMC_fnc_addAppLine;
[0.012] call MMC_fnc_addAppSpacer;

[
	[
		"<t size='1.08'>Intel Panel</t><br/>This box is created by the text file script.",
		{["#6ea8ff", 0.002] call MMC_fnc_addAppLine},
		{"<t color='#d9ecff'>You can use the same controls here as on desktops and custom apps.</t>"}
	],
	"",
	"",
	0.44,
	0.15
] call MMC_fnc_addAppBox;

["integrity", "File Integrity", 0.82, 0.024, -1, "#4bc06f", "82% / verified"] call MMC_fnc_addAppProgressBar;

[
	"Mark reviewed",
	{
		params ["_computer", "_activeUser", "_app", "_display"];
		(_app getOrDefault ["file", createHashMap]) set ["reviewed", true];
		hint "File marked as reviewed.";
	},
	"Marks this scripted text file as reviewed for the current session."
] call MMC_fnc_addAppButton;
