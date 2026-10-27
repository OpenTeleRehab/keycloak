ARG KEYCLOAK_VERSION=26.8.1

# Build the custom extensions from source
FROM maven:3.9-eclipse-temurin-21 AS extensions

ARG KEYCLOAK_EVENTS_VERSION=0.66
ARG KEYCLOAK_EVENTS_SHA1=d3cf98aed10828f56c693de6707888f29b2028b1

WORKDIR /build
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

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}

COPY --from=extensions /providers/ /opt/keycloak/providers/
COPY themes /opt/keycloak/themes

# Build-time options, so the server can start with --optimized instead of rebuilding on every start
ENV KC_DB=mysql
ENV KC_HTTP_RELATIVE_PATH=/auth

RUN /opt/keycloak/bin/kc.sh build
