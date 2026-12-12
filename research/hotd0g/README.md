# hotd0g research integration

This directory records the security-research boundary between WQ Files' existing
worse_query backend and the publicly described hotd0g issue. It is deliberately
not an exploit implementation and is not wired into the app.

## Current application architecture

- `WQAccess.m` remains the sole production access implementation.
- Existing worse_query token acquisition and container enumeration are unchanged.
- Do not register a path as browsable merely because its string can be constructed.
  The app must have a real, independently verified file descriptor or URL grant.
- Do not report read, list, write, rename, or delete capability based only on
  successful path resolution.

## Research status

The hotd0g repository describes a bookmark-resolution authorization issue and
additional provider/path-resolution behaviors. Those are upstream claims, not
confirmed properties of every iOS build. Keep the following questions separate:

1. Does the relevant service accept a bookmark supplied by the test harness?
2. Does the service authorize the caller for that bookmark operation?
3. Does resolution return a URL, and what resource does it identify?
4. Can a benign, researcher-created test file be read or listed through a
   documented interface?
5. Does a separately tested operation permit modification?

A positive result for one question does not establish the others.

## Safe integration seam

Any future provider added to WQ Files must implement the same capability model
as the existing backend, and must return explicit results for each operation.
The browser must continue to use its existing file-operation safety checks.
This repository does not include code to craft unauthorized bookmarks, traverse
other applications' private containers, resolve arbitrary inode identifiers,
or bypass sandbox checks.

## Test protocol

Use a disposable device and researcher-owned test data. Record:

- exact iOS version and build;
- app signing and entitlement configuration;
- service availability;
- operation attempted and OS error/status;
- whether the returned resource is inside the test app's own container;
- read/list/write results separately;
- whether the result is repeatable after reboot.

Never use another person's data or production app data as a test fixture.

## Build impact

`WQHotd0gResearch.h/.m` provide a bounded, in-memory observation recorder. It
accepts only enumerated test stages/outcomes, numeric status codes, and opaque
fixture labels containing ASCII letters, digits, hyphens, and underscores. It
rejects path-like labels, stores no bookmark data or file contents, and retains
at most 128 records. It does not contact iOS services, resolve bookmarks, request
sandbox extensions, or perform filesystem operations.

The source is intentionally excluded from `build.sh`, the app's Objective-C
source list, `WQAccess.m`, and the normal test runner. The standalone test is run
by the dedicated macOS research workflow only. No app behavior or IPA contents
change until a maintainer deliberately chooses an independently reviewed,
supported integration.

## Implemented path-discovery helpers (not wired)

`WQAuthorizedPaths.h/.m` now provide two callable Objective-C functions:

- `WQAuthorizedChildPaths(directory, &error)`: returns immediate child paths.
- `WQAuthorizedPathsInDirectory(directory, maximumDepth, maximumResults, &error)`: recursively returns paths below the supplied root, bounded by depth and result count.

These helpers use only the existing `wq_list()` access path. They do not create grants, resolve bookmarks, probe arbitrary filesystem locations, or use inode-based path resolution. The caller must supply a directory it is entitled to browse through WQ Files' existing access layer. Symlinks and special files are omitted, and listing failures are returned as errors rather than silently treated as empty folders.

Example (for a future caller; no UI or app build integration is present):

```objc
NSString *error = nil;
NSArray<NSString *> *paths =
    WQAuthorizedPathsInDirectory(rootPath, 4, 5000, &error);
if (!paths) {
    // Surface or log the listing error.
}
```

The helper source remains outside `build.sh`, the app source list, and the normal test runner. It is implemented as a separate module but has not been compiled against the iOS SDK or device-tested in this change.
