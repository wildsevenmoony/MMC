#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds mission-maker seeded mail to the selected user's inbox/outbox and mirrors
 * matching copies to sender, recipient, and CC users where they exist.
 */

params [
	["_object", objNull, [objNull]],
	["_username", "", [""]],
	["_direction", "inbox", [""]],
	["_counterpartEmail", "sender@mmc.local", [""]],
	["_cc", "", [""]],
	["_subject", "Mission Update", [""]],
	["_body", "Mail body goes here.", [""]],
	["_dateInput", "", [""]],
	["_timeInput", "", [""]],
	["_attachment", "", [""]],
	["_attachmentDescription", "", [""]],
	["_recipientRead", false, [false]],
	["_senderRead", true, [false]],
	["_ccRead", false, [false]],
	["_sourceId", "", [""]],
	["_mirrorAddresses", true, [true]]
];

if (isNull _object || {_username isEqualTo ""}) exitWith {false};

_direction = toLowerANSI _direction;
if !(_direction in ["inbox", "outbox"]) then {
	_direction = "inbox";
};

if (_attachment isNotEqualTo "" && {!fileExists _attachment}) exitWith {
	diag_log format ["[MMC] Add Mail attachment not found: %1", _attachment];
	false
};

(call FUNC(formatMailDate)) params ["_fallbackDate", "_fallbackTime"];

private _isDateValid = {
	params [["_value", "", [""]]];
	private _chars = toArray _value;
	(count _chars == 10)
		&& {(_chars select 4) isEqualTo 45}
		&& {(_chars select 7) isEqualTo 45}
		&& {(_chars select [0, 4]) findIf {!(_x in [48,49,50,51,52,53,54,55,56,57])} < 0}
		&& {(_chars select [5, 2]) findIf {!(_x in [48,49,50,51,52,53,54,55,56,57])} < 0}
		&& {(_chars select [8, 2]) findIf {!(_x in [48,49,50,51,52,53,54,55,56,57])} < 0}
};

private _isTimeValid = {
	params [["_value", "", [""]]];
	private _chars = toArray _value;
	(count _chars == 5)
		&& {(_chars select 2) isEqualTo 58}
		&& {(_chars select [0, 2]) findIf {!(_x in [48,49,50,51,52,53,54,55,56,57])} < 0}
		&& {(_chars select [3, 2]) findIf {!(_x in [48,49,50,51,52,53,54,55,56,57])} < 0}
};

private _date = [_fallbackDate, _dateInput] select ([_dateInput] call _isDateValid);
private _time = [_fallbackTime, _timeInput] select ([_timeInput] call _isTimeValid);
private _content = [_body] call FUNC(normalizeStructuredText);
private _attachmentDescriptionNormalized = [_attachmentDescription] call FUNC(normalizeStructuredText);

private _data = _object getVariable [QGVAR(data), [createHashMap] call FUNC(createDefaultData)];
private _users = _data getOrDefault ["users", []];
private _selectedIndex = _users findIf {toLowerANSI (_x getOrDefault ["username", ""]) isEqualTo toLowerANSI _username};
if (_selectedIndex < 0) exitWith {
	["Mail", "Seed mail failed because user was not found", createHashMapFromArray [
		["object", _object],
		["username", _username],
		["subject", _subject],
		["direction", _direction],
		["knownUsers", _users apply {_x getOrDefault ["username", ""]}]
	]] call FUNC(debugLog);
	false
};

private _selectedUser = _users select _selectedIndex;
private _selectedEmail = _selectedUser getOrDefault ["email", ""];
private _from = [_counterpartEmail, _selectedEmail] select (_direction isEqualTo "outbox");
private _to = [_selectedEmail, _counterpartEmail] select (_direction isEqualTo "outbox");
private _sourceRootFromId = {
	params [["_source", "", [""]]];

	_source = [_source] call CBA_fnc_trim;
	if (_source isEqualTo "") exitWith {""};

	private _parts = _source splitString ":";
	if ((count _parts) >= 2) exitWith {format ["%1:%2", _parts select 0, _parts select 1]};

	_source
};
private _sourceRoot = [_sourceId] call _sourceRootFromId;
private _dedupeMailboxBySource = {
	params [
		["_mails", [], [[]]],
		["_source", "", [""]],
		["_root", "", [""]],
		["_mailbox", "", [""]],
		["_mailboxUser", "", [""]]
	];

	if (_source isEqualTo "") exitWith {_mails};

	private _countBefore = count _mails;
	_mails = _mails select {
		!(_x isEqualType createHashMap)
			|| {
				private _existingSource = _x getOrDefault ["sourceModule", ""];
				private _existingRoot = _x getOrDefault ["sourceRoot", ""];
				if (_existingRoot isEqualTo "") then {
					_existingRoot = [_existingSource] call _sourceRootFromId;
				};

				_existingSource isNotEqualTo _source
					&& {_root isEqualTo "" || {_existingRoot isNotEqualTo _root}}
			}
	};

	if ((count _mails) isNotEqualTo _countBefore) then {
		["Mail", "Collapsed existing seeded mailbox entries", createHashMapFromArray [
			["object", _object],
			["username", _mailboxUser],
			["mailbox", _mailbox],
			["sourceId", _source],
			["sourceRoot", _root],
			["removed", _countBefore - count _mails]
		]] call FUNC(debugLog);
	};

	_mails
};
private _mail = createHashMapFromArray [
	["from", _from],
	["to", _to],
	["subject", _subject],
	["body", _content],
	["date", _date],
	["time", _time],
	["cc", _cc],
	["attachment", _attachment],
	["attachmentDescription", _attachmentDescriptionNormalized],
	["read", _direction isEqualTo "outbox"]
];
if (_sourceId isNotEqualTo "") then {
	_mail set ["sourceModule", _sourceId];
	if (_sourceRoot isNotEqualTo "") then {
		_mail set ["sourceRoot", _sourceRoot];
	};
};

private _splitAddresses = {
	params [["_addresses", "", [""]]];
	private _result = [];
	{
		private _address = (_x splitString " 	") joinString "";
		if (_address isNotEqualTo "") then {
			_result pushBackUnique (toLowerANSI _address);
		};
	} forEach (_addresses splitString ",");
	_result
};

private _ccAddresses = [_cc] call _splitAddresses;
private _primaryRecipientAddress = toLowerANSI _to;
private _senderAddress = toLowerANSI _from;
private _attachmentName = "";
if (_attachment isNotEqualTo "") then {
	private _parts = _attachment splitString "\/";
	_attachmentName = _parts param [((count _parts) - 1) max 0, "attachment.paa"];
};

private _addAttachment = {
	params ["_user"];
	if (_attachment isEqualTo "") exitWith {_user};
	private _files = _user getOrDefault ["files", []];
	_files pushBack createHashMapFromArray [
		["name", _attachmentName],
		["type", "picture"],
		["path", format ["\Pictures\%1", _attachmentName]],
		["content", _attachmentDescriptionNormalized],
		["texture", _attachment]
	];
	_user set ["files", _files];
	_user
};

if (!_mirrorAddresses) exitWith {
	private _user = _selectedUser;
	private _mailbox = ["mail", "outbox"] select (_direction isEqualTo "outbox");
	private _directMail = +_mail;
	_directMail set ["read", [_recipientRead, _senderRead] select (_direction isEqualTo "outbox")];
	private _mails = _user getOrDefault [_mailbox, []];
	_mails = [_mails, _sourceId, _sourceRoot, _mailbox, _username] call _dedupeMailboxBySource;
	_mails pushBack _directMail;
	_user set [_mailbox, _mails];
	if (_direction isEqualTo "inbox") then {
		_user = [_user] call _addAttachment;
	};
	_users set [_selectedIndex, _user];
	_data set ["users", _users];
	_object setVariable [QGVAR(data), _data, true];
	["Mail", "Seeded direct mail", createHashMapFromArray [
		["object", _object],
		["username", _username],
		["direction", _direction],
		["from", _from],
		["to", _to],
		["cc", _cc],
		["subject", _subject],
		["sourceId", _sourceId]
	]] call FUNC(debugLog);
	true
};

private _changed = false;
{
	private _user = _x;
	private _email = toLowerANSI (_user getOrDefault ["email", ""]);
	private _aliases = _user getOrDefault ["emailAliases", []];
	if !(_aliases isEqualType []) then {
		_aliases = [];
	};
	private _addresses = [];
	{
		private _address = toLowerANSI ([_x] call CBA_fnc_trim);
		if (_address isNotEqualTo "") then {
			_addresses pushBackUnique _address;
		};
	} forEach ([_email] + _aliases);
	private _isSelected = _forEachIndex isEqualTo _selectedIndex;
	private _isPrimaryRecipient = (_isSelected && {_direction isEqualTo "inbox"}) || {_primaryRecipientAddress in _addresses};
	private _isCcRecipient = _addresses findIf {_x in _ccAddresses} >= 0;

	if (_isPrimaryRecipient || _isCcRecipient) then {
		private _inboxMail = +_mail;
		_inboxMail set ["read", [_recipientRead, _ccRead] select (!_isPrimaryRecipient && _isCcRecipient)];
		private _inbox = _user getOrDefault ["mail", []];
		_inbox = [_inbox, _sourceId, _sourceRoot, "mail", _user getOrDefault ["username", ""]] call _dedupeMailboxBySource;
		_inbox pushBack _inboxMail;
		_user set ["mail", _inbox];
		_user = [_user] call _addAttachment;
		_users set [_forEachIndex, _user];
		_changed = true;
	};

	if ((_isSelected && {_direction isEqualTo "outbox"}) || {_senderAddress in _addresses}) then {
		private _outboxMail = +_mail;
		_outboxMail set ["read", _senderRead];
		private _outbox = _user getOrDefault ["outbox", []];
		_outbox = [_outbox, _sourceId, _sourceRoot, "outbox", _user getOrDefault ["username", ""]] call _dedupeMailboxBySource;
		_outbox pushBack _outboxMail;
		_user set ["outbox", _outbox];
		_users set [_forEachIndex, _user];
		_changed = true;
	};
} forEach _users;

if (!_changed) exitWith {
	["Mail", "Seed mail did not match any mailbox", createHashMapFromArray [
		["object", _object],
		["username", _username],
		["direction", _direction],
		["from", _from],
		["to", _to],
		["cc", _cc],
		["subject", _subject],
		["users", _users apply {createHashMapFromArray [
			["username", _x getOrDefault ["username", ""]],
			["email", _x getOrDefault ["email", ""]]
		]}]
	]] call FUNC(debugLog);
	false
};

_data set ["users", _users];
_object setVariable [QGVAR(data), _data, true];
["Mail", "Seeded mail", createHashMapFromArray [
	["object", _object],
	["username", _username],
	["direction", _direction],
	["from", _from],
	["to", _to],
	["cc", _cc],
	["subject", _subject],
	["users", _users apply {createHashMapFromArray [
		["username", _x getOrDefault ["username", ""]],
		["email", _x getOrDefault ["email", ""]],
		["inbox", count (_x getOrDefault ["mail", []])],
		["outbox", count (_x getOrDefault ["outbox", []])]
	]}]
]] call FUNC(debugLog);
true
