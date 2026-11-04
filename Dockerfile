ARG KEYCLOAK_VERSION=26.8.1
# Digests pin the exact images, so a re-pushed tag can't change the build. Update them together with the tags.
ARG KEYCLOAK_DIGEST=sha256:3f3c5f8e03c614774b4bd9173b88391fefa4153bfc010d8012d59ad825377332
ARG MAVEN_IMAGE=maven:3.9-eclipse-temurin-21@sha256:99e61abcff91a9b1333463bd8451fb18495d6eba9250ac66a338b518f8278320

# Build the custom extensions from source
FROM ${MAVEN_IMAGE} AS extensions

ARG KEYCLOAK_EVENTS_VERSION=0.66
ARG KEYCLOAK_EVENTS_SHA1=d3cf98aed10828f56c693de6707888f29b2028b1

WORKDIR /build

# Resolve dependencies from the poms alone, so this layer stays cached until a pom changes
COPY extensions/custom-auth/pom.xml custom-auth/pom.xml
COPY extensions/custom-mfa/pom.xml custom-mfa/pom.xml
COPY extensions/custom-otp/pom.xml custom-otp/pom.xml
RUN for module in custom-auth custom-mfa custom-otp; do \
        mvn -q -B -f "$module/pom.xml" dependency:go-offline || exit 1; \
    done

COPY extensions/custom-auth custom-auth
COPY extensions/custom-mfa custom-mfa
COPY extensions/custom-otp custom-otp

RUN for module in custom-auth custom-mfa custom-otp; do \
        mvn -q -B -f "$module/pom.xml" -DskipTests package || exit 1; \
    done \
    && mkdir -p /providers \
    && cp custom-auth/target/*.jar custom-mfa/target/*.jar custom-otp/target/*.jar /providers/

# Phase Two keycloak-events release (built for Keycloak 26.8), verified against Maven Central's checksum
RUN curl -fsSL -o /providers/keycloak-events-${KEYCLOAK_EVENTS_VERSION}.jar \
        "https://repo1.maven.org/maven2/io/phasetwo/keycloak/keycloak-events/${KEYCLOAK_EVENTS_VERSION}/keycloak-events-${KEYCLOAK_EVENTS_VERSION}.jar" \
    && echo "${KEYCLOAK_EVENTS_SHA1}  /providers/keycloak-events-${KEYCLOAK_EVENTS_VERSION}.jar" | sha1sum -c -

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}@${KEYCLOAK_DIGEST}

COPY --from=extensions /providers/ /opt/keycloak/providers/
COPY themes /opt/keycloak/themes

# Build-time options, so the server can start with --optimized instead of rebuilding on every start
ENV KC_DB=mysql
ENV KC_HTTP_RELATIVE_PATH=/auth

RUN /opt/keycloak/bin/kc.sh build
