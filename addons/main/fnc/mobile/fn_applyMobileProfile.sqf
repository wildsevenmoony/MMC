#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Applies server-side data from a mobile profile to a personal mobile computer.
 *
 * Arguments:
 * 0: Mobile computer object <OBJECT>
 * 1: Player <OBJECT>
 * 2: Mobile profile <HASHMAP>
 * 3: Username <STRING>
 * 4: Apply seeded content <BOOL, default: true>
 *
 * Return Value:
 * Applied <BOOL>
 */

params [
	["_device", objNull, [objNull]],
	["_player", objNull, [objNull]],
	["_profile", createHashMap, [createHashMap]],
	["_username", "", [""]],
	["_applySeedContent", true, [false]]
];

if (isNull _device || {_username isEqualTo ""}) exitWith {false};

private _data = _device getVariable [QGVAR(data), [createHashMap] call FUNC(createDefaultData)];
private _users = _data getOrDefault ["users", []];
private _userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
if (_userIndex < 0) exitWith {
	["MobileProfile", "Apply profile failed because user was not found on device", createHashMapFromArray [
		["device", _device],
		["username", _username],
		["profileId", _profile getOrDefault ["id", ""]],
		["deviceUsers", _users apply {_x getOrDefault ["username", ""]}]
	]] call FUNC(debugLog);
	false
};

private _user = _users select _userIndex;
private _email = _user getOrDefault ["email", ""];
private _profileEmail = [_profile getOrDefault ["primaryEmail", _profile getOrDefault ["email", ""]]] call CBA_fnc_trim;
if (_profileEmail isNotEqualTo "") then {
	_email = _profileEmail;
} else {
	private _emailDomain = [_profile getOrDefault ["emailDomain", ""]] call CBA_fnc_trim;
	if (_emailDomain isNotEqualTo "" && {!isNull _player}) then {
		if ((_emailDomain select [0, 1]) isEqualTo "@") then {
			_emailDomain = _emailDomain select [1];
		};
		private _localPart = toLowerANSI (name _player);
		private _allowed = toArray "abcdefghijklmnopqrstuvwxyz0123456789._-";
		private _chars = [];
		{
			private _char = toLowerANSI toString [_x];
			if ((toArray _char) param [0, -1] in _allowed) then {
				_chars pushBack _char;
			} else {
				if (_chars isEqualTo [] || {_chars select -1 isNotEqualTo "."}) then {
					_chars pushBack ".";
				};
			};
		} forEach toArray _localPart;
		_localPart = _chars joinString "";
		while {_localPart isNotEqualTo "" && {(_localPart select [0, 1]) isEqualTo "."}} do {
			_localPart = _localPart select [1];
		};
		while {_localPart isNotEqualTo "" && {(_localPart select [((count _localPart) - 1), 1]) isEqualTo "."}} do {
			_localPart = _localPart select [0, (count _localPart) - 1];
		};
		if (_localPart isEqualTo "") then {
			_localPart = _username;
		};
		_email = format ["%1@%2", _localPart, _emailDomain];
	};
};
private _theme = _profile getOrDefault ["theme", _user getOrDefault ["theme", "default"]];
private _layout = _profile getOrDefault ["layout", _user getOrDefault ["customLayout", createHashMap]];
if !(_layout isEqualType createHashMap) then {
	_layout = createHashMap;
};
private _disabledApps = if ("disabledApps" in keys _profile) then {
	[_profile getOrDefault ["disabledApps", []]] call FUNC(normalizeStandardAppIds)
} else {
	_user getOrDefault ["disabledApps", []]
};
private _hackFailureCode = [_profile getOrDefault ["hackFailureCode", ""]] call CBA_fnc_trim;
if (_device getVariable [QGVAR(isMobileComputer), false]) then {
	_data set ["disabledApps", []];
	_device setVariable [QGVAR(data), _data, true];
};

["MobileProfile", "Applying mobile profile to server-side device user", createHashMapFromArray [
	["device", _device],
	["username", _username],
	["profileId", _profile getOrDefault ["id", ""]],
	["email", _email],
	["theme", _theme],
	["hasLayout", count _layout > 0],
	["disabledApps", _disabledApps],
	["hasHackFailureCode", _hackFailureCode isNotEqualTo ""],
	["applySeedContent", _applySeedContent],
	["profileFiles", count (_profile getOrDefault ["files", []])],
	["profileMails", count (_profile getOrDefault ["mails", _profile getOrDefault ["mail", []]])],
	["profileNotes", count (_profile getOrDefault ["notes", []])],
	["profileMessages", count (_profile getOrDefault ["messages", _profile getOrDefault ["messengerMessages", []]])]
]] call FUNC(debugLog);

private _profileUserMetadata = createHashMap;
if (_hackFailureCode isNotEqualTo "") then {
	_profileUserMetadata set ["hackFailureCode", _hackFailureCode];
};

private _addUserResult = [_device, _username, _user getOrDefault ["password", ""], _email, _theme, _layout, "direct", _disabledApps, _profileUserMetadata] call FUNC(addUser);
if (!_addUserResult) exitWith {
	["MobileProfile", "Apply profile failed because addUser rejected the user", createHashMapFromArray [
		["device", _device],
		["username", _username],
		["profileId", _profile getOrDefault ["id", ""]],
		["email", _email],
		["loginRequired", _data getOrDefault ["loginRequired", true]],
		["autoLoginUsername", _data getOrDefault ["autoLoginUsername", ""]]
	]] call FUNC(debugLog);
	false
};

_data = _device getVariable [QGVAR(data), _data];
_users = _data getOrDefault ["users", []];
_userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
if (_userIndex >= 0) then {
	private _currentUser = _users select _userIndex;
	private _sideText = _profile getOrDefault ["messengerSide", _profile getOrDefault ["side", ""]];
	if (_sideText isEqualTo "" && {!isNull _player}) then {
		_sideText = str (side group _player);
	};
	private _displayName = _profile getOrDefault ["messengerName", _profile getOrDefault ["displayName", ""]];
	if (_displayName isEqualTo "" && {!isNull _player}) then {
		_displayName = name _player;
	};
	if (_displayName isEqualTo "") then {
		_displayName = _username;
	};
	if (_sideText isNotEqualTo "") then {
		_currentUser set ["side", _sideText];
		_currentUser set ["messengerSide", _sideText];
		_device setVariable [QGVAR(messengerSide), _sideText, true];
	};
	_currentUser set ["displayName", _displayName];
	_currentUser set ["messengerName", _displayName];
	if (_hackFailureCode isNotEqualTo "") then {
		_currentUser set ["hackFailureCode", _hackFailureCode];
		_data set ["hackFailureCode", _hackFailureCode];
		_device setVariable [QGVAR(hackFailureCode), _hackFailureCode, true];
	};

	private _appendIdentityList = {
		params [["_key", "", [""]], ["_values", []]];

		private _list = _currentUser getOrDefault [_key, []];
		if !(_list isEqualType []) then {
			_list = [];
		};
		private _array = if (_values isEqualType []) then {_values} else {[_values]};
		{
			private _entry = if (_x isEqualType "") then {[_x] call CBA_fnc_trim} else {str _x};
			if (_entry isNotEqualTo "") then {
				_list pushBackUnique _entry;
			};
		} forEach _array;
		_currentUser set [_key, _list];
	};

	private _profileId = _profile getOrDefault ["id", ""];
	if (_profileId isNotEqualTo "") then {
		["mobileProfileIds", [_profileId]] call _appendIdentityList;
	};
	["unitNetIds", _profile getOrDefault ["unitNetIds", []]] call _appendIdentityList;
	["unitVars", _profile getOrDefault ["unitVars", []]] call _appendIdentityList;
	["deviceIds", _profile getOrDefault ["deviceIds", _profile getOrDefault ["deviceId", []]]] call _appendIdentityList;
	{
		if (_x isEqualType objNull && {!isNull _x}) then {
			private _unitNetId = netId _x;
			if (_unitNetId isNotEqualTo "") then {
				["unitNetIds", [_unitNetId]] call _appendIdentityList;
			};
			private _unitVar = vehicleVarName _x;
			if (_unitVar isNotEqualTo "") then {
				["unitVars", [_unitVar]] call _appendIdentityList;
			};
		};
	} forEach (_profile getOrDefault ["units", []]);

	_device setVariable [QGVAR(messengerName), _displayName, true];
	_users set [_userIndex, _currentUser];
	_data set ["users", _users];
	_device setVariable [QGVAR(data), _data, true];
	if ((_device getVariable [QGVAR(activeUser), createHashMap]) getOrDefault ["username", ""] isEqualTo _username) then {
		_device setVariable [QGVAR(activeUser), _currentUser, true];
	};
};

if ("systemName" in keys _profile) then {
	_data = _device getVariable [QGVAR(data), _data];
	_data set ["systemName", _profile getOrDefault ["systemName", _data getOrDefault ["systemName", "Mobile Device"]]];
	_device setVariable [QGVAR(data), _data, true];
};

private _desktopTitle = _profile getOrDefault ["desktopTitle", ""];
private _desktopContent = _profile getOrDefault ["desktopContent", ""];
private _desktopAlign = _profile getOrDefault ["desktopAlign", "left"];
private _desktopScript = _profile getOrDefault ["desktopScript", ""];
if (_desktopTitle isNotEqualTo "" || {_desktopContent isNotEqualTo "" || {_desktopScript isNotEqualTo ""}}) then {
	_data = _device getVariable [QGVAR(data), _data];
	_users = _data getOrDefault ["users", []];
	_userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
	if (_userIndex >= 0) then {
		private _currentUser = _users select _userIndex;
		if (_desktopTitle isEqualTo "") then {
			_desktopTitle = _currentUser getOrDefault ["desktopTitle", _data getOrDefault ["desktopTitle", "Mobile Device"]];
		};
		if (_desktopContent isEqualTo "") then {
			_desktopContent = _currentUser getOrDefault ["desktopContent", _data getOrDefault ["desktopContent", ""]];
		};
		if (_desktopScript isEqualTo "") then {
			_desktopScript = _currentUser getOrDefault ["desktopScript", _data getOrDefault ["desktopScript", ""]];
		};
	};
	[_device, _username, _desktopTitle, _desktopContent, _desktopAlign, _desktopScript] call FUNC(modifyDesktop);
};

private _aliases = _profile getOrDefault ["aliases", []];
if (_aliases isEqualType "") then {
	_aliases = _aliases splitString ",";
};
if (_aliases isNotEqualTo []) then {
	[_device, _username, _aliases, false] call FUNC(setUserEmailAliases);
	["MobileProfile", "Applied mobile profile aliases", createHashMapFromArray [
		["username", _username],
		["aliases", _aliases]
	]] call FUNC(debugLog);
};

private _filesAdded = 0;
private _mailsSeeded = 0;
private _notesSeeded = 0;
private _messagesSeeded = 0;
private _mailSourceRoot = {
	params [["_source", "", [""]]];

	_source = [_source] call CBA_fnc_trim;
	if (_source isEqualTo "") exitWith {""};

	private _parts = _source splitString ":";
	if ((count _parts) >= 2) exitWith {format ["%1:%2", _parts select 0, _parts select 1]};

	_source
};
private _dedupeProfileMails = {
	params [["_mailSeeds", [], [[]]]];

	private _deduped = [];
	private _keys = [];
	{
		private _mail = if (_x isEqualType createHashMap) then {+_x} else {createHashMapFromArray _x};
		private _sourceRoot = [_mail getOrDefault ["sourceRoot", _mail getOrDefault ["mailModule", ""]]] call CBA_fnc_trim;
		if (_sourceRoot isEqualTo "") then {
			_sourceRoot = [_mail getOrDefault ["sourceModule", ""]] call _mailSourceRoot;
		};
		if (_sourceRoot isNotEqualTo "") then {
			_mail set ["sourceRoot", _sourceRoot];
		};

		private _directionKey = toLowerANSI ([_mail getOrDefault ["direction", "inbox"]] call CBA_fnc_trim);
		if !(_directionKey in ["inbox", "outbox"]) then {
			_directionKey = "inbox";
		};

		private _dedupeKey = "";
		if (_sourceRoot isNotEqualTo "") then {
			_dedupeKey = format ["module:%1:%2", _sourceRoot, _directionKey];
		} else {
			_dedupeKey = format [
				"content:%1:%2:%3:%4:%5:%6:%7:%8",
				_directionKey,
				toLowerANSI ([_mail getOrDefault ["counterpart", _mail getOrDefault ["fromTo", _mail getOrDefault ["from", ""]]]] call CBA_fnc_trim),
				toLowerANSI ([_mail getOrDefault ["cc", ""]] call CBA_fnc_trim),
				_mail getOrDefault ["subject", ""],
				_mail getOrDefault ["body", ""],
				_mail getOrDefault ["date", ""],
				_mail getOrDefault ["time", ""],
				_mail getOrDefault ["attachment", ""]
			];
		};

		private _index = _keys find _dedupeKey;
		if (_index < 0) then {
			_keys pushBack _dedupeKey;
			_deduped pushBack _mail;
		} else {
			_deduped set [_index, _mail];
		};
	} forEach _mailSeeds;

	_deduped
};
if (_applySeedContent) then {
	{
		private _file = if (_x isEqualType createHashMap) then {_x} else {createHashMapFromArray _x};
		[
			_device,
			_username,
			_file getOrDefault ["name", "file.txt"],
			_file getOrDefault ["content", _file getOrDefault ["description", ""]],
			_file getOrDefault ["type", "text"],
			_file getOrDefault ["path", ""],
			_file getOrDefault ["texture", ""],
			_file getOrDefault ["soundClass", ""],
			_file getOrDefault ["script", ""]
		] call FUNC(addFileToUser);
		_filesAdded = _filesAdded + 1;
	} forEach (_profile getOrDefault ["files", []]);

	private _profileMails = _profile getOrDefault ["mails", _profile getOrDefault ["mail", []]];
	if !(_profileMails isEqualType []) then {
		_profileMails = [];
	};
	private _dedupedProfileMails = [_profileMails] call _dedupeProfileMails;
	if ((count _dedupedProfileMails) isNotEqualTo (count _profileMails)) then {
		["MobileProfile", "Collapsed duplicate profile mail seeds", createHashMapFromArray [
			["device", _device],
			["username", _username],
			["profileId", _profile getOrDefault ["id", ""]],
			["before", count _profileMails],
			["after", count _dedupedProfileMails]
		]] call FUNC(debugLog);
	};

	{
		private _mail = _x;
		[
			_device,
			_username,
			_mail getOrDefault ["direction", "inbox"],
			_mail getOrDefault ["counterpart", _mail getOrDefault ["fromTo", _mail getOrDefault ["from", "sender@mmc.local"]]],
			_mail getOrDefault ["cc", ""],
			_mail getOrDefault ["subject", "Mission Update"],
			_mail getOrDefault ["body", ""],
			_mail getOrDefault ["date", ""],
			_mail getOrDefault ["time", ""],
			_mail getOrDefault ["attachment", ""],
			_mail getOrDefault ["attachmentDescription", ""],
			_mail getOrDefault ["recipientRead", false],
			_mail getOrDefault ["senderRead", true],
			_mail getOrDefault ["ccRead", false],
			_mail getOrDefault ["sourceModule", ""],
			false
		] call FUNC(seedMail);
		_mailsSeeded = _mailsSeeded + 1;
	} forEach _dedupedProfileMails;

	{
		private _note = if (_x isEqualType createHashMap) then {_x} else {createHashMapFromArray _x};
		[
			_device,
			_note getOrDefault ["title", "Untitled note"],
			_note getOrDefault ["body", _note getOrDefault ["content", ""]],
			_username,
			_note getOrDefault ["id", ""],
			_note getOrDefault ["sourceModule", ""]
		] call FUNC(addNote);
		_notesSeeded = _notesSeeded + 1;
	} forEach (_profile getOrDefault ["notes", []]);

	private _safeText = {
		params [["_text", "", [""]]];

		private _safe = toLowerANSI ([_text] call CBA_fnc_trim);
		_safe = (_safe splitString " @.:/\'""[]{}()<>|,;") joinString "_";
		if (_safe isEqualTo "") then {
			_safe = "unknown";
		};
		_safe
	};

	private _buildCounterpartIdentity = {
		params [["_message", createHashMap, [createHashMap]]];

		private _name = [_message getOrDefault ["counterpartName", "Unknown Contact"]] call CBA_fnc_trim;
		private _email = toLowerANSI ([_message getOrDefault ["counterpartEmail", ""]] call CBA_fnc_trim);
		private _counterpartUsername = [_message getOrDefault ["counterpartUsername", ""]] call CBA_fnc_trim;
		if (_name isEqualTo "") then {
			_name = _counterpartUsername;
		};
		if (_name isEqualTo "") then {
			_name = _email;
		};
		if (_name isEqualTo "") then {
			_name = "Unknown Contact";
		};

		private _idSeed = _email;
		if (_idSeed isEqualTo "") then {
			_idSeed = _counterpartUsername;
		};
		if (_idSeed isEqualTo "") then {
			_idSeed = _name;
		};

		createHashMapFromArray [
			["id", format ["contact:%1", [_idSeed] call _safeText]],
			["name", _name],
			["email", _email],
			["username", _counterpartUsername],
			["side", ""]
		]
	};

	private _messageSeeds = _profile getOrDefault ["messages", _profile getOrDefault ["messengerMessages", []]];
	if !(_messageSeeds isEqualType []) then {
		_messageSeeds = [];
	};
	_messageSeeds = [_messageSeeds] call FUNC(sortMessengerMessages);

	if (_messageSeeds isNotEqualTo []) then {
		_data = _device getVariable [QGVAR(data), _data];
		_users = _data getOrDefault ["users", []];
		_userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
		if (_userIndex >= 0) then {
			private _currentUser = _users select _userIndex;
			private _ownIdentity = [_device, _currentUser] call FUNC(getMessengerIdentityForUser);
			private _ownSourceKey = _ownIdentity getOrDefault ["email", ""];
			if (_ownSourceKey isEqualTo "") then {
				_ownSourceKey = _ownIdentity getOrDefault ["username", ""];
			};
			if (_ownSourceKey isEqualTo "") then {
				_ownSourceKey = _ownIdentity getOrDefault ["id", _username];
			};

			{
				private _message = if (_x isEqualType createHashMap) then {_x} else {createHashMapFromArray _x};
				private _sourceId = _message getOrDefault ["sourceModule", ""];
				if (_sourceId isEqualTo "") then {
					_sourceId = format ["profileMessage:%1:%2", _profile getOrDefault ["id", "profile"], _forEachIndex];
				};
				_sourceId = format ["%1:%2", _sourceId, [_ownSourceKey] call _safeText];

				[
					_ownIdentity,
					[_message] call _buildCounterpartIdentity,
					_message getOrDefault ["direction", "received"],
					_message getOrDefault ["body", ""],
					_message getOrDefault ["date", ""],
					_message getOrDefault ["time", ""],
					_sourceId,
					_message getOrDefault ["senderRead", true],
					_message getOrDefault ["recipientRead", false]
				] call FUNC(seedMessengerConversation);
				_messagesSeeded = _messagesSeeded + 1;
			} forEach _messageSeeds;
		} else {
			["MobileProfile", "Skipped Messenger seed because profile user was not found", createHashMapFromArray [
				["device", _device],
				["username", _username],
				["messageSeeds", count _messageSeeds]
			]] call FUNC(debugLog);
		};
	};
};

_data = _device getVariable [QGVAR(data), _data];
_users = _data getOrDefault ["users", []];
_userIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
if (_userIndex >= 0) then {
	private _finalUser = _users select _userIndex;
	["MobileProfile", "Applied mobile profile result", createHashMapFromArray [
		["username", _username],
		["profileId", _profile getOrDefault ["id", ""]],
		["email", _finalUser getOrDefault ["email", ""]],
		["aliases", _finalUser getOrDefault ["emailAliases", []]],
		["theme", _finalUser getOrDefault ["theme", ""]],
		["filesAddedThisPass", _filesAdded],
		["mailsSeededThisPass", _mailsSeeded],
		["notesSeededThisPass", _notesSeeded],
		["messagesSeededThisPass", _messagesSeeded],
		["filesTotal", count (_finalUser getOrDefault ["files", []])],
		["inboxTotal", count (_finalUser getOrDefault ["mail", []])],
		["outboxTotal", count (_finalUser getOrDefault ["outbox", []])],
		["notesTotal", count (_finalUser getOrDefault ["notes", []])]
	]] call FUNC(debugLog);
};

true
