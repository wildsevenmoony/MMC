#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a file to a mission-defined user account on a computer.
 *
 * Arguments:
 * 0: Computer/device object <OBJECT>
 * 1: Username <STRING>
 * 2: File name <STRING>
 * 3: File content or description <STRING>
 * 4: File type, usually "text", "picture", or "audio" <STRING>
 * 5: Display path/legacy identifier <STRING>
 * 6: Picture texture path <STRING>
 * 7: Audio CfgSFX/CfgSounds/CfgVehicles classname <STRING>
 * 8: Optional text-file building block script path <STRING>
 *
 * Return Value:
 * Added <BOOL>
 */

params [
	["_object", objNull, [objNull]],
	["_username", "", [""]],
	["_name", "new_file.txt", [""]],
	["_content", "", [""]],
	["_type", "text", [""]],
	["_path", "", [""]],
	["_texture", "", [""]],
	["_soundClass", "", [""]],
	["_script", "", [""]]
];

if (isNull _object || {_username isEqualTo ""}) exitWith {false};

private _data = _object getVariable [QGVAR(data), [createHashMap] call FUNC(createDefaultData)];
private _users = _data getOrDefault ["users", []];
private _lookup = toLowerANSI _username;
private _index = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo _lookup};
if (_index < 0) exitWith {
	["Files", "Add file failed because user was not found", createHashMapFromArray [
		["object", _object],
		["username", _username],
		["name", _name],
		["type", _type],
		["knownUsers", _users apply {_x getOrDefault ["username", ""]}]
	]] call FUNC(debugLog);
	false
};

private _user = _users select _index;
private _files = _user getOrDefault ["files", []];
_files pushBack (createHashMapFromArray [
	["name", _name],
	["type", _type],
	["path", _path],
	["content", _content],
	["texture", _texture],
	["soundClass", _soundClass],
	["script", _script]
]);
_user set ["files", _files];
_users set [_index, _user];
_data set ["users", _users];
_object setVariable [QGVAR(data), _data, true];
["Files", "Added file to user", createHashMapFromArray [
	["object", _object],
	["username", _username],
	["name", _name],
	["type", _type],
	["path", _path],
	["soundClass", _soundClass],
	["script", _script],
	["fileCount", count _files]
]] call FUNC(debugLog);
true
