# Custom conditional OTP form

Authenticator `custom-conditional-otp-form` ("Custom Conditional OTP Form"): Keycloak's OTP form, skipped for users
without an OTP credential, plus a "remember this device" option.

## Remember this device

When the user ticks `rememberMe` and the code is accepted, the authenticator sets a `KEYCLOAK_TRUSTED_DEVICE`
cookie. Later logins on that browser skip the OTP step while the cookie is valid.

- The cookie holds a token signed with the realm's HMAC key, so it can't be forged.
- It is bound to the user, the realm and the user's current OTP credentials. Resetting or adding an OTP device
  invalidates the devices remembered before.
- It expires after the user's `trustedDeviceMaxAge` attribute (seconds, set from the MFA settings in
  admin-service / therapist-service), or after one hour when the attribute is empty or invalid.
- Its path is the realm (e.g. `/auth/realms/hi/`), so each portal keeps its own.

## Build

The Keycloak image builds this module (see the repository's `Dockerfile`). To build it alone:

```sh
mvn -f extensions/custom-otp/pom.xml package
```
