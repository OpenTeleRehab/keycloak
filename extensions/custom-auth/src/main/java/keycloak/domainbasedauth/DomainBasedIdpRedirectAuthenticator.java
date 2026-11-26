package keycloak.domainbasedauth;

import org.keycloak.authentication.AuthenticationFlowContext;
import org.keycloak.authentication.AuthenticationFlowError;
import org.keycloak.authentication.AuthenticationProcessor;
import org.keycloak.authentication.Authenticator;
import org.keycloak.events.Errors;
import org.keycloak.models.KeycloakSession;
import org.keycloak.models.RealmModel;
import org.keycloak.models.UserModel;
import org.keycloak.services.Urls;
import org.keycloak.services.managers.ClientSessionCode;
import org.keycloak.sessions.AuthenticationSessionModel;
import java.net.URI;
import java.util.Arrays;
import java.util.List;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Locale;
import java.util.Set;
import java.util.stream.Collectors;
import org.jboss.logging.Logger;
import jakarta.ws.rs.core.Response;

public class DomainBasedIdpRedirectAuthenticator implements Authenticator {
    private static final Logger logger = Logger.getLogger(DomainBasedIdpRedirectAuthenticator.class);
    private static final List<IdpMapping> IDP_MAPPINGS = getMappedSuffix("KC_IDP_MAPPING");
    // The services' backend users (comma-separated usernames). They get their tokens with a password grant, so they
    // must not be usable on the login page, where anyone could fail their password until brute-force detection
    // locks them out and the services with them.
    private static final Set<String> SERVICE_USERNAMES = getServiceUsernames("SERVICE_USERNAMES");

    private static class IdpMapping {
        String alias;
        String[] suffix;

        IdpMapping(String alias, String[] suffix) {
            this.alias = alias;
            this.suffix = suffix;
        }
    }

    @Override
    public void authenticate(AuthenticationFlowContext context) {
        String username = context.getHttpRequest().getDecodedFormParameters().getFirst("username");

        if (isServiceUser(context.getUser(), username)) {
            // Fails before the password form, so no failed login is counted against the user. The browser gets
            // Keycloak's "invalid user" error page; the service usernames aren't secret, so that reveals nothing.
            context.getEvent().error(Errors.USER_NOT_FOUND);
            context.failure(AuthenticationFlowError.INVALID_USER);
            return;
        }

        if (username != null) {
            String lowerUser = username.toLowerCase();

            for (IdpMapping mapping : IDP_MAPPINGS) {
                if (Arrays.stream(mapping.suffix)
                        .anyMatch(lowerUser::endsWith)) {
                    // Usernames are e-mail addresses (personal data), so they are not logged
                    logger.debugf("Redirecting to IdP %s by e-mail domain", mapping.alias);

                    // Mark session so Back button cannot resume old flow
                    context.getAuthenticationSession().setAuthNote("REDIRECTED_TO_IDP", "true");

                    // Hand the current authentication session to the IdP, as Keycloak's own Identity Provider
                    // Redirector does. Starting a new authorization request instead would drop the client's
                    // state, nonce, response_mode and PKCE challenge: the app then gets "?code=..." without its
                    // state, ignores it and logs in again with that URL, which Keycloak rejects
                    // ("Invalid parameter: redirect_uri").
                    AuthenticationSessionModel authSession = context.getAuthenticationSession();
                    String accessCode = new ClientSessionCode<>(context.getSession(), context.getRealm(), authSession)
                        .getOrGenerateCode();
                    String clientData = AuthenticationProcessor.getClientData(context.getSession(), authSession);

                    URI location = Urls.identityProviderAuthnRequest(
                        context.getUriInfo().getBaseUri(),
                        mapping.alias,
                        context.getRealm().getName(),
                        accessCode,
                        authSession.getClient().getClientId(),
                        authSession.getTabId(),
                        clientData,
                        username);

                    context.forceChallenge(Response.seeOther(location).build());
                    return;
                }
            }
        }

        // If user hit Back after redirect, reset flow to avoid going to password page
        if ("true".equals(context.getAuthenticationSession().getAuthNote("REDIRECTED_TO_IDP"))) {
            context.resetFlow();
            return;
        }

        context.success();
    }

    @Override
    public void action(AuthenticationFlowContext context) {}

    @Override
    public boolean requiresUser() {
        // Need to redirect if "@hi.org" before user exists 
        return false;
    }

    @Override
    public boolean configuredFor(KeycloakSession session, RealmModel realm, UserModel user) {
        return true;
    }

    @Override
    public void setRequiredActions(KeycloakSession session, RealmModel realm, UserModel user) {}

    @Override
    public void close() {}

    private static boolean isServiceUser(UserModel user, String submittedUsername) {
        if (SERVICE_USERNAMES.isEmpty()) {
            return false;
        }
        String username = user != null ? user.getUsername() : submittedUsername;
        return username != null && SERVICE_USERNAMES.contains(username.trim().toLowerCase(Locale.ROOT));
    }

    private static Set<String> getServiceUsernames(String var) {
        String value = System.getenv(var);

        if (value == null || value.isBlank()) {
            return Collections.emptySet();
        }

        return Arrays.stream(value.split(","))
                .map(name -> name.trim().toLowerCase(Locale.ROOT))
                .filter(name -> !name.isEmpty())
                .collect(Collectors.toUnmodifiableSet());
    }

    private static List<IdpMapping> getMappedSuffix(String var) {
        String value = System.getenv(var);

        if (value == null || value.isEmpty()) {
            return Collections.emptyList();
        }

        List<IdpMapping> mappings = new ArrayList<>();
        String[] entries = value.split(";");

        for (String entry : entries) {
            String[] parts = entry.split("::", 2);
            if (parts.length != 2) {
                continue;
            }

            String alias = parts[0].trim();
            String[] suffixes = !parts[1].isEmpty() ? parts[1].split(",") : new String[]{};

            mappings.add(new IdpMapping(alias, suffixes));
        }

        return mappings;
    }
}
