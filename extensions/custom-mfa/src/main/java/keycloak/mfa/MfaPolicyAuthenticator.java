package keycloak.mfa;

import jakarta.ws.rs.core.MultivaluedMap;
import jakarta.ws.rs.core.NewCookie;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Arrays;

import org.jboss.logging.Logger;
import org.keycloak.authentication.AuthenticationFlowContext;
import org.keycloak.authentication.Authenticator;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.models.UserModel;
import org.keycloak.models.credential.OTPCredentialModel;
import org.keycloak.services.resources.RealmsResource;

public class MfaPolicyAuthenticator implements Authenticator {
    private final String mfaEnforcementAttr = "mfaEnforcement";
    private final String skipMfaUntilAttr = "skipMfaUntil";
    private final String skipMfaMaxAgeAttr = "skipMfaMaxAge";
    private static final String trustedDeviceCookie = "KEYCLOAK_TRUSTED_DEVICE";
    private final String mfaEnforcementForce = "force";
    private final String mfaEnforcementRecommend = "recommend";
    private final String mfaEnforcementDisable = "skip";
    private final String skipMfaChoice = "skip";
    private final String setupMfaChoice = "setup";

    private static final Logger logger = Logger.getLogger(MfaPolicyAuthenticator.class);
    private static final int defaultSkipMfaSeconds = 3600;

    @Override
    public void authenticate(AuthenticationFlowContext context) {
        UserModel user = context.getUser();
        String mfaAttr = user.getFirstAttribute(mfaEnforcementAttr);
        String mfaEnforcement = mfaAttr != null ? mfaAttr : mfaEnforcementDisable;
        boolean hasTotp = user.credentialManager().isConfiguredFor(OTPCredentialModel.TYPE);
        String skipMfaUntil = user.getFirstAttribute(skipMfaUntilAttr);
        String federatedDomainsEnv = System.getenv("FEDERATED_DOMAINS");
        String username = user.getUsername();

        if (federatedDomainsEnv != null && !federatedDomainsEnv.isEmpty() && username != null) {
            String[] federatedDomains = Arrays.stream(federatedDomainsEnv.split(","))
                    .map(String::trim)
                    .toArray(String[]::new);

            boolean isFederated = Arrays.stream(federatedDomains)
                    .anyMatch(username::endsWith);

            if (isFederated) {
                context.success();
                return;
            }
        }

        if (mfaEnforcementForce.equalsIgnoreCase(mfaEnforcement)) {
            if (!hasTotp) {
                user.addRequiredAction(UserModel.RequiredAction.CONFIGURE_TOTP);
                context.success();
                return;
            }

            context.success();
            return;
        } else if (mfaEnforcementRecommend.equalsIgnoreCase(mfaEnforcement)) {
            if (!hasTotp) {
                if (skipMfaUntil != null) {
                    try {
                        Instant skipTime = Instant.parse(skipMfaUntil);
                        if (Instant.now().isBefore(skipTime)) {
                            context.success();
                            return;
                        } else {
                            user.removeAttribute(skipMfaUntilAttr);
                        }
                    } catch (Exception e) {
                        user.removeAttribute(skipMfaUntilAttr);
                    }
                }
                context.challenge(context.form().createForm("ask-otp-setup.ftl"));
            } else {
                // Already set up: drop a pending "set up OTP" action. Pending terms consent must stay.
                user.removeRequiredAction(UserModel.RequiredAction.CONFIGURE_TOTP);
                context.success();
            }
            return;
        } else if (mfaEnforcementDisable.equalsIgnoreCase(mfaEnforcement)) {
            user.removeRequiredAction(UserModel.RequiredAction.CONFIGURE_TOTP);
            // A user who still has an OTP device is still asked for it, so keep their remembered device.
            // Without one, a leftover cookie is useless: it is bound to OTP credentials the user no longer has.
            if (!hasTotp) {
                forgetTrustedDevice(context);
            }
            context.success();
            return;
        }

        context.attempted();
    }

    // Expires the custom-otp "remember this device" cookie. It lives at the realm path (e.g. /auth/realms/hi/);
    // the "/" one is the unsigned cookie set before the Keycloak 26 upgrade.
    private void forgetTrustedDevice(AuthenticationFlowContext context) {
        String realmPath = RealmsResource.realmBaseUrl(context.getUriInfo())
                .build(context.getRealm().getName()).getRawPath() + "/";
        boolean secure = "https".equals(context.getSession().getContext().getUri().getBaseUri().getScheme());

        for (String path : new String[]{realmPath, "/"}) {
            // setCookieIfAbsent adds a Set-Cookie header without replacing the other cookies on the response
            context.getSession().getContext().getHttpResponse().setCookieIfAbsent(
                    new NewCookie.Builder(trustedDeviceCookie)
                            .value("")
                            .path(path)
                            .maxAge(0)
                            .secure(secure)
                            .httpOnly(true)
                            .sameSite(NewCookie.SameSite.LAX)
                            .build());
        }
    }

    @Override
    public void action(AuthenticationFlowContext context) {
        MultivaluedMap<String, String> formData = context.getHttpRequest().getDecodedFormParameters();

        String choice = formData.getFirst("choice");
        UserModel user = context.getUser();

        if (skipMfaChoice.equalsIgnoreCase(choice)) {
            int skipSeconds = getSkipMfaSeconds(user);
            Instant skipMfaUntil = Instant.now().plus(skipSeconds, ChronoUnit.SECONDS);
            user.setSingleAttribute(skipMfaUntilAttr, skipMfaUntil.toString());
            user.removeRequiredAction(UserModel.RequiredAction.CONFIGURE_TOTP);
            context.success();
            return;
        }

        if (setupMfaChoice.equalsIgnoreCase(choice)) {
            user.addRequiredAction(UserModel.RequiredAction.CONFIGURE_TOTP);
            context.success();
            return;
        }

        context.attempted();
    }

    // The MFA settings in admin-service / therapist-service write an empty value when no duration is configured
    private int getSkipMfaSeconds(UserModel user) {
        String attr = user.getFirstAttribute(skipMfaMaxAgeAttr);

        if (attr == null || attr.isBlank()) {
            return defaultSkipMfaSeconds;
        }

        try {
            int seconds = Integer.parseInt(attr.trim());
            return seconds > 0 ? seconds : defaultSkipMfaSeconds;
        } catch (NumberFormatException e) {
            logger.warnf("Invalid %s '%s' for user %s, using %d seconds", skipMfaMaxAgeAttr, attr, user.getId(), defaultSkipMfaSeconds);
            return defaultSkipMfaSeconds;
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

    @Override
    public void setRequiredActions(KeycloakSession session, RealmModel realm, UserModel user) {
    }

    @Override
    public void close() {
    }
}
