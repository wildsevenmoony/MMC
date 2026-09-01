#include "..\..\script_component.hpp"

/*
 * Author: Moony
 * Resolves explicit contacts and side-discovery settings for a Mail or Messenger user.
 *
 * Arguments:
 * 0: Current computer or mobile object <OBJECT>
 * 1: Active user <HASHMAP>
 * 2: Optional own Messenger identity <HASHMAP>
 *
 * Return Value:
 * Contact settings <HASHMAP>
 */

params [
	["_current", objNull, [objNull]],
	["_activeUser", createHashMap, [createHashMap]],
	["_ownIdentity", createHashMap, [createHashMap]]
];

if (count _ownIdentity == 0) then {
	_ownIdentity = if (count _activeUser > 0) then {
		[_current, _activeUser] call FUNC(getMessengerIdentityForUser)
	} else {
		[_current] call FUNC(getMessengerIdentity)
	};
};

private _settings = createHashMapFromArray [
	["hasRules", false],
	["explicitRefs", []],
	["scope", "settings"],
	["excludeCivilians", true]
];

if (count _ownIdentity == 0) exitWith {_settings};
if !(GVAR(contactRules) isEqualType []) then {
	GVAR(contactRules) = [];
};

private _explicitRefs = [];
private _explicitSignatures = [];
private _scopeRank = 0;
private _excludeCivilians = true;
private _hasRules = false;

{
	if (_x isEqualType createHashMap) then {
		private _rule = _x;
		private _owners = _rule getOrDefault ["owners", []];
		private _ownerMatched = (_owners findIf {
			[_ownIdentity, _x] call FUNC(contactIdentityMatchesRef)
		}) >= 0;

		if (_ownerMatched) then {
			_hasRules = true;

			if (_rule getOrDefault ["addSyncedContacts", true]) then {
				{
					private _signature = str _x;
					if !(_signature in _explicitSignatures) then {
						_explicitRefs pushBack _x;
						_explicitSignatures pushBack _signature;
					};
				} forEach (_rule getOrDefault ["contacts", []]);
			};

			if (_rule getOrDefault ["showFriendlyContacts", false]) then {
				_scopeRank = _scopeRank max 2;
			} else {
				if (_rule getOrDefault ["showSideContacts", false]) then {
					_scopeRank = _scopeRank max 1;
				};
			};
			if !(_rule getOrDefault ["excludeCivilians", true]) then {
				_excludeCivilians = false;
			};
		};
	};
} forEach GVAR(contactRules);

if (_hasRules) then {
	_settings set ["hasRules", true];
	_settings set ["explicitRefs", _explicitRefs];
	_settings set ["scope", ["manual", "ownSide", "friendly"] select _scopeRank];
	_settings set ["excludeCivilians", _excludeCivilians];
};

["Contacts", "Resolved contact settings", createHashMapFromArray [
	["hasRules", _settings getOrDefault ["hasRules", false]],
	["scope", _settings getOrDefault ["scope", "settings"]],
	["explicitRefs", count (_settings getOrDefault ["explicitRefs", []])],
	["excludeCivilians", _settings getOrDefault ["excludeCivilians", true]],
	["own", [
		_ownIdentity getOrDefault ["name", ""],
		_ownIdentity getOrDefault ["email", ""],
		_ownIdentity getOrDefault ["id", ""]
	]]
]] call FUNC(debugLog);

_settings
