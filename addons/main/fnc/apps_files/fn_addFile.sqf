#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a file to a computer's global file list.
 *
 * Arguments:
 * 0: Computer/device object <OBJECT>
 * 1: File name <STRING>
 * 2: File content or description <STRING>
 * 3: File type, usually "text", "picture", or "audio" <STRING>
 * 4: Display path/legacy identifier <STRING>
 * 5: Picture texture path <STRING>
 * 6: Audio CfgSFX/CfgSounds/CfgVehicles classname <STRING>
 * 7: Optional text-file building block script path <STRING>
 *
 * Return Value:
 * Added <BOOL>
 */

params [
	["_object", objNull, [objNull]],
	["_name", "new_file.txt", [""]],
	["_content", "", [""]],
	["_type", "text", [""]],
	["_path", "", [""]],
	["_texture", "", [""]],
	["_soundClass", "", [""]],
	["_script", "", [""]]
];

if (isNull _object) exitWith {false};

private _data = _object getVariable [QGVAR(data), [createHashMap] call FUNC(createDefaultData)];
private _files = _data getOrDefault ["files", []];
_files pushBack (createHashMapFromArray [
	["name", _name],
	["type", _type],
	["path", _path],
	["content", _content],
	["texture", _texture],
	["soundClass", _soundClass],
	["script", _script]
]);
_data set ["files", _files];
_object setVariable [QGVAR(data), _data, true];
true
