<#import "template.ftl" as layout>
<#import "password-commons.ftl" as passwordCommons>
<@layout.registrationLayout displayRequiredFields=false displayMessage=!messagesPerField.existsError('totp','userLabel'); section>
    <#if section = "form">
        <div class="p-5">
            <h3 class="fw-light pb-4 text-center totp-form-title">${msg("otpSetupTitle")}</h3>

            <#assign appLinks = {
                "totpAppGoogleName": "https://play.google.com/store/apps/details?id=com.google.android.apps.authenticator2",
                "totpAppMicrosoftAuthenticatorName": "https://www.microsoft.com/en-us/security/mobile-authenticator-app",
                "totpAppFreeOTPName": "https://freeotp.github.io"
            }>
            <#assign manualMode = mode?? && mode = "manual">
            <ol id="kc-totp-settings" class="list-unstyled mb-4">
                <li class="d-flex gap-3 mb-4">
                    <span class="badge rounded-pill text-bg-primary align-self-start">1</span>
                    <div class="flex-grow-1">
                        <p class="mb-2 totp-step-install-app">${kcSanitize(msg("loginTotpStep1"))?no_esc}</p>
                        <ul id="kc-totp-supported-apps" class="list-unstyled d-flex flex-wrap gap-2 mb-0">
                            <#list totp.supportedApplications as app>
                                <li>
                                    <#if appLinks[app]??>
                                        <a href="${appLinks[app]}" target="_blank" rel="noopener" class="btn btn-sm btn-outline-primary fw-normal">${msg(app)}</a>
                                    <#else>
                                        <span class="badge text-bg-light border fw-normal">${msg(app)}</span>
                                    </#if>
                                </li>
                            </#list>
                        </ul>
                    </div>
                </li>

                <#if manualMode>
                    <li class="d-flex gap-3 mb-4">
                        <span class="badge rounded-pill text-bg-primary align-self-start">2</span>
                        <div class="flex-grow-1">
                            <p class="mb-2 totp-step-open-app">${msg("loginTotpManualStep2")}</p>
                            <code id="kc-totp-secret-key" class="d-block p-3 mb-2 bg-light border rounded text-center text-body fs-6 text-break user-select-all">${totp.totpSecretEncoded}</code>
                            <a href="${totp.qrUrl}" id="mode-barcode" class="small">${msg("loginTotpScanBarcode")}</a>
                        </div>
                    </li>
                    <li class="d-flex gap-3 mb-4">
                        <span class="badge rounded-pill text-bg-primary align-self-start">3</span>
                        <div class="flex-grow-1">
                            <p class="mb-2 totp-step-configure-app">${msg("loginTotpManualStep3")}</p>
                            <ul class="list-unstyled small text-muted mb-0">
                                <li id="kc-totp-type">${msg("loginTotpType")}: ${msg("loginTotp." + totp.policy.type)}</li>
                                <li id="kc-totp-algorithm">${msg("loginTotpAlgorithm")}: ${totp.policy.getAlgorithmKey()}</li>
                                <li id="kc-totp-digits">${msg("loginTotpDigits")}: ${totp.policy.digits}</li>
                                <#if totp.policy.type = "totp">
                                    <li id="kc-totp-period">${msg("loginTotpInterval")}: ${totp.policy.period}</li>
                                <#elseif totp.policy.type = "hotp">
                                    <li id="kc-totp-counter">${msg("loginTotpCounter")}: ${totp.policy.initialCounter}</li>
                                </#if>
                            </ul>
                        </div>
                    </li>
                <#else>
                    <li class="d-flex gap-3 mb-4">
                        <span class="badge rounded-pill text-bg-primary align-self-start">2</span>
                        <div class="flex-grow-1">
                            <p class="mb-2 totp-step-open-app">${msg("loginTotpStep2")}</p>
                            <div class="text-center">
                                <img id="kc-totp-secret-qr-code" class="img-fluid border rounded p-2 mb-2" src="data:image/png;base64, ${totp.totpSecretQrCode}" alt="Figure: Barcode">
                                <div><a href="${totp.manualUrl}" id="mode-manual" class="small">${msg("loginTotpUnableToScan")}</a></div>
                            </div>
                        </div>
                    </li>
                </#if>
                <li class="d-flex gap-3">
                    <span class="badge rounded-pill text-bg-primary align-self-start">${manualMode?then("4", "3")}</span>
                    <div class="flex-grow-1">
                        <p class="mb-0 totp-step-finish-setup">${msg("loginTotpStep3")}</p>
                    </div>
                </li>
            </ol>

            <form action="${url.loginAction}" id="kc-totp-settings-form" method="post">
                <#assign codeError = messagesPerField.existsError('totp')>
                <div class="mb-3">
                    <label for="totp" class="form-label mb-1">${msg("authenticatorCode")}</label> <span class="text-danger">*</span>
                    <small id="one-time-code-hint" class="form-text d-block mt-0 mb-2">${msg("oneTimeCodeHint")}</small>
                    <input type="text" id="totp" name="totp" autocomplete="one-time-code"
                        class="form-control form-control-lg text-center<#if codeError> is-invalid</#if>"
                        aria-describedby="one-time-code-hint<#if codeError> input-error-otp-code</#if>"
                        aria-invalid="<#if codeError>true</#if>"
                        inputmode="numeric"
                        dir="ltr"
                    />
                    <#if codeError>
                        <div id="input-error-otp-code" class="invalid-feedback" aria-live="polite">
                            ${kcSanitize(messagesPerField.get('totp'))?no_esc}
                        </div>
                    </#if>
                    <input type="hidden" id="totpSecret" name="totpSecret" value="${totp.totpSecret}" />
                    <#if mode??><input type="hidden" id="mode" name="mode" value="${mode}"/></#if>
                </div>

                <#if isAppInitiatedAction??>
                    <div class="d-flex flex-column gap-2">
                        <input type="submit"
                            class="btn btn-primary"
                            id="saveTOTPBtn" value="${msg("doSubmit")}"
                        />
                        <button type="submit"
                                class="btn btn-outline-primary"
                                id="cancelTOTPBtn" name="cancel-aia" value="true" />${msg("doCancel")}
                        </button>
                    </div>
                <#else>
                    <div class="d-flex flex-column">
                        <input type="submit"
                            class="btn btn-primary"
                            id="saveTOTPBtn" value="${msg("doSubmit")}"
                        />
                    </div>
                </#if>
                <p class="text-center mt-4 mb-0">
                    <a href="${url.loginUrl}" class="back-to-login-page">${msg("doBackToLoginPage")}</a>
                </p>
            </form>
        </div>
    </#if>
</@layout.registrationLayout>
