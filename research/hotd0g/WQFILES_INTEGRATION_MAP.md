# WQ Files integration map

This map is based on the current `research/hotd0g-safe-integration` branch.
It identifies real integration seams in the existing application without
implementing a sandbox escape or adding a second unauthorized-access backend.

## Existing access API

The production browser is already routed through a centralized access layer:

| API | Responsibility | Research-safe use |
|---|---|---|
| `wq_grant(path)` | Existing WQ sandbox-extension grant | Keep exclusive to the current WQ mechanism. Do not treat a path as granted based on a different provider's path-resolution result. |
| `wq_list(dir, &error)` | Directory listing with WQ retry | Record operation result and errno separately from path discovery. |
| `wq_read(path, max, &error)` | Bounded file read | Use only with researcher-owned fixtures for validation. |
| `wq_stat(path, &st)` | Metadata lookup with WQ retry | A successful stat does not establish read/list/write permission. |
| `wq_open_for_reading(path)` | Read-only descriptor | Prefer descriptor-level validation over string/path existence. |
| `wq_write(path, data, &error)` | Safety-backed overwrite | Do not invoke as an automatic capability probe. Only use after an explicit user action on a disposable fixture. |

Declarations are in `WQAccess.h`; implementations are in `WQAccess.m`.
The existing WQ access layer also contains the app-group token cache, container
manager queries, descriptor-based mutation safety, and filesystem scan logic.
Do not merge unrelated research code into those mechanisms.

## Recommended safe integration boundaries

1. Keep the current browser and all existing `wq_*` operations unchanged.
2. Keep research observations in `research/hotd0g/` until they have been
   independently reviewed and tested.
3. Represent each observation as a separate result: service availability,
   resolution outcome, metadata visibility, directory listing, file read, and
   explicit fixture write. Never collapse these into one boolean called
   "access".
4. Store only sanitized diagnostic metadata (OS build, operation, result,
   errno/status, timestamp, fixture identifier). Do not log bookmark payloads,
   private paths, file contents, or app identifiers from other developers.
5. Only make a location available to the normal browser after a supported
   authorization mechanism supplies a user-authorized URL or descriptor.
6. Continue routing actual file operations through the existing safety-aware
   APIs. Do not bypass their backup, identity, locking, or protected-root rules.

## Why path registration alone is insufficient

WQ Files performs real filesystem operations through descriptor-aware helpers.
Adding a string such as `/private/var/mobile/Library` to a favorites or Go to
Path list would not grant access. It could instead create misleading UI and
cause operations to fail inconsistently. A location should be registered only
after a supported access mechanism has established the exact resource and the
specific operation capability.

## Build and regression gates

The app build explicitly lists Objective-C translation units in `build.sh`.
The host regression runner independently lists its compiled test targets in
`tests/run_all_tests.sh`. Any future ordinary app module must be added to both
lists and must pass:

- `bash tests/run_all_tests.sh` on macOS with Xcode;
- `bash build.sh` to produce the arm64 IPA;
- device-side validation with the actual signing App Group preserved.

The current research documentation is intentionally not compiled into the app,
so this branch does not change the IPA or production behavior.
