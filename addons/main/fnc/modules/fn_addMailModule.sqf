#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Adds a configured email to synced MMC computers.
 */

private _logic = objNull;
private _objects = [];
private _activated = true;

if ((_this param [0, objNull]) isEqualType "") then {
	private _mode = _this param [0, "", [""]];
	private _input = _this param [1, [], [[]]];

	if !(_mode in ["init", "attributesChanged3DEN", "registeredToWorld3DEN", "connectionChanged3DEN"]) exitWith {true};

	_input params [
		["_logicInput", objNull, [objNull]],
		["_activatedInput", true, [true]]
	];

	_logic = _logicInput;
	_activated = _activatedInput;

	if (is3DEN) exitWith {true};
} else {
	_this params [
		["_logicInput", objNull, [objNull]],
		["_objectsInput", [], [[]]],
		["_activatedInput", true, [true]]
	];

	_logic = _logicInput;
	_objects = _objectsInput;
	_activated = _activatedInput;
};

if (!_activated || {isNull _logic}) exitWith {true};

_objects append (synchronizedObjects _logic);
_objects = _objects arrayIntersect _objects;

private _direction = _logic getVariable [QGVAR(mailDirection), "inbox"];
private _counterpart = _logic getVariable [QGVAR(mailCounterpart), _logic getVariable [QGVAR(mailFrom), "sender@mmc.local"]];
private _cc = _logic getVariable [QGVAR(mailCc), ""];
private _subject = _logic getVariable [QGVAR(mailSubject), "Mission Update"];
private _body = _logic getVariable [QGVAR(mailBody), "Mail body goes here."];
private _date = _logic getVariable [QGVAR(mailDate), ""];
private _time = _logic getVariable [QGVAR(mailTime), ""];
private _attachment = _logic getVariable [QGVAR(mailAttachment), ""];
private _attachmentDescription = _logic getVariable [QGVAR(mailAttachmentDescription), ""];
private _recipientRead = _logic getVariable [QGVAR(mailRecipientRead), false];
private _senderRead = _logic getVariable [QGVAR(mailSenderRead), true];
private _ccRead = _logic getVariable [QGVAR(mailCcRead), false];
private _profileModules = _objects select {
	private _type = typeOf _x;
	(_x getVariable [QGVAR(isMobileProfileModule), false]) || {_type in [QGVAR(mobileProfile), QGVAR(assignMobileProfile)]}
};
private _userModules = _objects select {
	(_x getVariable [QGVAR(isUserModule), false]) || {typeOf _x isEqualTo QGVAR(addUser)}
};

["Modules", "Add Mail module resolving targets", createHashMapFromArray [
	["module", _logic],
	["direction", _direction],
	["counterpart", _counterpart],
	["cc", _cc],
	["subject", _subject],
	["synced", _objects apply {format ["%1:%2", typeOf _x, _x]}],
	["profileModules", count _profileModules],
	["userModules", count _userModules]
]] call FUNC(debugLog);

private _sourceModule = netId _logic;
if (_sourceModule isEqualTo "") then {
	_sourceModule = format ["%1", _logic];
};
private _splitAddresses = {
	params [["_text", "", [""]]];

	private _addresses = [];
	{
		private _address = [_x] call CBA_fnc_trim;
		_address = _address splitString """'" joinString "";
		_address = _address splitString " 	" joinString "";
		if (_address isNotEqualTo "") then {
			_addresses pushBackUnique (toLowerANSI _address);
		};
	} forEach (_text splitString ",;");
	_addresses
};
private _ccAddressesForSource = [_cc] call _splitAddresses;
private _directSourceKey = {
	params [
		["_selectedEmail", "", [""]],
		["_fallbackKey", "", [""]],
		["_directionInput", _direction, [""]]
	];

	private _selectedAddress = toLowerANSI ([_selectedEmail] call CBA_fnc_trim);
	private _selectedKey = _selectedAddress;
	if (_selectedKey isEqualTo "") then {
		_selectedKey = toLowerANSI ([_fallbackKey] call CBA_fnc_trim);
	};
	private _suffix = ["inbox", "outbox"] select (_directionInput isEqualTo "outbox");
	if (_selectedAddress isNotEqualTo "" && {_selectedAddress in _ccAddressesForSource}) then {
		_suffix = "cc";
	};
	format ["%1:%2:%3:%4", _sourceModule, _selectedKey, _selectedAddress, _suffix]
};
private _userConfigFromModule = {
	params [["_module", objNull, [objNull]]];

	private _userConfig = _module getVariable [QGVAR(userConfig), createHashMap];
	if !(_userConfig isEqualType createHashMap) then {
		_userConfig = createHashMap;
	};

	private _username = [_userConfig getOrDefault ["username", _module getVariable [QGVAR(userName), "operator"]]] call CBA_fnc_trim;
	private _email = [_userConfig getOrDefault ["email", _module getVariable [QGVAR(userEmail), "operator@mmcsystems.com"]]] call CBA_fnc_trim;
	if (_username isNotEqualTo "") then {
		_userConfig set ["username", _username];
	};
	if (_email isNotEqualTo "") then {
		_userConfig set ["email", _email];
	};

	_userConfig
};
private _queueUserMail = {
	params [
		["_module", objNull, [objNull]],
		["_username", "", [""]],
		["_selectedEmail", "", [""]]
	];

	if (isNull _module || {_username isEqualTo ""}) exitWith {""};

	private _sourceKey = [_selectedEmail, _username, _direction] call _directSourceKey;
	private _pendingMails = _module getVariable [QGVAR(pendingMails), []];
	if !(_pendingMails isEqualType []) then {
		_pendingMails = [];
	};
	_pendingMails = _pendingMails select {
		!(_x isEqualType createHashMap) || {(_x getOrDefault ["sourceModule", ""]) isNotEqualTo _sourceKey}
	};
	_pendingMails pushBack createHashMapFromArray [
		["sourceModule", _sourceKey],
		["direction", _direction],
		["counterpart", _counterpart],
		["cc", _cc],
		["subject", _subject],
		["body", _body],
		["date", _date],
		["time", _time],
		["attachment", _attachment],
		["attachmentDescription", _attachmentDescription],
		["recipientRead", _recipientRead],
		["senderRead", _senderRead],
		["ccRead", _ccRead]
	];
	_module setVariable [QGVAR(pendingMails), _pendingMails, true];

	["Modules", "Add Mail queued on Add User module", createHashMapFromArray [
		["mailModule", _logic],
		["userModule", _module],
		["username", _username],
		["email", _selectedEmail],
		["sourceKey", _sourceKey],
		["pendingCount", count _pendingMails]
	]] call FUNC(debugLog);

	_sourceKey
};

{
	private _profile = _x getVariable [QGVAR(mobileProfileConfig), createHashMap];
	if !(_profile isEqualType createHashMap) then {
		_profile = createHashMap;
	};
	private _profileId = _profile getOrDefault ["id", _x getVariable [QGVAR(mobileProfileId), "mobile_profile"]];
	private _profileEmail = [_profile getOrDefault ["primaryEmail", _profile getOrDefault ["email", ""]]] call CBA_fnc_trim;
	if (_profileEmail isEqualTo "") then {
		private _profileAliases = _profile getOrDefault ["aliases", []];
		if !(_profileAliases isEqualType []) then {
			_profileAliases = [];
		};
		private _profileEmailAliases = _profile getOrDefault ["emailAliases", []];
		if !(_profileEmailAliases isEqualType []) then {
			_profileEmailAliases = [];
		};
		{
			private _alias = [_x] call CBA_fnc_trim;
			if (_alias isNotEqualTo "" && {_profileEmail isEqualTo ""}) then {
				_profileEmail = _alias;
			};
		} forEach (_profileAliases + _profileEmailAliases);
	};
	private _sourceKey = [_profileEmail, _profileId, _direction] call _directSourceKey;
	private _mails = _profile getOrDefault ["mails", []];
	_mails = _mails select {
		!(_x isEqualType createHashMap)
			|| {
				private _source = _x getOrDefault ["sourceModule", ""];
				_source isNotEqualTo _sourceKey && {_source find _sourceModule isNotEqualTo 0}
			}
	};
	_mails pushBack createHashMapFromArray [
		["sourceModule", _sourceKey],
		["sourceRoot", _sourceModule],
		["direction", _direction],
		["counterpart", _counterpart],
		["cc", _cc],
		["subject", _subject],
		["body", _body],
		["date", _date],
		["time", _time],
		["attachment", _attachment],
		["attachmentDescription", _attachmentDescription],
		["recipientRead", _recipientRead],
		["senderRead", _senderRead],
		["ccRead", _ccRead]
	];
	_profile set ["mails", _mails];
	_x setVariable [QGVAR(mobileProfileConfig), _profile, true];
	[_profileId, _profile] call FUNC(registerMobileProfile);
	[_profileId, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _profileId]];
	["Modules", "Add Mail enriched mobile profile", createHashMapFromArray [
		["profileModule", _x],
		["profileId", _profileId],
		["subject", _subject],
		["mailCount", count _mails]
	]] call FUNC(debugLog);
} forEach _profileModules;

if (_userModules isNotEqualTo []) then {
	{
		private _userModule = _x;
		private _userConfig = [_userModule] call _userConfigFromModule;
		private _username = _userConfig getOrDefault ["username", ""];
		private _selectedEmail = [_userConfig getOrDefault ["email", ""]] call CBA_fnc_trim;
		private _queuedSourceKey = [_userModule, _username, _selectedEmail] call _queueUserMail;
		private _userSyncs = synchronizedObjects _userModule;
		private _targets = _userSyncs select {_x getVariable [QGVAR(isComputer), false]};
		private _registerModules = _userSyncs select {typeOf _x isEqualTo QGVAR(registerComputer)};
		{
			private _registeredObjects = _x getVariable [QGVAR(registeredComputerObjects), []];
			if (_registeredObjects isEqualTo []) then {
				_registeredObjects = (synchronizedObjects _x) select {!(_x isKindOf "Logic")};
			};
			_targets append _registeredObjects;
		} forEach _registerModules;
		_targets = _targets arrayIntersect _targets;
		if (_targets isEqualTo []) then {
			_targets = [] call FUNC(getRegisteredComputers);
		};

		{
			private _sourceKey = _queuedSourceKey;
			if (_sourceKey isEqualTo "") then {
				_sourceKey = [_selectedEmail, _username, _direction] call _directSourceKey;
			};
			private _added = [_x, _username, _direction, _counterpart, _cc, _subject, _body, _date, _time, _attachment, _attachmentDescription, _recipientRead, _senderRead, _ccRead, _sourceKey, false] call FUNC(seedMail);
			if (!_added) then {
				["Modules", "Add Mail direct seed deferred or failed", createHashMapFromArray [
					["mailModule", _logic],
					["userModule", _userModule],
					["username", _username],
					["computer", _x],
					["sourceKey", _sourceKey]
				]] call FUNC(debugLog);
			};
		} forEach _targets;
	} forEach _userModules;
} else {
	private _from = _logic getVariable [QGVAR(mailFrom), _counterpart];
	private _to = _logic getVariable [QGVAR(mailTo), "operator@mmc.local"];
	private _dateTime = format ["%1 %2", _date, _time];
	private _targets = _objects select {_x getVariable [QGVAR(isComputer), false]};
	private _registerModules = _objects select {typeOf _x isEqualTo QGVAR(registerComputer)};
	{
		private _registeredObjects = _x getVariable [QGVAR(registeredComputerObjects), []];
		if (_registeredObjects isEqualTo []) then {
			_registeredObjects = (synchronizedObjects _x) select {_x getVariable [QGVAR(isComputer), false]};
		};
		_targets append _registeredObjects;
	} forEach _registerModules;
	_targets = _targets arrayIntersect _targets;

	{
		private _target = _x;
		if (!isNull _target) then {
			private _data = _target getVariable [QGVAR(data), createHashMap];
			private _users = (_data getOrDefault ["users", []]) select {_x isEqualType createHashMap};
			if (_users isEqualTo []) then {
				[_target, _from, _to, _subject, _body, _dateTime, _cc, _attachment, _attachmentDescription] call FUNC(addMail);
			} else {
				{
					private _username = _x getOrDefault ["username", ""];
					if (_username isNotEqualTo "") then {
						private _selectedEmail = [_x getOrDefault ["email", ""]] call CBA_fnc_trim;
						private _sourceKey = [_selectedEmail, _username, _direction] call _directSourceKey;
						[_target, _username, _direction, _counterpart, _cc, _subject, _body, _date, _time, _attachment, _attachmentDescription, _recipientRead, _senderRead, _ccRead, _sourceKey, false] call FUNC(seedMail);
					};
				} forEach _users;
			};
		};
	} forEach _targets;
};
private _profileAddresses = {
	params [["_profile", createHashMap, [createHashMap]]];

	private _aliases = _profile getOrDefault ["aliases", []];
	if !(_aliases isEqualType []) then {
		_aliases = [];
	};
	private _emailAliases = _profile getOrDefault ["emailAliases", []];
	if !(_emailAliases isEqualType []) then {
		_emailAliases = [];
	};
	private _addresses = [];
	{
		private _address = [_x] call CBA_fnc_trim;
		if (_address isNotEqualTo "") then {
			_addresses pushBackUnique (toLowerANSI _address);
		};
	} forEach ([
		_profile getOrDefault ["primaryEmail", ""],
		_profile getOrDefault ["email", ""]
	] + _aliases + _emailAliases);
	_addresses
};
private _userAddresses = {
	params [["_user", createHashMap, [createHashMap]]];

	private _aliases = _user getOrDefault ["emailAliases", []];
	if !(_aliases isEqualType []) then {
		_aliases = [];
	};
	private _addresses = [];
	{
		private _address = [_x] call CBA_fnc_trim;
		if (_address isNotEqualTo "") then {
			_addresses pushBackUnique (toLowerANSI _address);
		};
	} forEach ([_user getOrDefault ["email", ""]] + _aliases);
	_addresses
};
private _seedProfileMail = {
	params [
		["_module", objNull, [objNull]],
		["_profile", createHashMap, [createHashMap]],
		["_profileId", "", [""]],
		["_targetAddress", "", [""]],
		["_targetDirection", "inbox", [""]],
		["_targetCounterpart", "", [""]],
		["_targetRead", false, [false]],
		["_selectedKeyInput", "", [""]]
	];

	if (isNull _module || {_targetAddress isEqualTo ""}) exitWith {false};

	private _normalizedTargetAddress = toLowerANSI ([_targetAddress] call CBA_fnc_trim);
	private _sourceSuffix = _targetDirection;
	if (_normalizedTargetAddress in _ccAddressesForSource) then {
		_sourceSuffix = "cc";
	};
	private _sourceKey = format ["%1:%2:%3:%4", _sourceModule, _selectedKeyInput, _normalizedTargetAddress, _sourceSuffix];
	private _mails = _profile getOrDefault ["mails", []];
	private _mailCountBefore = count _mails;
	private _sourcePrefix = format ["%1:", _sourceModule];
	_mails = _mails select {
		!(_x isEqualType createHashMap)
			|| {
				private _source = _x getOrDefault ["sourceModule", ""];
				private _directionExisting = _x getOrDefault ["direction", "inbox"];
				_source isNotEqualTo _sourceKey
					&& {!(_directionExisting isEqualTo _targetDirection
						&& {(_source isEqualTo _sourceModule) || {_source find _sourcePrefix isEqualTo 0}})}
			}
	};
	_mails pushBack createHashMapFromArray [
		["sourceModule", _sourceKey],
		["sourceRoot", _sourceModule],
		["direction", _targetDirection],
		["counterpart", _targetCounterpart],
		["cc", _cc],
		["subject", _subject],
		["body", _body],
		["date", _date],
		["time", _time],
		["attachment", _attachment],
		["attachmentDescription", _attachmentDescription],
		["recipientRead", _targetRead],
		["senderRead", _targetRead],
		["ccRead", _targetRead]
	];
	_profile set ["mails", _mails];
	_module setVariable [QGVAR(mobileProfileConfig), _profile, true];
	[_profileId, _profile] call FUNC(registerMobileProfile);
	[_profileId, _profile] remoteExecCall [QFUNC(registerMobileProfile), 0, format [QGVAR(mobileProfile_%1), _profileId]];
	["Modules", "Add Mail seeded profile address copy", createHashMapFromArray [
		["mailModule", _logic],
		["profileModule", _module],
		["profileId", _profileId],
		["direction", _targetDirection],
		["targetAddress", _normalizedTargetAddress],
		["sourceKey", _sourceKey],
		["removedSameDirectionSeeds", _mailCountBefore - ((count _mails) - 1)],
		["mailCount", count _mails]
	]] call FUNC(debugLog);
	true
};

private _selectedMailTargets = [];
private _selectedKeys = [];
private _addSelectedMailTarget = {
	params [["_email", "", [""]]];

	private _trimmed = [_email] call CBA_fnc_trim;
	private _key = toLowerANSI _trimmed;
	if (_key isNotEqualTo "" && {!(_key in _selectedKeys)}) then {
		_selectedKeys pushBack _key;
		_selectedMailTargets pushBack [_trimmed, _key];
	};
};
{
	private _profile = _x getVariable [QGVAR(mobileProfileConfig), createHashMap];
	if (_profile isEqualType createHashMap) then {
		private _email = [_profile getOrDefault ["primaryEmail", _profile getOrDefault ["email", ""]]] call CBA_fnc_trim;
		if (_email isEqualTo "") then {
			_email = ([_profile] call _profileAddresses) param [0, ""];
		};
		[_email] call _addSelectedMailTarget;
	};
} forEach _profileModules;
{
	private _userConfig = [_x] call _userConfigFromModule;
	if (_userConfig isEqualType createHashMap) then {
		private _email = [_userConfig getOrDefault ["email", ""]] call CBA_fnc_trim;
		if (_email isEqualTo "") then {
			_email = ([_userConfig] call _userAddresses) param [0, ""];
		};
		[_email] call _addSelectedMailTarget;
	};
} forEach _userModules;

if (_selectedMailTargets isNotEqualTo []) then {
	private _knownProfileTypes = [QGVAR(mobileProfile), QGVAR(assignMobileProfile)];
	private _knownProfileModules = ((allMissionObjects "Logic") + (allMissionObjects "Module_F")) select {typeOf _x in _knownProfileTypes};
	_knownProfileModules = _knownProfileModules arrayIntersect _knownProfileModules;
	private _computers = [] call FUNC(getRegisteredComputers);

	{
		_x params ["_selectedEmail", "_selectedKey"];
		private _from = [_counterpart, _selectedEmail] select (_direction isEqualTo "outbox");
		private _to = [_selectedEmail, _counterpart] select (_direction isEqualTo "outbox");
		private _senderAddress = toLowerANSI ([_from] call CBA_fnc_trim);
		private _recipientAddress = toLowerANSI ([_to] call CBA_fnc_trim);
		private _ccAddresses = [_cc] call _splitAddresses;

		["Modules", "Add Mail resolving address copies", createHashMapFromArray [
			["module", _logic],
			["selectedEmail", _selectedEmail],
			["from", _from],
			["to", _to],
			["cc", _cc],
			["computerCount", count _computers],
			["profileModuleCount", count _knownProfileModules]
		]] call FUNC(debugLog);

		{
			private _computer = _x;
			private _data = _computer getVariable [QGVAR(data), createHashMap];
			private _users = (_data getOrDefault ["users", []]) select {_x isEqualType createHashMap};
			{
				private _user = _x;
				private _username = _user getOrDefault ["username", ""];
				private _addresses = [_user] call _userAddresses;
				if (_username isNotEqualTo "" && {_addresses isNotEqualTo []}) then {
					if (_senderAddress in _addresses) then {
						private _sourceKey = format ["%1:%2:%3:outbox", _sourceModule, _selectedKey, _senderAddress];
						[_computer, _username, "outbox", _to, _cc, _subject, _body, _date, _time, _attachment, _attachmentDescription, _recipientRead, _senderRead, _ccRead, _sourceKey, false] call FUNC(seedMail);
					};
					if (_recipientAddress in _addresses) then {
						private _sourceKey = format ["%1:%2:%3:inbox", _sourceModule, _selectedKey, _recipientAddress];
						[_computer, _username, "inbox", _from, _cc, _subject, _body, _date, _time, _attachment, _attachmentDescription, _recipientRead, _senderRead, _ccRead, _sourceKey, false] call FUNC(seedMail);
					};
					if (_addresses findIf {_x in _ccAddresses} >= 0) then {
						private _ccAddress = (_addresses select {_x in _ccAddresses}) param [0, ""];
						private _sourceKey = format ["%1:%2:%3:cc", _sourceModule, _selectedKey, _ccAddress];
						[_computer, _username, "inbox", _from, _cc, _subject, _body, _date, _time, _attachment, _attachmentDescription, _ccRead, _senderRead, _ccRead, _sourceKey, false] call FUNC(seedMail);
					};
				};
			} forEach _users;
		} forEach _computers;

		{
			private _profileModule = _x;
			private _profile = _profileModule getVariable [QGVAR(mobileProfileConfig), createHashMap];
			if (_profile isEqualType createHashMap) then {
				private _profileId = _profile getOrDefault ["id", _profileModule getVariable [QGVAR(mobileProfileId), "mobile_profile"]];
				private _addresses = [_profile] call _profileAddresses;
				if (_senderAddress in _addresses) then {
					[_profileModule, _profile, _profileId, _senderAddress, "outbox", _to, _senderRead, _selectedKey] call _seedProfileMail;
				};
				if (_recipientAddress in _addresses) then {
					[_profileModule, _profile, _profileId, _recipientAddress, "inbox", _from, _recipientRead, _selectedKey] call _seedProfileMail;
				};
				if (_addresses findIf {_x in _ccAddresses} >= 0) then {
					private _ccAddress = (_addresses select {_x in _ccAddresses}) param [0, ""];
					[_profileModule, _profile, _profileId, _ccAddress, "inbox", _from, _ccRead, _selectedKey] call _seedProfileMail;
				};
			};
		} forEach _knownProfileModules;
	} forEach _selectedMailTargets;
};

if (!is3DEN) then {
	deleteVehicle _logic;
};

true
