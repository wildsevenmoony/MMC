/*
 * Author: Moony
 * Eden and Zeus module classes for configuring MMC computers.
 */

#define MMC_DEVICE_ATTRIBUTES(DEFAULT_SYSTEM,DEFAULT_USER,DEFAULT_EMAIL) \
	class Attributes { \
		class GVAR(poweredOn) { \
			property = QGVAR(poweredOn); \
			displayName = "Starts Powered On"; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(loginRequired) { \
			property = QGVAR(loginRequired); \
			displayName = "Login Screen"; \
			tooltip = "If disabled, this device opens directly to the desktop of the configured user."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "false"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(closedSystem) { \
			property = QGVAR(closedSystem); \
			displayName = "Closed System"; \
			tooltip = "Closed systems only allow users explicitly configured on this device."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(systemName) { \
			property = QGVAR(systemName); \
			displayName = "System Name"; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = DEFAULT_SYSTEM; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(userName) { \
			property = QGVAR(userName); \
			displayName = "Username"; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = DEFAULT_USER; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(userPassword) { \
			property = QGVAR(userPassword); \
			displayName = "Password"; \
			tooltip = "Leave empty to allow login with an empty password field."; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = "''"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(mobileLockCode) { \
			property = QGVAR(mobileLockCode); \
			displayName = "Lock Code"; \
			tooltip = "Numeric code required on the mobile lock screen. Leave empty to let any entry, including no entry, unlock the device."; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = "''"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(hackFailureCode) { \
			property = QGVAR(hackFailureCode); \
			displayName = "On Hack Failed"; \
			tooltip = "Optional SQF executed on the server after a hack against this placed device fails. Params: [target, hacker, mode, username, user, lockoutUntil, lockoutDuration, source]."; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = "''"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(userEmail) { \
			property = QGVAR(userEmail); \
			displayName = "E-Mail Address"; \
			tooltip = "Mail addressed to this value appears in this device user's inbox."; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = DEFAULT_EMAIL; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(messengerName) { \
			property = QGVAR(messengerName); \
			displayName = "Messenger Username"; \
			tooltip = "Display name shown in the Messenger app. Leave empty to use the configured username."; \
			control = "Edit"; \
			typeName = "STRING"; \
			defaultValue = "''"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(messengerSide) { \
			property = QGVAR(messengerSide); \
			displayName = "Messenger Side"; \
			tooltip = "Side used by the Messenger app when listing devices. Leave on None to hide this placed device from side-filtered contact lists."; \
			control = "Combo"; \
			typeName = "STRING"; \
			defaultValue = "''"; \
			expression = "_this setVariable ['%s', _value, true];"; \
			class Values { \
				class None {name = "None"; value = "";}; \
				class BLUFOR {name = "BLUFOR"; value = "west";}; \
				class OPFOR {name = "OPFOR"; value = "east";}; \
				class Independent {name = "Independent"; value = "guer";}; \
				class Civilian {name = "Civilian"; value = "civ";}; \
			}; \
		}; \
		class GVAR(userTheme) { \
			property = QGVAR(userTheme); \
			displayName = "Theme"; \
			tooltip = "Preset layout and desktop background for this device user. Default uses the client's CBA Default Theme."; \
			control = "Combo"; \
			typeName = "STRING"; \
			defaultValue = "'default'"; \
			expression = "_this setVariable ['%s', _value, true];"; \
			class Values { \
				class Default {name = "Default"; value = "default";}; \
				class NATO {name = "NATO"; value = "nato";}; \
				class CSAT {name = "CSAT"; value = "csat";}; \
				class AAF {name = "AAF"; value = "aaf";}; \
			}; \
		}; \
		class GVAR(appFilesEnabled) { \
			property = QGVAR(appFilesEnabled); \
			displayName = "Files App"; \
			tooltip = "If disabled, the Files app is hidden on this device."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(appMailEnabled) { \
			property = QGVAR(appMailEnabled); \
			displayName = "Mail App"; \
			tooltip = "If disabled, the Mail app is hidden on this device."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(appMessagesEnabled) { \
			property = QGVAR(appMessagesEnabled); \
			displayName = "Messenger App"; \
			tooltip = "If disabled, the Messenger app is hidden on this device."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
		class GVAR(appNotesEnabled) { \
			property = QGVAR(appNotesEnabled); \
			displayName = "Notes App"; \
			tooltip = "If disabled, the Notes app is hidden on this device."; \
			control = "Checkbox"; \
			typeName = "BOOL"; \
			defaultValue = "true"; \
			expression = "_this setVariable ['%s', _value, true];"; \
		}; \
	}

class CfgVehicles {
	class Land_MobilePhone_smart_F;
	class Land_Tablet_01_F;
	class Land_Tablet_02_F;
	class Land_Tablet_02_black_F;
	class Land_Tablet_02_sand_F;
	class Logic;
	class Module_F: Logic {
		class AttributesBase {
			class Checkbox;
			class Combo;
			class Edit;
			class ModuleDescription;
		};
		class ModuleDescription;
	};

	class GVAR(deviceSmartphone): Land_MobilePhone_smart_F {
		author = "Moony";
		displayName = "MMC Smartphone";
		editorCategory = "EdCat_Things";
		editorPreview = "\A3\EditorPreviews_F\Data\CfgVehicles\Land_MobilePhone_smart_F.jpg";
		editorSubcategory = QGVAR(Devices);
		scope = 2;
		scopeCurator = 2;
		vehicleClass = "Items";

		MMC_DEVICE_ATTRIBUTES("'MMC Smartphone'","'operator'","'operator@mmcsystems.com'");
	};

	class GVAR(deviceRuggedTabletBlack): Land_Tablet_02_black_F {
		author = "Moony";
		displayName = "MMC Rugged Tablet (Black)";
		editorCategory = "EdCat_Things";
		editorPreview = "\A3\EditorPreviews_F_Enoch\Data\CfgVehicles\Land_Tablet_02_black_F.jpg";
		editorSubcategory = QGVAR(Devices);
		scope = 2;
		scopeCurator = 2;
		vehicleClass = "Items";

		MMC_DEVICE_ATTRIBUTES("'MMC Rugged Tablet'","'operator'","'operator@mmcsystems.com'");
	};

	class GVAR(deviceRuggedTabletGreen): Land_Tablet_02_F {
		author = "Moony";
		displayName = "MMC Rugged Tablet (Green)";
		editorCategory = "EdCat_Things";
		editorPreview = "\A3\EditorPreviews_F\Data\CfgVehicles\Land_Tablet_02_F.jpg";
		editorSubcategory = QGVAR(Devices);
		scope = 2;
		scopeCurator = 2;
		vehicleClass = "Items";

		MMC_DEVICE_ATTRIBUTES("'MMC Rugged Tablet'","'operator'","'operator@mmcsystems.com'");
	};

	class GVAR(deviceRuggedTabletSand): Land_Tablet_02_sand_F {
		author = "Moony";
		displayName = "MMC Rugged Tablet (Sand)";
		editorCategory = "EdCat_Things";
		editorPreview = "\A3\EditorPreviews_F_Enoch\Data\CfgVehicles\Land_Tablet_02_sand_F.jpg";
		editorSubcategory = QGVAR(Devices);
		scope = 2;
		scopeCurator = 2;
		vehicleClass = "Items";

		MMC_DEVICE_ATTRIBUTES("'MMC Rugged Tablet'","'operator'","'operator@mmcsystems.com'");
	};

	class GVAR(deviceTablet): Land_Tablet_01_F {
		author = "Moony";
		displayName = "MMC Tablet";
		editorCategory = "EdCat_Things";
		editorPreview = "\A3\EditorPreviews_F\Data\CfgVehicles\Land_Tablet_01_F.jpg";
		editorSubcategory = QGVAR(Devices);
		scope = 2;
		scopeCurator = 2;
		vehicleClass = "Items";

		MMC_DEVICE_ATTRIBUTES("'MMC Tablet'","'operator'","'operator@mmcsystems.com'");
	};

	class GVAR(registerComputer): Module_F {
		category = QGVAR(Modules);
		displayName = "Register Computer";
		function = QFUNC(registerComputerModule);
		functionPriority = 10;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(registerComputerGeneralCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Computer";
				description = "";
			};

			class GVAR(poweredOn): Checkbox {
				property = QGVAR(poweredOn);
				displayName = "Starts Powered On";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(loginRequired): Checkbox {
				property = QGVAR(loginRequired);
				displayName = "Login Screen";
				tooltip = "If disabled, the computer automatically opens the desktop of the first directly synced Add User module. Additional direct users are ignored for this computer.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(closedSystem): Checkbox {
				property = QGVAR(closedSystem);
				displayName = "Closed System";
				tooltip = "Closed systems only allow users explicitly added to this computer. Open systems can use globally registered mission users.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(systemName): Edit {
				property = QGVAR(systemName);
				displayName = "System Name";
				typeName = "STRING";
				defaultValue = "'MMC Workstation'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(registerComputerHackingCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Hacking";
				description = "";
			};

			class GVAR(hackFailureCode): Edit {
				property = QGVAR(hackFailureCode);
				displayName = "On Hack Failed";
				tooltip = "Optional SQF executed on the server after a hack against this computer fails. Params: [target, hacker, mode, username, user, lockoutUntil, lockoutDuration, source].";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(registerComputerAppsCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Apps";
				description = "";
			};

			class GVAR(appFilesEnabled): Checkbox {
				property = QGVAR(appFilesEnabled);
				displayName = "Files App";
				tooltip = "If disabled, the Files app is hidden for every user on this computer.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMailEnabled): Checkbox {
				property = QGVAR(appMailEnabled);
				displayName = "Mail App";
				tooltip = "If disabled, the Mail app is hidden for every user on this computer.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMessagesEnabled): Checkbox {
				property = QGVAR(appMessagesEnabled);
				displayName = "Messenger App";
				tooltip = "If disabled, the Messenger app is hidden for every user on this computer.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appNotesEnabled): Checkbox {
				property = QGVAR(appNotesEnabled);
				displayName = "Notes App";
				tooltip = "If disabled, the Notes app is hidden for every user on this computer.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync any object to this module to make it an MMC computer. Optionally sync Add User and content modules for direct computer setup.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any laptop, PC, object, Add User module, or MMC content module to this module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {"AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(customLayout), QGVAR(modifyDesktop), QGVAR(addTextFile), QGVAR(addPicture), QGVAR(addAudio), QGVAR(addMail), QGVAR(addNote), QGVAR(addMessengerConversation), QGVAR(addContact), QGVAR(addCustomApp)};
			};
		};
	};

	class GVAR(mobileProfile): Module_F {
		category = QGVAR(Modules);
		displayName = "Mobile: Profile";
		function = QFUNC(mobileProfileModule);
		functionPriority = 20;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(mobileProfileAssignmentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Assignment";
				description = "Sync playable or AI units here for the normal slot-based workflow. Content modules synced here seed the profile.";
			};

			class GVAR(mobileProfileGiveDevice): Checkbox {
				property = QGVAR(mobileProfileGiveDevice);
				displayName = "Add Device to Synced Units";
				tooltip = "If enabled, synced units receive the chosen MMC mobile device item at mission start. The profile also applies to personal MMC devices they take from an arsenal later.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileDevice): Combo {
				property = QGVAR(mobileProfileDevice);
				displayName = "Device to Add";
				tooltip = "Device item added to synced units when Add Device to Synced Units is enabled. This does not restrict the profile unless Advanced Selectors are enabled below.";
				typeName = "STRING";
				defaultValue = "'MMC_main_smartphone'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Smartphone {name = "Smartphone"; value = QGVAR(smartphone);};
					class RuggedBlack {name = "Rugged Tablet (Black)"; value = QGVAR(ruggedTabletBlack);};
					class RuggedGreen {name = "Rugged Tablet (Green)"; value = QGVAR(ruggedTabletGreen);};
					class RuggedSand {name = "Rugged Tablet (Sand)"; value = QGVAR(ruggedTabletSand);};
					class Tablet {name = "Tablet"; value = QGVAR(tablet);};
				};
			};

			class GVAR(mobileProfileIdentityCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Identity and Mail";
				description = "Defines how this device profile appears to Mail, Messenger, and the mobile lock screen.";
			};

			class GVAR(mobileProfileEmail): Edit {
				property = QGVAR(mobileProfileEmail);
				displayName = "E-Mail Address";
				tooltip = "Primary mobile e-mail address for this profile. Leave empty to use PLAYERNAME@mmcsystems.com or the configured Player E-Mail Domain.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileEmailDomain): Edit {
				property = QGVAR(mobileProfileEmailDomain);
				displayName = "Player E-Mail Domain";
				tooltip = "Optional domain used when E-Mail Address is empty, e.g. @aaf.ass or ion.com. The actual address becomes PLAYERNAME@domain.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileAliases): Edit {
				property = QGVAR(mobileProfileAliases);
				displayName = "Link E-Mail to Profile";
				tooltip = "Optional comma-separated e-mail addresses linked to the same mobile profile, e.g. overlord@mmcsystems.com,bravo1-4@aaf.ass.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileLockCode): Edit {
				property = QGVAR(mobileLockCode);
				displayName = "Lock Code";
				tooltip = "Numeric code required on the mobile lock screen for devices matching this profile. Leave empty to let any entry, including no entry, unlock the device.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(hackFailureCode): Edit {
				property = QGVAR(hackFailureCode);
				displayName = "On Hack Failed";
				tooltip = "Optional SQF executed on the server after a hack against a device using this profile fails. Params: [target, hacker, mode, username, user, lockoutUntil, lockoutDuration, source].";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerName): Edit {
				property = QGVAR(messengerName);
				displayName = "Messenger Username";
				tooltip = "Display name shown in Messenger for devices using this profile. Leave empty to use the player or synced unit name.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileAppearanceCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Appearance";
				description = "Sets the profile's default mobile look. Synced Layout modules can override this with full layout presets or custom colors.";
			};

			class GVAR(mobileProfileTheme): Combo {
				property = QGVAR(mobileProfileTheme);
				displayName = "Theme";
				tooltip = "Preset theme for users matching this mobile profile. A synced Layout module can override this with custom colors/background.";
				typeName = "STRING";
				defaultValue = "'default'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Default {name = "Default"; value = "default";};
					class NATO {name = "NATO"; value = "nato";};
					class CSAT {name = "CSAT"; value = "csat";};
					class AAF {name = "AAF"; value = "aaf";};
				};
			};

			class GVAR(mobileProfileAppsCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Apps";
				description = "Controls visible standard apps. Sync MMC: Add Custom App modules here for scripted custom apps.";
			};

			class GVAR(appFilesEnabled): Checkbox {
				property = QGVAR(appFilesEnabled);
				displayName = "Files App";
				tooltip = "If disabled, the Files app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMailEnabled): Checkbox {
				property = QGVAR(appMailEnabled);
				displayName = "Mail App";
				tooltip = "If disabled, the Mail app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMessagesEnabled): Checkbox {
				property = QGVAR(appMessagesEnabled);
				displayName = "Messenger App";
				tooltip = "If disabled, the Messenger app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appNotesEnabled): Checkbox {
				property = QGVAR(appNotesEnabled);
				displayName = "Notes App";
				tooltip = "If disabled, the Notes app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileAdvancedCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Advanced Matching";
				description = "Enable these fields only for broad or rule-based profiles. With no synced units and this disabled, the profile intentionally matches nobody.";
			};

			class GVAR(mobileProfileUseAdvancedSelectors): Checkbox {
				property = QGVAR(mobileProfileUseAdvancedSelectors);
				displayName = "Use Advanced Selectors";
				tooltip = "Enable rule-based matching by side, faction, UID, unit class, item class, device id, and similar selectors. Leave disabled for normal synced-unit profiles.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileId): Edit {
				property = QGVAR(mobileProfileId);
				displayName = "Profile ID";
				tooltip = "Optional script-safe profile id. Leave empty for an automatic id. If another profile uses the same id, the later one replaces it.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfilePriority): Edit {
				property = QGVAR(mobileProfilePriority);
				displayName = "Priority";
				tooltip = "Profiles stack from low to high priority. Synced-unit profiles default high enough to override broad fallback profiles.";
				typeName = "NUMBER";
				defaultValue = "100";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileSource): Combo {
				property = QGVAR(mobileProfileSource);
				displayName = "Device Source";
				tooltip = "Personal means arsenal/inventory devices. Picked Up means physical MMC devices picked up from the world. For PvP, Personal is usually safest.";
				typeName = "STRING";
				defaultValue = "'personal'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Personal {name = "Personal / Arsenal"; value = "personal";};
					class Picked {name = "Picked Up Placed Device"; value = "picked";};
					class Both {name = "Both"; value = "both";};
				};
			};

			class GVAR(mobileProfileSide): Combo {
				property = QGVAR(mobileProfileSide);
				displayName = "Side";
				tooltip = "Optional side selector. Leave on Any to allow all sides that match the other advanced selector fields.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Any {name = "Any"; value = "";};
					class BLUFOR {name = "BLUFOR"; value = "west";};
					class OPFOR {name = "OPFOR"; value = "east";};
					class Independent {name = "Independent"; value = "guer";};
					class Civilian {name = "Civilian"; value = "civ";};
				};
			};

			class GVAR(mobileProfileItemClasses): Edit {
				property = QGVAR(mobileProfileItemClasses);
				displayName = "Item Classes";
				tooltip = "Optional comma-separated MMC inventory item classes, e.g. MMC_main_ruggedTabletGreen. Leave empty for any MMC mobile item.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileDeviceIds): Edit {
				property = QGVAR(mobileProfileDeviceIds);
				displayName = "Device IDs";
				tooltip = "Optional comma-separated MMC device ids: smartphone, ruggedTabletBlack, ruggedTabletGreen, ruggedTabletSand, tablet.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileUIDs): Edit {
				property = QGVAR(mobileProfileUIDs);
				displayName = "Player UIDs";
				tooltip = "Optional comma-separated Steam UIDs. Useful for very specific device profiles.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfilePlayerNames): Edit {
				property = QGVAR(mobileProfilePlayerNames);
				displayName = "Player Names";
				tooltip = "Optional comma-separated player profile names. UIDs or unit variable names are usually safer for dedicated servers.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileUnitVars): Edit {
				property = QGVAR(mobileProfileUnitVars);
				displayName = "Unit Variable Names";
				tooltip = "Optional comma-separated unit variable names, e.g. bravo_1_4, aaf_drone_operator.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileUnitClasses): Edit {
				property = QGVAR(mobileProfileUnitClasses);
				displayName = "Unit Classes";
				tooltip = "Optional comma-separated unit class names.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileFactions): Edit {
				property = QGVAR(mobileProfileFactions);
				displayName = "Factions";
				tooltip = "Optional comma-separated faction class names.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileGroups): Edit {
				property = QGVAR(mobileProfileGroups);
				displayName = "Group IDs";
				tooltip = "Optional comma-separated group IDs as returned by groupId.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Registers one MMC mobile profile. Sync units for normal slot assignment, or enable Advanced Selectors for side, faction, UID, item, or source rules. Sync content modules to enrich this profile.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise playable/AI units for assignment, and optionally synchronise Layout, Modify Desktop, Add Text File, Add Picture, Add Audio, Add Mail, Add Note, Add Messenger Conversation, Add Contact, or Add Custom App modules."};
				position = 0;
				direction = 0;
				optional = 1;
				duplicate = 1;
				synced[] = {"AnyBrain", QGVAR(customLayout), QGVAR(modifyDesktop), QGVAR(addTextFile), QGVAR(addPicture), QGVAR(addAudio), QGVAR(addMail), QGVAR(addNote), QGVAR(addMessengerConversation), QGVAR(addContact), QGVAR(addCustomApp)};
			};
		};
	};

	class GVAR(assignMobileProfile): Module_F {
		category = QGVAR(Modules);
		displayName = "Mobile: Assign Profile (Legacy)";
		function = QFUNC(assignMobileProfileModule);
		functionPriority = 20;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 1;

		class Attributes: AttributesBase {
			class GVAR(assignMobileProfileDeviceCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Device";
				description = "";
			};

			class GVAR(assignMobileProfileGiveDevice): Checkbox {
				property = QGVAR(assignMobileProfileGiveDevice);
				displayName = "Add Device";
				tooltip = "If enabled, the selected synced units receive the chosen MMC mobile device item at mission start.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(assignMobileProfileDevice): Combo {
				property = QGVAR(assignMobileProfileDevice);
				displayName = "Device";
				tooltip = "Device item to add when Add Device is enabled. The assigned profile applies to personal MMC mobile devices the synced unit carries, including devices taken from an arsenal later.";
				typeName = "STRING";
				defaultValue = "'MMC_main_smartphone'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Smartphone {name = "Smartphone"; value = QGVAR(smartphone);};
					class RuggedBlack {name = "Rugged Tablet (Black)"; value = QGVAR(ruggedTabletBlack);};
					class RuggedGreen {name = "Rugged Tablet (Green)"; value = QGVAR(ruggedTabletGreen);};
					class RuggedSand {name = "Rugged Tablet (Sand)"; value = QGVAR(ruggedTabletSand);};
					class Tablet {name = "Tablet"; value = QGVAR(tablet);};
				};
			};

			class GVAR(assignMobileProfileIdentityCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Identity and Mail";
				description = "";
			};

			class GVAR(assignMobileProfileEmail): Edit {
				property = QGVAR(assignMobileProfileEmail);
				displayName = "E-Mail Address";
				tooltip = "Primary mobile e-mail address for the synced unit. Leave empty to use PLAYERNAME@mmcsystems.com or the configured Player E-Mail Domain.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileEmailDomain): Edit {
				property = QGVAR(mobileProfileEmailDomain);
				displayName = "Player E-Mail Domain";
				tooltip = "Optional domain used when the E-Mail Address is empty, e.g. @aaf.ass or ion.com. The actual address becomes PLAYERNAME@domain.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileProfileAliases): Edit {
				property = QGVAR(mobileProfileAliases);
				displayName = "Link E-Mail to Profile";
				tooltip = "Optional comma-separated e-mail addresses linked to the same mobile profile, e.g. overlord@mmcsystems.com,bravo1-4@aaf.ass.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mobileLockCode): Edit {
				property = QGVAR(mobileLockCode);
				displayName = "Lock Code";
				tooltip = "Numeric code required on the mobile lock screen for this assigned profile. Leave empty to let any entry, including no entry, unlock the device.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(hackFailureCode): Edit {
				property = QGVAR(hackFailureCode);
				displayName = "On Hack Failed";
				tooltip = "Optional SQF executed on the server after a hack against a device using this assigned profile fails. Params: [target, hacker, mode, username, user, lockoutUntil, lockoutDuration, source].";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerName): Edit {
				property = QGVAR(messengerName);
				displayName = "Messenger Username";
				tooltip = "Display name shown in Messenger for this assigned mobile profile. Leave empty to use the synced unit's name.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(assignMobileProfileAppearanceCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Appearance";
				description = "";
			};

			class GVAR(mobileProfileTheme): Combo {
				property = QGVAR(mobileProfileTheme);
				displayName = "Theme";
				tooltip = "Preset theme for this assigned mobile profile. A synced Layout module can override this with custom colors/background.";
				typeName = "STRING";
				defaultValue = "'default'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Default {name = "Default"; value = "default";};
					class NATO {name = "NATO"; value = "nato";};
					class CSAT {name = "CSAT"; value = "csat";};
					class AAF {name = "AAF"; value = "aaf";};
				};
			};

			class GVAR(assignMobileProfileAppsCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Apps";
				description = "Controls visible standard apps. Sync MMC: Add Custom App modules here for scripted custom apps.";
			};

			class GVAR(appFilesEnabled): Checkbox {
				property = QGVAR(appFilesEnabled);
				displayName = "Files App";
				tooltip = "If disabled, the Files app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMailEnabled): Checkbox {
				property = QGVAR(appMailEnabled);
				displayName = "Mail App";
				tooltip = "If disabled, the Mail app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMessagesEnabled): Checkbox {
				property = QGVAR(appMessagesEnabled);
				displayName = "Messenger App";
				tooltip = "If disabled, the Messenger app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appNotesEnabled): Checkbox {
				property = QGVAR(appNotesEnabled);
				displayName = "Notes App";
				tooltip = "If disabled, the Notes app is hidden for players matching this profile.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(assignMobileProfileAdvancedCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Advanced";
				description = "";
			};

			class GVAR(assignMobileProfilePriority): Edit {
				property = QGVAR(assignMobileProfilePriority);
				displayName = "Priority";
				tooltip = "Optional override priority. Higher values are applied after broad Mobile Profile modules.";
				typeName = "NUMBER";
				defaultValue = "100";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(assignMobileProfileId): Edit {
				property = QGVAR(assignMobileProfileId);
				displayName = "Profile ID";
				tooltip = "Optional unique profile id. Leave empty unless another script needs a stable id.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync playable or AI units to assign their personal MMC mobile profile. Sync Layout, Modify Desktop, Add Text File, Add Picture, Add Audio, Add Mail, Add Note, Add Messenger Conversation, or Add Custom App modules to enrich that profile.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise playable or AI units. Optional content modules can be synced to this module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {"AnyBrain", QGVAR(customLayout), QGVAR(modifyDesktop), QGVAR(addTextFile), QGVAR(addPicture), QGVAR(addAudio), QGVAR(addMail), QGVAR(addNote), QGVAR(addMessengerConversation), QGVAR(addCustomApp)};
			};
		};
	};

	class GVAR(addUser): Module_F {
		category = QGVAR(Modules);
		displayName = "Computer: Add User";
		function = QFUNC(addUserModule);
		functionPriority = 20;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(addUserLoginCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Login";
				description = "";
			};

			class GVAR(userName): Edit {
				property = QGVAR(userName);
				displayName = "Username";
				typeName = "STRING";
				defaultValue = "'operator'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(userPassword): Edit {
				property = QGVAR(userPassword);
				displayName = "Password";
				tooltip = "Leave empty to allow login with an empty password field.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(addUserHackingCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Hacking";
				description = "";
			};

			class GVAR(hackFailureCode): Edit {
				property = QGVAR(hackFailureCode);
				displayName = "On Hack Failed";
				tooltip = "Optional SQF executed on the server after a hack against this user fails. Params: [target, hacker, mode, username, user, lockoutUntil, lockoutDuration, source].";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(addUserMailCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Mail and Messenger";
				description = "";
			};

			class GVAR(userEmail): Edit {
				property = QGVAR(userEmail);
				displayName = "E-Mail Address";
				tooltip = "Mail addressed to this value appears in this user's inbox.";
				typeName = "STRING";
				defaultValue = "'operator@mmcsystems.com'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(addressBook): Edit {
				property = QGVAR(addressBook);
				displayName = "Address Book";
				tooltip = "Optional mission-made address book entries. Use comma or semicolon separated e-mail addresses, optionally as Name <address@example.com>.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerName): Edit {
				property = QGVAR(messengerName);
				displayName = "Messenger Username";
				tooltip = "Display name shown in Messenger while this user is logged in. Leave empty to use Username.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerSide): Combo {
				property = QGVAR(messengerSide);
				displayName = "Messenger Side";
				tooltip = "Side used by Messenger while this user is logged in. Auto derives the side from the selected theme. Use Hidden to keep this user out of contact lists.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Auto {name = "Auto (Theme)"; value = "";};
					class BLUFOR {name = "BLUFOR"; value = "west";};
					class OPFOR {name = "OPFOR"; value = "east";};
					class Independent {name = "Independent"; value = "guer";};
					class Civilian {name = "Civilian"; value = "civ";};
					class Hidden {name = "Hidden"; value = "hidden";};
				};
			};

			class GVAR(addUserAppearanceCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Appearance";
				description = "";
			};

			class GVAR(userTheme): Combo {
				property = QGVAR(userTheme);
				displayName = "Theme";
				tooltip = "Preset layout and desktop background for this user. Default uses the client's CBA Default Theme.";
				typeName = "STRING";
				defaultValue = "'default'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Default {name = "Default"; value = "default";};
					class NATO {name = "NATO"; value = "nato";};
					class CSAT {name = "CSAT"; value = "csat";};
					class AAF {name = "AAF"; value = "aaf";};
				};
			};

			class GVAR(addUserAppsCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Apps";
				description = "";
			};

			class GVAR(appFilesEnabled): Checkbox {
				property = QGVAR(appFilesEnabled);
				displayName = "Files App";
				tooltip = "If disabled, the Files app is hidden while this user is logged in.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMailEnabled): Checkbox {
				property = QGVAR(appMailEnabled);
				displayName = "Mail App";
				tooltip = "If disabled, the Mail app is hidden while this user is logged in.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appMessagesEnabled): Checkbox {
				property = QGVAR(appMessagesEnabled);
				displayName = "Messenger App";
				tooltip = "If disabled, the Messenger app is hidden while this user is logged in.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(appNotesEnabled): Checkbox {
				property = QGVAR(appNotesEnabled);
				displayName = "Notes App";
				tooltip = "If disabled, the Notes app is hidden while this user is logged in.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync an MMC computer object or Register Computer module to add a login user to that computer. If no target is synced, the user is added to all registered MMC computers.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any registered MMC computer object or Register Computer module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {"AnyStaticObject", "AnyVehicle", QGVAR(registerComputer)};
			};
		};
	};

	class GVAR(addContact): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Contact";
		function = QFUNC(addContactModule);
		functionPriority = 35;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(addContactExplicitCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Explicit Contacts";
				description = "";
			};

			class GVAR(contactAddSyncedContacts): Checkbox {
				property = QGVAR(contactAddSyncedContacts);
				displayName = "Add Synced Contacts";
				tooltip = "If enabled, every synced contact-capable unit, Add User module, Mobile Profile module, or placed MMC device becomes an explicit Mail and Messenger contact for the others synced here.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(addContactDiscoveryCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Side Discovery";
				description = "";
			};

			class GVAR(contactShowSideContacts): Checkbox {
				property = QGVAR(contactShowSideContacts);
				displayName = "Show Same-Side Contacts";
				tooltip = "If enabled, users matched by this module also see all Mail and Messenger contacts on their own side.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(contactShowFriendlyContacts): Checkbox {
				property = QGVAR(contactShowFriendlyContacts);
				displayName = "Show Friendly-Side Contacts";
				tooltip = "If enabled, users matched by this module also see Mail and Messenger contacts from friendly sides. This implies same-side visibility.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(contactExcludeCivilians): Checkbox {
				property = QGVAR(contactExcludeCivilians);
				displayName = "Exclude Civilians";
				tooltip = "If enabled, civilian contacts are hidden from non-civilian users when friendly-side discovery is active. Explicit synced contacts still stay visible.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Creates explicit Mail address book and Messenger contacts between synced playable units, Add User modules, Mobile Profile modules, or placed MMC devices. Optional toggles can also enable same-side or friendly-side discovery for matched users.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise playable units, Add User modules, Mobile Profile modules, assigned mobile profiles, or placed MMC mobile/computer objects."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {"CAManBase", "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(customLayout): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Layout";
		function = QFUNC(customLayoutModule);
		functionPriority = 25;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(customLayoutPresetCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Preset";
				description = "";
			};

			class GVAR(customLayoutPreset): Combo {
				property = QGVAR(customLayoutPreset);
				displayName = "Preset";
				tooltip = "Base layout and desktop background preset for the computer. Default uses the client's CBA Default Theme.";
				typeName = "STRING";
				defaultValue = "'default'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Default {name = "Default"; value = "default";};
					class NATO {name = "NATO"; value = "nato";};
					class CSAT {name = "CSAT"; value = "csat";};
					class AAF {name = "AAF"; value = "aaf";};
				};
			};

			class GVAR(customLayoutScreenApplicationCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Screen Application";
				description = "";
			};

			class GVAR(customLayoutApplyScreenTextures): Checkbox {
				property = QGVAR(customLayoutApplyScreenTextures);
				displayName = "Apply Screen Textures";
				tooltip = "If disabled, MMC will not use setObjectTextureGlobal for this layout. Use this for objects that have no usable screen texture selection.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreenSelections): Edit {
				property = QGVAR(customLayoutScreenSelections);
				displayName = "Screen Texture Selections";
				tooltip = "Optional comma-separated setObjectTexture selections, e.g. 0 or 0,1. Leave empty to use MMC's built-in device detection. Unsupported objects are ignored unless this field is filled.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutColorsCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Colors";
				description = "";
			};

			class GVAR(customLayoutUseCustomColors): Checkbox {
				property = QGVAR(customLayoutUseCustomColors);
				displayName = "Custom Color Scheme";
				tooltip = "If enabled, the Preset color scheme is ignored and the custom color fields below are used. Empty or invalid fields fall back to a readable dark base.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutDesktopColor): Edit {
				property = QGVAR(customLayoutDesktopColor);
				displayName = "Desktop Color";
				tooltip = "Hex color, e.g. 0B1320 or #0B1320. Used when Custom Color Scheme is enabled.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutPanelColor): Edit {
				property = QGVAR(customLayoutPanelColor);
				displayName = "Window Color";
				tooltip = "Hex color for content boxes and lists.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutPanelStrongColor): Edit {
				property = QGVAR(customLayoutPanelStrongColor);
				displayName = "Menu Bar Color";
				tooltip = "Hex color for task bars, title bars, and strong panels.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutButtonColor): Edit {
				property = QGVAR(customLayoutButtonColor);
				displayName = "Button Color";
				tooltip = "Hex color for buttons.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutButtonHoverColor): Edit {
				property = QGVAR(customLayoutButtonHoverColor);
				displayName = "Button Hover Color";
				tooltip = "Hex color for hovered buttons.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutAccentColor): Edit {
				property = QGVAR(customLayoutAccentColor);
				displayName = "Accent Color";
				tooltip = "Hex color for progress bars and small highlight elements.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutTextColor): Edit {
				property = QGVAR(customLayoutTextColor);
				displayName = "Text Color";
				tooltip = "Hex color for readable UI text.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutBorderColor): Edit {
				property = QGVAR(customLayoutBorderColor);
				displayName = "Border Color";
				tooltip = "Hex color for button and window outlines.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutDesktopCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Desktop Background";
				description = "";
			};

			class GVAR(customLayoutBackground): Edit {
				property = QGVAR(customLayoutBackground);
				displayName = "Custom Desktop Picture";
				tooltip = "Optional texture path. If filled, this overrides the Preset desktop background while keeping either preset or custom colors.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreenTexturesCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "In-World Screen Textures";
				description = "";
			};

			class GVAR(customLayoutScreen1x1Login): Edit {
				property = QGVAR(customLayoutScreen1x1Login);
				displayName = "Screen 1x1 Login";
				tooltip = "Optional 1024x1024 in-world screen texture for the login state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen1x1Desktop): Edit {
				property = QGVAR(customLayoutScreen1x1Desktop);
				displayName = "Screen 1x1 Desktop";
				tooltip = "Optional 1024x1024 in-world screen texture for the desktop state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen1x1Startup): Edit {
				property = QGVAR(customLayoutScreen1x1Startup);
				displayName = "Screen 1x1 Startup";
				tooltip = "Optional 1024x1024 in-world screen texture for the startup state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen1x1Shutdown): Edit {
				property = QGVAR(customLayoutScreen1x1Shutdown);
				displayName = "Screen 1x1 Shutdown";
				tooltip = "Optional 1024x1024 in-world screen texture for powered-off and shutdown states. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen2x1Login): Edit {
				property = QGVAR(customLayoutScreen2x1Login);
				displayName = "Screen 2x1 Login";
				tooltip = "Optional 1024x512 in-world screen texture for the login state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen2x1Desktop): Edit {
				property = QGVAR(customLayoutScreen2x1Desktop);
				displayName = "Screen 2x1 Desktop";
				tooltip = "Optional 1024x512 in-world screen texture for the desktop state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen2x1Startup): Edit {
				property = QGVAR(customLayoutScreen2x1Startup);
				displayName = "Screen 2x1 Startup";
				tooltip = "Optional 1024x512 in-world screen texture for the startup state. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customLayoutScreen2x1Shutdown): Edit {
				property = QGVAR(customLayoutScreen2x1Shutdown);
				displayName = "Screen 2x1 Shutdown";
				tooltip = "Optional 1024x512 in-world screen texture for powered-off and shutdown states. Leave empty to use the Preset image.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync this module to one or more Register Computer modules, registered computers, or Mobile Profile modules to set their layout/background.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise one or more Register Computer modules, registered MMC computer objects, or Mobile Profile modules."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addTextFile): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Text File";
		function = QFUNC(addTextFileModule);
		functionPriority = 30;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(textFileCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Text File";
				description = "";
			};

			class GVAR(fileName): Edit {
				property = QGVAR(fileName);
				displayName = "File Name";
				typeName = "STRING";
				defaultValue = "'intel.txt'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileContent): Edit {
				property = QGVAR(fileContent);
				displayName = "File Content";
				tooltip = "Structured text is supported, including tags such as <br/> and image tags. Use \\n for line breaks.";
				typeName = "STRING";
				control = "EditMulti5";
				defaultValue = "'Mission intel goes here.'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileScript): Edit {
				property = QGVAR(fileScript);
				displayName = "Building Block Script";
				tooltip = "Optional SQF file called when this text file is opened. The script can use MMC_fnc_addApp... building blocks and receives [computer, activeUser, app, display, file]. Leave empty for normal text.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync an MMC computer object, Register Computer module, Add User module, or Mobile Profile module to add a text file.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any registered MMC computer object, Register Computer module, Add User module, or Mobile Profile module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addPicture): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Picture";
		function = QFUNC(addPictureModule);
		functionPriority = 30;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(pictureFileCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Picture";
				description = "";
			};

			class GVAR(fileName): Edit {
				property = QGVAR(fileName);
				displayName = "Picture Name";
				typeName = "STRING";
				defaultValue = "'picture.paa'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileTexture): Edit {
				property = QGVAR(fileTexture);
				displayName = "Picture Texture";
				tooltip = "Texture path for the picture, e.g. a mission or mod .paa.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileDescription): Edit {
				property = QGVAR(fileDescription);
				displayName = "Picture Description";
				tooltip = "Description shown under the picture in the Files app.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync an MMC computer object, Register Computer module, Add User module, or Mobile Profile module to add a picture to the file browser.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any registered MMC computer object, Register Computer module, Add User module, or Mobile Profile module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addAudio): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Audio";
		function = QFUNC(addAudioModule);
		functionPriority = 30;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(audioFileCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Audio";
				description = "";
			};

			class GVAR(fileName): Edit {
				property = QGVAR(fileName);
				displayName = "Audio Name";
				typeName = "STRING";
				defaultValue = "'audio.ogg'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileSoundClass): Edit {
				property = QGVAR(fileSoundClass);
				displayName = "Audio Classname";
				tooltip = "Classname from CfgSFX or a CfgVehicles sound source. Use CfgSFX for mission or mod audio that must follow the listener and be stoppable.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(fileDescription): Edit {
				property = QGVAR(fileDescription);
				displayName = "Audio Description";
				tooltip = "Optional text shown when this audio file is selected in the Files app.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync an MMC computer object, Register Computer module, Add User module, or Mobile Profile module to add an audio file to the file browser.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any registered MMC computer object, Register Computer module, Add User module, or Mobile Profile module."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addCustomApp): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Custom App";
		function = QFUNC(addCustomAppModule);
		functionPriority = 35;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(customAppCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Custom App";
				description = "";
			};

			class GVAR(customAppScript): Edit {
				property = QGVAR(customAppScript);
				displayName = "Script File";
				tooltip = "Mission or mod SQF file. The script is called locally with [computerOrDevice, player, profileOrConfig] and should add apps with MMC_fnc_addApp.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(customAppPriority): Edit {
				property = QGVAR(customAppPriority);
				displayName = "Priority";
				tooltip = "Lower numbers appear earlier in the launcher. Apps with the same priority keep their registration order.";
				typeName = "NUMBER";
				defaultValue = "100";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync Register Computer modules, registered computer objects, placed MMC mobile devices, or Mobile Profile modules to add a scripted custom app.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise one or more Register Computer modules, registered MMC computer objects, placed MMC mobile devices, or Mobile Profile modules."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addMail): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Mail";
		function = QFUNC(addMailModule);
		functionPriority = 30;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(mailDeliveryCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Delivery";
				description = "";
			};

			class GVAR(mailDirection): Combo {
				property = QGVAR(mailDirection);
				displayName = "Mailbox";
				tooltip = "Inbox means the selected user received this mail. Outbox means the selected user sent this mail.";
				typeName = "STRING";
				defaultValue = "'inbox'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Inbox {name = "Inbox"; value = "inbox";};
					class Outbox {name = "Outbox"; value = "outbox";};
				};
			};

			class GVAR(mailDate): Edit {
				property = QGVAR(mailDate);
				displayName = "Date";
				tooltip = "Mail date in YYYY-MM-DD format. Leave empty or enter an invalid value to use the current mission date.";
				typeName = "STRING";
				defaultValue = "'2026-01-01'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailTime): Edit {
				property = QGVAR(mailTime);
				displayName = "Time";
				tooltip = "Mail time in HH:MM format. Leave empty or enter an invalid value to use the current mission time.";
				typeName = "STRING";
				defaultValue = "'00:00'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailCounterpart): Edit {
				property = QGVAR(mailCounterpart);
				displayName = "From/To";
				tooltip = "If Mailbox is Inbox, this is the sender. If Mailbox is Outbox, this is the recipient.";
				typeName = "STRING";
				defaultValue = "'sender@mmc.local'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailCc): Edit {
				property = QGVAR(mailCc);
				displayName = "CC";
				tooltip = "Optional comma-separated CC e-mail addresses. Existing users receive inbox copies.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailReadStateCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Read State";
				description = "";
			};

			class GVAR(mailRecipientRead): Checkbox {
				property = QGVAR(mailRecipientRead);
				displayName = "Recipient Read";
				tooltip = "Marks the recipient inbox copy as already read.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailSenderRead): Checkbox {
				property = QGVAR(mailSenderRead);
				displayName = "Sender Read";
				tooltip = "Marks the sender outbox copy as already read.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailCcRead): Checkbox {
				property = QGVAR(mailCcRead);
				displayName = "CC Read";
				tooltip = "Marks all matching CC inbox copies as already read.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailContentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Content";
				description = "";
			};

			class GVAR(mailSubject): Edit {
				property = QGVAR(mailSubject);
				displayName = "Subject";
				typeName = "STRING";
				defaultValue = "'Mission Update'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailBody): Edit {
				property = QGVAR(mailBody);
				displayName = "Body";
				tooltip = "Structured text is supported, including tags such as <br/> and image tags. Use \\n for line breaks.";
				typeName = "STRING";
				control = "EditMulti5";
				defaultValue = "'Mail body goes here.'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailAttachmentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Attachment";
				description = "";
			};

			class GVAR(mailAttachment): Edit {
				property = QGVAR(mailAttachment);
				displayName = "Attachment Picture";
				tooltip = "Optional picture texture path. If filled, it must exist and is added to recipient and CC file browsers.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(mailAttachmentDescription): Edit {
				property = QGVAR(mailAttachmentDescription);
				displayName = "Attachment Description";
				tooltip = "Optional description shown under the attached picture in the Files app.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync Add User or Mobile Profile modules to add an email to user inboxes or outboxes. Sync Register Computer modules or computer objects to seed computer-level mail. Matching sender, recipient, and CC users receive mirrored mail copies.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any Add User module, Mobile Profile module, Register Computer module, or registered MMC computer object."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addMessengerConversation): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Messenger Conversation";
		function = QFUNC(addMessengerConversationModule);
		functionPriority = 31;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(messengerDeliveryCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Conversation";
				description = "";
			};

			class GVAR(messengerDirection): Combo {
				property = QGVAR(messengerDirection);
				displayName = "Direction";
				tooltip = "Received means the synced user/profile/device received the message. Sent means it was sent by that synced user/profile/device.";
				typeName = "STRING";
				defaultValue = "'received'";
				expression = "_this setVariable ['%s', _value, true];";

				class Values {
					class Received {name = "Received by Synced User"; value = "received";};
					class Sent {name = "Sent by Synced User"; value = "sent";};
				};
			};

			class GVAR(messengerDate): Edit {
				property = QGVAR(messengerDate);
				displayName = "Date";
				tooltip = "Message date in YYYY-MM-DD format. Leave empty or enter an invalid value to use the current mission date.";
				typeName = "STRING";
				defaultValue = "'2026-01-01'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerTime): Edit {
				property = QGVAR(messengerTime);
				displayName = "Time";
				tooltip = "Message time in HH:MM format. Leave empty or enter an invalid value to use the current mission time.";
				typeName = "STRING";
				defaultValue = "'00:00'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerContactCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Counterpart";
				description = "";
			};

			class GVAR(messengerCounterpartName): Edit {
				property = QGVAR(messengerCounterpartName);
				displayName = "Messenger Name";
				tooltip = "Display name for the other participant. If E-Mail or Username matches an existing MMC identity, that identity will share the same conversation history.";
				typeName = "STRING";
				defaultValue = "'Unknown Contact'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerCounterpartEmail): Edit {
				property = QGVAR(messengerCounterpartEmail);
				displayName = "E-Mail Match";
				tooltip = "Optional e-mail address used to link this entry to an existing MMC user/profile.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerCounterpartUsername): Edit {
				property = QGVAR(messengerCounterpartUsername);
				displayName = "Username Match";
				tooltip = "Optional username used to link this entry to an existing MMC user/profile.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerReadStateCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Read State";
				description = "";
			};

			class GVAR(messengerSenderRead): Checkbox {
				property = QGVAR(messengerSenderRead);
				displayName = "Sender Read";
				tooltip = "Marks the sender side of this pre-authored message as already read.";
				typeName = "BOOL";
				defaultValue = "true";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerRecipientRead): Checkbox {
				property = QGVAR(messengerRecipientRead);
				displayName = "Recipient Read";
				tooltip = "Marks the recipient side of this pre-authored message as already read. Leave disabled to create unread mission-flair messages.";
				typeName = "BOOL";
				defaultValue = "false";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(messengerContentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Content";
				description = "";
			};

			class GVAR(messengerBody): Edit {
				property = QGVAR(messengerBody);
				displayName = "Message";
				tooltip = "Plain text message body. Use Shift + Enter in the in-game Messenger composer for line breaks.";
				typeName = "STRING";
				control = "EditMulti5";
				defaultValue = "'Message body goes here.'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync Add User or Mobile Profile modules to add pre-authored Messenger messages. Sync Register Computer modules or registered computer/device objects to seed messages for their configured users.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any Add User module, Mobile Profile module, Register Computer module, or registered MMC computer/mobile device object."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(addNote): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Add Note";
		function = QFUNC(addNoteModule);
		functionPriority = 31;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(noteContentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Note";
				description = "";
			};

			class GVAR(noteTitle): Edit {
				property = QGVAR(noteTitle);
				displayName = "Name";
				typeName = "STRING";
				defaultValue = "'Personal Note'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(noteBody): Edit {
				property = QGVAR(noteBody);
				displayName = "Note";
				tooltip = "Initial note body. Users can edit and save it in the Notes app.";
				typeName = "STRING";
				control = "EditMulti5";
				defaultValue = "'Mission note goes here.'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync Add User or Mobile Profile modules to add a note to a specific profile/user. Sync Register Computer modules or registered computer/device objects to add a shared device note.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any Add User module, Mobile Profile module, Register Computer module, or registered MMC computer/mobile device object."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), "AnyStaticObject", "AnyVehicle", QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile)};
			};
		};
	};

	class GVAR(modifyDesktop): Module_F {
		category = QGVAR(Modules);
		displayName = "MMC: Modify Desktop";
		function = QFUNC(modifyDesktopModule);
		functionPriority = 30;
		isDisposable = 0;
		is3DEN = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		scope = 2;

		class Attributes: AttributesBase {
			class GVAR(desktopContentCategory) {
				data = "AttributeSystemSubcategory";
				control = "SubCategory";
				displayName = "Desktop Content";
				description = "";
			};

			class GVAR(desktopTitle): Edit {
				property = QGVAR(desktopTitle);
				displayName = "Desktop Title";
				typeName = "STRING";
				defaultValue = "'Welcome'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(desktopAlign): Combo {
				property = QGVAR(desktopAlign);
				displayName = "Text Alignment";
				typeName = "STRING";
				defaultValue = "'left'";
				class Values {
					class Left {
						name = "Left";
						value = "left";
					};
					class Center {
						name = "Center";
						value = "center";
					};
					class Right {
						name = "Right";
						value = "right";
					};
				};
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(desktopContent): Edit {
				property = QGVAR(desktopContent);
				displayName = "Desktop Text";
				tooltip = "Structured text is supported, including tags such as <br/> and image tags. Use \\n for line breaks.";
				typeName = "STRING";
				control = "EditMulti5";
				defaultValue = "'Select an app on the left.'";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class GVAR(desktopScript): Edit {
				property = QGVAR(desktopScript);
				displayName = "Desktop Script File";
				tooltip = "Optional mission or mod script path. If set, the script is called to build the Desktop with MMC_fnc_addAppStructuredText, MMC_fnc_addAppButton, MMC_fnc_addAppLine, MMC_fnc_addAppSpacer, MMC_fnc_addAppBox, and related builder functions.";
				typeName = "STRING";
				defaultValue = "''";
				expression = "_this setVariable ['%s', _value, true];";
			};

			class ModuleDescription: ModuleDescription {};
		};

		class ModuleDescription: ModuleDescription {
			description = "Sync Register Computer modules to change computer default Desktop text, Add User modules to change that user's Desktop text, or Mobile Profile modules to change matching mobile desktops. Direct computer object sync remains as a fallback.";
			sync[] = {"LocationArea_F"};

			class LocationArea_F {
				description[] = {"Synchronise any Register Computer module, Add User module, Mobile Profile module, or registered MMC computer object fallback."};
				position = 0;
				direction = 0;
				optional = 0;
				duplicate = 1;
				synced[] = {QGVAR(registerComputer), QGVAR(addUser), QGVAR(mobileProfile), QGVAR(assignMobileProfile), "AnyStaticObject", "AnyVehicle"};
			};
		};
	};
};
