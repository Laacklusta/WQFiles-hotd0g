# iOS bookmark-resolution research record

> Use only a disposable device and researcher-owned test files. Do not include
> personal data, secrets, or contents from another app's private container.

## Environment

- Device:
- iOS version:
- Build number:
- WQ Files commit:
- Signing method:
- App Group entitlement present: yes / no
- Date:

## Test fixture

- Fixture identifier:
- Created by this researcher: yes / no
- Expected location:
- Expected contents checksum:

## Observations

| Check | Result | OS status / error | Notes |
|---|---|---|---|
| Service availability | | | |
| Authorized bookmark resolution for own fixture | | | |
| Returned URL identifies expected fixture | | | |
| Read own fixture | | | |
| List own fixture directory | | | |
| Write own fixture | | | |

## Interpretation

Separate direct observations from hypotheses. A URL resolution result alone
does not prove that file access is authorized. Record read, list, and mutation
results independently.

## Reproduction

1. Record the exact device/build and app signing configuration.
2. Create a fresh, disposable fixture in the research app's own container.
3. Run the test harness against that fixture only.
4. Record returned status codes and filesystem errors.
5. Repeat after restarting the app; optionally repeat after reboot.
6. Attach sanitized logs with identifiers and file contents removed.

## Conclusion

- Confirmed:
- Not confirmed:
- Unknown:
- Regression checks run:
