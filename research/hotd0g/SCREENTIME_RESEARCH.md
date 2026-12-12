# Screen Time research inventory (safe scope)

This note is a public-API and authorized-path inventory, not a Screen Time bypass.

## What the existing path helper can establish

`WQAuthorizedChildPaths` and `WQAuthorizedPathsInDirectory` can enumerate only paths returned by WQ Files' existing `wq_list()` access layer for a root the caller already has permission to browse. They can help document the contents of an already-authorized directory or a researcher-owned fixture.

They do **not**:
- grant access to Screen Time, parental-control, or system-private containers;
- resolve unauthorized bookmarks or arbitrary inode/path identifiers;
- disable Screen Time enforcement, remove a passcode, or alter restrictions;
- prove that a discovered path is readable, writable, or meaningful to a system service.

A path string, directory entry, metadata result, and successful file read are separate observations.

## Public Apple frameworks

Apple's Screen Time technology suite exposes supported app-facing APIs through:

- **FamilyControls** — authorization and family-control selection/configuration.
- **ManagedSettings** — applying restrictions and shields within the app's approved authorization model.
- **DeviceActivity** — schedules and monitoring events for authorized Screen Time workflows.

Apple's separate **Screen Time** framework includes web-usage reporting, configuration observation, and web-history management. These APIs are not general-purpose interfaces for turning off system-wide Screen Time restrictions.

## Supported recovery / administration

For a forgotten passcode on a personally managed device, Apple's documented recovery flow uses the Apple Account associated with Screen Time Passcode Recovery. For a child managed through Family Sharing, the parent or family organizer resets it from their own device.

Apple's MDM `ClearRestrictionsPassword` command is a supervised-device administration feature. On iOS 12.2 and later, its effect depends on Share Across Devices: when Screen Time shares settings through iCloud, the command can disable Screen Time and clear restrictions, but it fails for a child account in an iCloud family; otherwise it clears the passcode while leaving Screen Time and restrictions enabled. This is not a local filesystem technique or an app-level public API.

## Research checklist for a device you own

1. Record the exact OS version/build and whether Screen Time is local, Family Sharing-managed, or MDM-managed.
2. Use only documented Apple recovery/admin flows for any actual settings change.
3. If studying WQ Files, enumerate only a user-authorized root or app-owned fixture using the existing access layer.
4. Record service/path names only when independently observed through an authorized diagnostic source; mark strings found in third-party code or online writeups as hypotheses, not device findings.
5. Keep path discovery, metadata, read access, mutation, and policy enforcement as separate test outcomes.
6. Do not use private system paths or another app's data as fixtures.

## Current conclusion

The new path-enumeration helpers are useful for bounded inventory of **already accessible** files. They are not a route to Screen Time's protected state and cannot disable enforcement. Any claim that a named daemon or file can disable Screen Time needs separate source review and version-specific, authorized evidence; path discovery alone is insufficient.

## References

- Apple Screen Time technology frameworks: https://developer.apple.com/documentation/screentimeapidocumentation
- Apple Screen Time framework: https://developer.apple.com/documentation/screentime
- Apple Clear Restrictions Password MDM command: https://developer.apple.com/documentation/devicemanagement/clear-restrictions-password-command
- Apple forgotten Screen Time passcode guidance: https://support.apple.com/en-us/102677
