package keycloak.otp;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Proxy;
import java.util.Arrays;
import java.util.stream.Stream;
import java.util.stream.Collectors;

import org.jboss.logging.Logger;
import org.keycloak.authentication.AuthenticationFlowContext;
import org.keycloak.authentication.authenticators.browser.OTPFormAuthenticator;
import org.keycloak.common.util.Time;
import jakarta.ws.rs.core.HttpHeaders;
import jakarta.ws.rs.core.MultivaluedMap;
import jakarta.ws.rs.core.NewCookie;
import org.keycloak.credential.CredentialModel;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.models.UserModel;
import org.keycloak.models.credential.OTPCredentialModel;
import org.keycloak.representations.JsonWebToken;
import org.keycloak.services.resources.RealmsResource;

/**
 * OTP form that lets a user skip the code on a device they chose to remember.
 *
 * The trusted-device cookie holds a token signed with the realm's HMAC key. It is bound to the user and to their
 * current OTP credentials, so it can't be forged, reused for another account or realm, or kept after the OTP
 * device is reset, and it expires after the user's trustedDeviceMaxAge.
 */
public class CustomConditionalOTPFormAuthenticator extends OTPFormAuthenticator {
    private static final Logger logger = Logger.getLogger(CustomConditionalOTPFormAuthenticator.class);

    private static final String trustedDeviceMaxAgeAttr = "trustedDeviceMaxAge";
    private static final String trustedDeviceCookie = "KEYCLOAK_TRUSTED_DEVICE";
    private static final String rememberMeParam = "rememberMe";
    private static final String tokenType = "trusted-device";
    private static final String otpCredentialsClaim = "otp";
    private static final int defaultMaxAge = 3600;

    @Override
    public void authenticate(AuthenticationFlowContext context) {
        UserModel user = context.getUser();
        boolean hasTotp = user.credentialManager().isConfiguredFor(OTPCredentialModel.TYPE);

        if (!hasTotp) {
            context.success();
            return;
        }

        if (isTrustedDevice(context)) {
            context.success();
            return;
        }

        super.authenticate(context);
    }

    @Override
    public void action(AuthenticationFlowContext context) {
        MultivaluedMap<String, String> formData = context.getHttpRequest().getDecodedFormParameters();

        if (!"on".equalsIgnoreCase(formData.getFirst(rememberMeParam))) {
            super.action(context);
            return;
        }

        // Only remember the device once the code has been accepted, i.e. when the OTP validation calls success().
        // This relies on OTPFormAuthenticator using the context only through the AuthenticationFlowContext interface;
        // after each Keycloak upgrade, check that a wrong code still doesn't remember the device.
        AuthenticationFlowContext rememberOnSuccess = (AuthenticationFlowContext) Proxy.newProxyInstance(
                AuthenticationFlowContext.class.getClassLoader(),
                new Class<?>[]{AuthenticationFlowContext.class},
                (proxy, method, args) -> {
                    if ("success".equals(method.getName())) {
                        setTrustedDeviceCookie(context);
                    }
                    try {
                        return method.invoke(context, args);
                    } catch (InvocationTargetException e) {
                        throw e.getCause();
                    }
                });

        super.action(rememberOnSuccess);
    }

    private boolean isTrustedDevice(AuthenticationFlowContext context) {
        return trustedDeviceCookieValues(context).anyMatch(value -> isValidTrustedDeviceToken(context, value));
    }

    // Every KEYCLOAK_TRUSTED_DEVICE value the browser sent. A browser that logged in before the Keycloak 26 upgrade
    // also sends the old unsigned cookie at path "/", and getCookies() keeps only one value per name.
    private static Stream<String> trustedDeviceCookieValues(AuthenticationFlowContext context) {
        var headers = context.getHttpRequest().getHttpHeaders().getRequestHeader(HttpHeaders.COOKIE);

        if (headers == null) {
            return Stream.empty();
        }

        return headers.stream()
                .flatMap(header -> Arrays.stream(header.split(";")))
                .map(String::trim)
                .filter(pair -> pair.startsWith(trustedDeviceCookie + "="))
                .map(pair -> pair.substring(trustedDeviceCookie.length() + 1).trim())
                .map(value -> value.length() > 1 && value.startsWith("\"") && value.endsWith("\"")
                        ? value.substring(1, value.length() - 1) : value)
                .filter(value -> !value.isEmpty());
    }

    private static boolean isValidTrustedDeviceToken(AuthenticationFlowContext context, String value) {
        try {
            // decode() returns null when the signature doesn't match one of this realm's keys
            JsonWebToken token = context.getSession().tokens().decode(value, JsonWebToken.class);

            return token != null
                    && tokenType.equals(token.getType())
                    && token.getExp() != null
                    && token.isActive()
                    && context.getRealm().getName().equals(token.getIssuer())
                    && context.getUser().getId().equals(token.getSubject())
                    && otpCredentialIds(context.getUser()).equals(token.getOtherClaims().get(otpCredentialsClaim));
        } catch (RuntimeException e) {
            logger.debugf(e, "Ignoring invalid trusted device cookie");
            return false;
        }
    }

    private void setTrustedDeviceCookie(AuthenticationFlowContext context) {
        UserModel user = context.getUser();
        int maxAge = getTrustedDeviceMaxAge(user);

        JsonWebToken token = new JsonWebToken();
        token.type(tokenType);
        token.issuer(context.getRealm().getName());
        token.subject(user.getId());
        token.issuedNow();
        token.exp((long) Time.currentTime() + maxAge);
        token.setOtherClaims(otpCredentialsClaim, otpCredentialIds(user));

        NewCookie cookie = new NewCookie.Builder(trustedDeviceCookie)
                .value(context.getSession().tokens().encode(token))
                .path(realmCookiePath(context))
                .maxAge(maxAge)
                .secure(context.getSession().getContext().getUri().getBaseUri().getScheme().equals("https"))
                .httpOnly(true)
                .sameSite(NewCookie.SameSite.LAX)
                .build();

        context.getSession().getContext().getHttpResponse().setCookieIfAbsent(cookie);

        // Expire the unsigned cookie set at "/" before the Keycloak 26 upgrade
        context.getSession().getContext().getHttpResponse().setCookieIfAbsent(new NewCookie.Builder(trustedDeviceCookie)
                .value("")
                .path("/")
                .maxAge(0)
                .secure(cookie.isSecure())
                .httpOnly(true)
                .sameSite(NewCookie.SameSite.LAX)
                .build());
    }

    // Scoped to the realm (e.g. /auth/realms/hi/), so remembering a device in one portal doesn't replace another's cookie
    private static String realmCookiePath(AuthenticationFlowContext context) {
        return RealmsResource.realmBaseUrl(context.getUriInfo()).build(context.getRealm().getName()).getRawPath() + "/";
    }

    // Resetting or adding an OTP device changes this value, which invalidates the devices remembered before
    private static String otpCredentialIds(UserModel user) {
        return user.credentialManager().getStoredCredentialsByTypeStream(OTPCredentialModel.TYPE)
                .map(CredentialModel::getId)
                .sorted()
                .collect(Collectors.joining(","));
    }

    private static int getTrustedDeviceMaxAge(UserModel user) {
        String attr = user.getFirstAttribute(trustedDeviceMaxAgeAttr);

        // The MFA settings write an empty value when no duration is configured
        if (attr == null || attr.isBlank()) {
            return defaultMaxAge;
        }

        try {
            int maxAge = Integer.parseInt(attr.trim());
            return maxAge > 0 ? maxAge : defaultMaxAge;
        } catch (NumberFormatException e) {
            logger.warnf("Invalid %s '%s' for user %s, using %d seconds", trustedDeviceMaxAgeAttr, attr, user.getId(), defaultMaxAge);
            return defaultMaxAge;
        }
    }

    @Override
    public boolean requiresUser() {
        return true;
    }

    @Override
    public boolean configuredFor(KeycloakSession session, RealmModel realm, UserModel user) {
        return true;
    }
}
