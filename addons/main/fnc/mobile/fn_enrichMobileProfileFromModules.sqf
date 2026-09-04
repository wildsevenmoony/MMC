#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds synced MMC layout, desktop, file, picture, audio, note, Messenger, and
 * mail module data to a mobile profile hashmap without executing or deleting
 * those synced modules.
 *
 * Arguments:
 * 0: Profile <HASHMAP>
 * 1: Synced objects <ARRAY>
 * 2: Profile module logic <OBJECT, optional>
 *
 * Return Value:
 * Enriched profile <HASHMAP>
 *
 * Example:
 * [_profile, synchronizedObjects _logic] call MMC_fnc_enrichMobileProfileFromModules
 */

params [
	["_profile", createHashMap, [createHashMap]],
	["_objects", [], [[]]],
	["_profileModule", objNull, [objNull]]
];

private _profileOut = +_profile;
private _contentTypes = [
	QGVAR(customLayout),
	QGVAR(modifyDesktop),
	QGVAR(addTextFile),
	QGVAR(addPicture),
	QGVAR(addAudio),
	QGVAR(addCustomApp),
	QGVAR(addNote),
	QGVAR(addMessengerConversation),
	QGVAR(addMail)
];

if (!isNull _profileModule) then {
	private _logics = (allMissionObjects "Logic") + (allMissionObjects "Module_F");
	_logics = _logics arrayIntersect _logics;
	{
		if (typeOf _x in _contentTypes && {_profileModule in (synchronizedObjects _x)}) then {
			_objects pushBackUnique _x;
		};
	} forEach _logics;
};

_objects = _objects select {typeOf _x in _contentTypes};
_objects = _objects arrayIntersect _objects;

["MobileProfile", "Enriching profile from synced content", createHashMapFromArray [
	["profileModule", _profileModule],
	["contentObjects", _objects apply {format ["%1:%2", typeOf _x, _x]}]
]] call FUNC(debugLog);

{
	private _type = typeOf _x;

	switch (_type) do {
		case QGVAR(customLayout): {
			_profileOut set ["layout", [_x] call FUNC(getLayoutFromModule)];
			["MobileProfile", "Enriched layout", createHashMapFromArray [
				["module", _x],
				["preset", (_profileOut getOrDefault ["layout", createHashMap]) getOrDefault ["preset", ""]]
			]] call FUNC(debugLog);
		};
		case QGVAR(modifyDesktop): {
			_profileOut set ["desktopTitle", _x getVariable [QGVAR(desktopTitle), "Welcome"]];
			_profileOut set ["desktopContent", _x getVariable [QGVAR(desktopContent), "Select an app on the left."]];
			_profileOut set ["desktopAlign", _x getVariable [QGVAR(desktopAlign), "left"]];
			_profileOut set ["desktopScript", _x getVariable [QGVAR(desktopScript), ""]];
			["MobileProfile", "Enriched desktop", createHashMapFromArray [
				["module", _x],
				["title", _profileOut getOrDefault ["desktopTitle", ""]],
				["script", _profileOut getOrDefault ["desktopScript", ""]]
			]] call FUNC(debugLog);
		};
		case QGVAR(addTextFile): {
			private _sourceModule = netId _x;
			private _files = +(_profileOut getOrDefault ["files", []]);
			_files = _files select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
			_files pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["name", _x getVariable [QGVAR(fileName), "intel.txt"]],
				["type", "text"],
				["path", _x getVariable [QGVAR(fileName), "intel.txt"]],
				["content", _x getVariable [QGVAR(fileContent), "Mission intel goes here."]],
				["script", [_x getVariable [QGVAR(fileScript), ""]] call CBA_fnc_trim]
			];
			_profileOut set ["files", _files];
			private _lastFile = _files select -1;
			["MobileProfile", "Enriched text file", createHashMapFromArray [
				["module", _x],
				["name", _lastFile getOrDefault ["name", ""]],
				["fileCount", count _files]
			]] call FUNC(debugLog);
		};
		case QGVAR(addPicture): {
			private _sourceModule = netId _x;
			private _name = _x getVariable [QGVAR(fileName), "picture.paa"];
			private _path = _name;
			private _texture = _x getVariable [QGVAR(fileTexture), ""];
			if (_texture isEqualTo "") then {
				_texture = _path;
			};

			private _files = +(_profileOut getOrDefault ["files", []]);
			_files = _files select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
			_files pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["name", _name],
				["type", "picture"],
				["path", _path],
				["content", _x getVariable [QGVAR(fileDescription), ""]],
				["texture", _texture]
			];
			_profileOut set ["files", _files];
			["MobileProfile", "Enriched picture", createHashMapFromArray [
				["module", _x],
				["name", _name],
				["texture", _texture],
				["fileCount", count _files]
			]] call FUNC(debugLog);
		};
		case QGVAR(addAudio): {
			private _sourceModule = netId _x;
			private _name = _x getVariable [QGVAR(fileName), "audio.ogg"];
			private _path = _name;
			private _soundClass = [_x getVariable [QGVAR(fileSoundClass), ""]] call FUNC(normalizeAudioClass);

			private _files = +(_profileOut getOrDefault ["files", []]);
			_files = _files select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
			_files pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["name", _name],
				["type", "audio"],
				["path", _path],
				["content", _x getVariable [QGVAR(fileDescription), ""]],
				["soundClass", _soundClass]
			];
			_profileOut set ["files", _files];
			["MobileProfile", "Enriched audio", createHashMapFromArray [
				["module", _x],
				["name", _name],
				["soundClass", _soundClass],
				["fileCount", count _files]
			]] call FUNC(debugLog);
		};
		case QGVAR(addCustomApp): {
			private _sourceModule = netId _x;
			private _script = [_x getVariable [QGVAR(customAppScript), ""]] call CBA_fnc_trim;
			private _priority = _x getVariable [QGVAR(customAppPriority), 100];
			if !(_priority isEqualType 0) then {
				_priority = parseNumber str _priority;
			};

			if (_script isNotEqualTo "") then {
				private _scripts = +(_profileOut getOrDefault ["appScripts", []]);
				if !(_scripts isEqualType []) then {
					_scripts = [];
				};
				_scripts = _scripts select {
					if (_x isEqualType createHashMap) then {
						_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule
					} else {
						true
					}
				};
				_scripts pushBack createHashMapFromArray [
					["sourceModule", _sourceModule],
					["script", _script],
					["priority", _priority]
				];
				_profileOut set ["appScripts", _scripts];
				["MobileProfile", "Enriched custom app", createHashMapFromArray [
					["module", _x],
					["script", _script],
					["priority", _priority],
					["scriptCount", count _scripts]
				]] call FUNC(debugLog);
			};
		};
		case QGVAR(addNote): {
			private _sourceModule = netId _x;
			private _notes = +(_profileOut getOrDefault ["notes", []]);
			if !(_notes isEqualType []) then {
				_notes = [];
			};
			_notes = _notes select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
			_notes pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["id", format ["%1:note", _sourceModule]],
				["title", _x getVariable [QGVAR(noteTitle), "Personal Note"]],
				["body", _x getVariable [QGVAR(noteBody), ""]]
			];
			_profileOut set ["notes", _notes];
			private _lastNote = _notes select -1;
			["MobileProfile", "Enriched note", createHashMapFromArray [
				["module", _x],
				["title", _lastNote getOrDefault ["title", ""]],
				["noteCount", count _notes]
			]] call FUNC(debugLog);
		};
		case QGVAR(addMessengerConversation): {
			private _sourceModule = netId _x;
			private _messages = +(_profileOut getOrDefault ["messages", []]);
			if !(_messages isEqualType []) then {
				_messages = [];
			};
			_messages = _messages select {!(_x isEqualType createHashMap) || {_x getOrDefault ["sourceModule", ""] isNotEqualTo _sourceModule}};
			_messages pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["direction", _x getVariable [QGVAR(messengerDirection), "received"]],
				["counterpartName", _x getVariable [QGVAR(messengerCounterpartName), "Unknown Contact"]],
				["counterpartEmail", _x getVariable [QGVAR(messengerCounterpartEmail), ""]],
				["counterpartUsername", _x getVariable [QGVAR(messengerCounterpartUsername), ""]],
				["body", _x getVariable [QGVAR(messengerBody), "Message body goes here."]],
				["date", _x getVariable [QGVAR(messengerDate), ""]],
				["time", _x getVariable [QGVAR(messengerTime), ""]],
				["senderRead", _x getVariable [QGVAR(messengerSenderRead), true]],
				["recipientRead", _x getVariable [QGVAR(messengerRecipientRead), false]]
			];
			_profileOut set ["messages", _messages];
			private _lastMessage = _messages select -1;
			["MobileProfile", "Enriched Messenger conversation", createHashMapFromArray [
				["module", _x],
				["direction", _lastMessage getOrDefault ["direction", ""]],
				["counterpartName", _lastMessage getOrDefault ["counterpartName", ""]],
				["messageCount", count _messages]
			]] call FUNC(debugLog);
		};
		case QGVAR(addMail): {
			private _sourceModule = netId _x;
			if (_sourceModule isEqualTo "") then {
				_sourceModule = format ["%1", _x];
			};
			private _mails = +(_profileOut getOrDefault ["mails", []]);
			_mails = _mails select {
				!(_x isEqualType createHashMap)
					|| {
						private _source = _x getOrDefault ["sourceModule", ""];
						_source isNotEqualTo _sourceModule && {_source find format ["%1:", _sourceModule] isNotEqualTo 0}
					}
			};
			_mails pushBack createHashMapFromArray [
				["sourceModule", _sourceModule],
				["sourceRoot", _sourceModule],
				["direction", _x getVariable [QGVAR(mailDirection), "inbox"]],
				["counterpart", _x getVariable [QGVAR(mailCounterpart), _x getVariable [QGVAR(mailFrom), "sender@mmc.local"]]],
				["cc", _x getVariable [QGVAR(mailCc), ""]],
				["subject", _x getVariable [QGVAR(mailSubject), "Mission Update"]],
				["body", _x getVariable [QGVAR(mailBody), "Mail body goes here."]],
				["date", _x getVariable [QGVAR(mailDate), ""]],
				["time", _x getVariable [QGVAR(mailTime), ""]],
				["attachment", _x getVariable [QGVAR(mailAttachment), ""]],
				["attachmentDescription", _x getVariable [QGVAR(mailAttachmentDescription), ""]],
				["recipientRead", _x getVariable [QGVAR(mailRecipientRead), false]],
				["senderRead", _x getVariable [QGVAR(mailSenderRead), true]],
				["ccRead", _x getVariable [QGVAR(mailCcRead), false]]
			];
			_profileOut set ["mails", _mails];
			private _lastMail = _mails select -1;
			["MobileProfile", "Enriched mail", createHashMapFromArray [
				["module", _x],
				["direction", _lastMail getOrDefault ["direction", ""]],
				["counterpart", _lastMail getOrDefault ["counterpart", ""]],
				["subject", _lastMail getOrDefault ["subject", ""]],
				["mailCount", count _mails]
			]] call FUNC(debugLog);
		};
	};
} forEach _objects;

_profileOut
