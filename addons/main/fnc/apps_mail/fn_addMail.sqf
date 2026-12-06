#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Appends an unread mail record to the computer's shared mail array.
 * For an account's inbox or outbox, use seedMail instead.
 *
 * Arguments:
 * 0: Computer object <OBJECT>
 * 1: Sender email <STRING>
 * 2: Recipient email <STRING>
 * 3: Subject <STRING>
 * 4: Message body <STRING>
 * 5: Date and optional time, separated by a space <STRING>
 * 6: CC addresses <STRING>
 * 7: Attachment reference <STRING>
 * 8: Attachment description <STRING>
 *
 * Return Value:
 * Mail added <BOOL>
 */

params [
	["_object", objNull, [objNull]],
	["_from", "unknown@mmc.local", [""]],
	["_to", "", [""]],
	["_subject", "No subject", [""]],
	["_body", "", [""]],
	["_date", "", [""]],
	["_cc", "", [""]],
	["_attachment", "", [""]],
	["_attachmentDescription", "", [""]]
];

if (isNull _object) exitWith {false};

private _data = _object getVariable [QGVAR(data), [createHashMap] call FUNC(createDefaultData)];
private _mail = _data getOrDefault ["mail", []];
private _dateParts = _date splitString " ";
private _dateOnly = _dateParts param [0, _date, [""]];
private _timeOnly = _dateParts param [1, "", [""]];
_mail pushBack (createHashMapFromArray [
	["from", _from],
	["to", _to],
	["subject", _subject],
	["body", _body],
	["date", _dateOnly],
	["time", _timeOnly],
	["cc", _cc],
	["attachment", _attachment],
	["attachmentDescription", _attachmentDescription],
	["read", false]
]);
_data set ["mail", _mail];
_object setVariable [QGVAR(data), _data, true];
true
