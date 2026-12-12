# hotd0g research integration

This directory records the security-research boundary between WQ Files' existing
worse_query backend and the publicly described hotd0g issue. It is deliberately
not an exploit implementation. A small sanitized observation recorder is compiled
into the app for controlled, researcher-owned test fixtures.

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

The source is included in the app's Objective-C build and iOS link-check source
lists. `tests/WQHotd0gResearchTests.m` is included in the host regression runner.
The production `WQAccess.m`, entitlements, and browser behavior remain unchanged.
The test suite and IPA build still need to run on a macOS machine with Xcode.
