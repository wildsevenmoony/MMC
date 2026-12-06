#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Saves or resumes the current account's screen on this client for this device.
 *
 * Arguments:
 * 0: MMC display <DISPLAY>
 * 1: Save instead of resume <BOOL, optional>
 *
 * Return Value:
 * None
 */

params [["_display", displayNull, [displayNull]], ["_save", false, [false]]];
if (isNull _display || {_display getVariable [QGVAR(mobileLockScreen), false]}) exitWith {};

private _computer = _display getVariable [QGVAR(computer), objNull];
if (isNull _computer) exitWith {};

private _user = _computer getVariable [QGVAR(activeUser), createHashMap];
private _username = toLowerANSI (_user getOrDefault ["username", ""]);
if (_username isEqualTo "") exitWith {};
if (_save && {(_display getVariable [QGVAR(deviceViewUser), ""]) isNotEqualTo _username}) exitWith {};

private _views = _computer getVariable [QGVAR(deviceViews), createHashMap];
private _fields = createHashMapFromArray [
	["files", [QGVAR(filesFolder), QGVAR(selectedFileIndex)]],
	["mail", [
		QGVAR(mailFolder), QGVAR(mailMode), QGVAR(selectedMailFolder), QGVAR(mobileMailTablePage),
		QGVAR(mailComposeDraft), QGVAR(mailComposeAttachments), QGVAR(mailFrom), QGVAR(mailAttachmentPickerFolder),
		QGVAR(composeMode)
	]],
	["messages", [QGVAR(messengerSelectedId), QGVAR(messengerDrafts)]],
	["notes", [
		QGVAR(selectedNoteId), QGVAR(selectedNoteSource),
		QGVAR(notesDraftId), QGVAR(notesDraftSource), QGVAR(notesDraftTitle), QGVAR(notesDraftBody)
	]]
];
private _mailKey = {
	params ["_mail"];
	["sourceModule", "from", "to", "cc", "subject", "date", "time", "body"] apply {_mail getOrDefault [_x, ""]}
};
private _composeControls = [
	["recipient", IDC_MMC_MAIL_RECIPIENT],
	["cc", IDC_MMC_MAIL_CC],
	["subject", IDC_MMC_MAIL_SUBJECT],
	["body", IDC_MMC_MAIL_BODY],
	["attachment", IDC_MMC_MAIL_ATTACHMENT],
	["attachmentDescription", IDC_MMC_MAIL_ATTACHMENT_DESC]
];

if (_save) exitWith {
	private _app = _display getVariable [QGVAR(currentApp), "desktop"];
	private _view = createHashMapFromArray [["app", _app]];
	private _state = createHashMap;
	{
		if (!isNil {_display getVariable _x}) then {
			_state set [_x, _display getVariable _x];
		};
	} forEach (_fields getOrDefault [_app, []]);

	switch (_app) do {
		case "mail": {
			private _mode = _display getVariable [QGVAR(mailMode), "table"];
			if (_mode isEqualTo "read") then {
				private _mail = _display getVariable [QGVAR(selectedMail), createHashMap];
				if (count _mail > 0) then {
					_view set ["mailKey", [_mail] call _mailKey];
				};
			};
			if (_mode isEqualTo "compose") then {
				private _draft = createHashMapFromArray (_composeControls apply {
					_x params ["_field", "_idc"];
					[_field, ctrlText (_display displayCtrl _idc)]
				});
				_draft set ["attachments", _display getVariable [QGVAR(mailComposeAttachments), []]];
				_state set [QGVAR(mailComposeDraft), _draft];
			};
		};
		case "messages": {
			private _contact = _display getVariable [QGVAR(messengerSelectedId), ""];
			private _input = _display getVariable [QGVAR(messengerInputControl), controlNull];
			if (_contact isNotEqualTo "" && {!isNull _input}) then {
				private _drafts = +(_state getOrDefault [QGVAR(messengerDrafts), createHashMap]);
				_drafts set [_contact, ctrlText _input];
				_state set [QGVAR(messengerDrafts), _drafts];
			};
		};
		case "notes": {
			private _title = _display getVariable [QGVAR(notesTitleControl), controlNull];
			private _body = _display getVariable [QGVAR(notesBodyControl), controlNull];
			private _source = _display getVariable [QGVAR(selectedNoteSource), "user"];
			if (_source isEqualTo "user" && {!isNull _title && {!isNull _body}}) then {
				_state set [QGVAR(notesDraftId), _display getVariable [QGVAR(selectedNoteId), ""]];
				_state set [QGVAR(notesDraftSource), _source];
				_state set [QGVAR(notesDraftTitle), ctrlText _title];
				_state set [QGVAR(notesDraftBody), ctrlText _body];
			};
		};
	};

	_view set ["state", _state];
	_views set [_username, _view];
	_computer setVariable [QGVAR(deviceViews), _views];
	["View", "Saved device screen", createHashMapFromArray [["device", _computer], ["app", _app]]] call FUNC(debugLog);
};

// A different account can sign in without closing the desktop dialog first.
{
	{_display setVariable [_x, nil]} forEach _x;
} forEach (values _fields);
_display setVariable [QGVAR(selectedMail), nil];
_display setVariable [QGVAR(selectedAddressBookIndex), nil];
_display setVariable [QGVAR(selectedAddressBookEntry), nil];
{
	(_display displayCtrl (_x select 1)) ctrlSetText "";
} forEach _composeControls;

private _view = _views getOrDefault [_username, createHashMap];
private _app = _view getOrDefault ["app", "desktop"];
if ((_app select [0, 7]) isEqualTo "custom:") then {
	private _lookup = toLowerANSI (_app select [7]);
	private _apps = _computer getVariable [QGVAR(customApps), []];
	if (_apps findIf {toLowerANSI (_x getOrDefault ["id", ""]) isEqualTo _lookup} < 0) then {
		_app = "desktop";
	};
};
{
	_display setVariable [_x, _y];
} forEach (_view getOrDefault ["state", createHashMap]);

if (_app isEqualTo "mail" && {(_display getVariable [QGVAR(mailMode), "table"]) isEqualTo "read"}) then {
	private _folder = _display getVariable [QGVAR(selectedMailFolder), "inbox"];
	private _mailList = _user getOrDefault [["mail", "outbox"] select (_folder isEqualTo "outbox"), []];
	private _key = _view getOrDefault ["mailKey", []];
	private _index = _mailList findIf {([_x] call _mailKey) isEqualTo _key};
	if (_index < 0) then {
		_display setVariable [QGVAR(mailMode), "table"];
	} else {
		_display setVariable [QGVAR(selectedMail), _mailList select _index];
	};
};
if (_app isEqualTo "messages") then {
	_display setVariable [QGVAR(messengerForceScrollBottom), true];
};

_display setVariable [QGVAR(deviceViewUser), _username];
[_app, [], true] call FUNC(renderApp);
if (count _view > 0) then {
	["View", "Resumed device screen", createHashMapFromArray [
		["device", _computer],
		["app", _display getVariable [QGVAR(currentApp), "desktop"]]
	]] call FUNC(debugLog);
};
