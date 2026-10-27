<#import "icons.ftl" as icon>
<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('totp'); section>
    <#if section="form">
        <form id="kc-otp-login-form" class="p-5" onsubmit="this.elements.login.disabled = true; return true;" action="${url.loginAction}"
            method="post">
            <h3 class="fw-light pb-4 text-center otp-login-heading">${msg("otpLoginHeading")}</h3>

            <#if otpLogin.userOtpCredentials?size gt 1>
                <div class="d-flex flex-column gap-2 mb-4" role="radiogroup">
                    <#list otpLogin.userOtpCredentials as otpCredential>
                        <input id="kc-otp-credential-${otpCredential?index}" class="btn-check" type="radio" name="selectedCredentialId" value="${otpCredential.id}" autocomplete="off" <#if otpCredential.id == otpLogin.selectedCredentialId>checked="checked"</#if>>
                        <label for="kc-otp-credential-${otpCredential?index}" class="btn btn-outline-primary fw-normal d-flex align-items-center gap-2 text-start">
                            <@icon.phone class="fs-5 flex-shrink-0"/>
                            <span class="text-truncate">${otpCredential.userLabel}</span>
                        </label>
                    </#list>
                </div>
            </#if>

            <#assign codeError = messagesPerField.existsError('totp')>
            <div class="mb-3">
                <label for="otp" class="form-label mb-1 one-time-code">${msg("loginOtpOneTime")}</label>
                <small id="one-time-code-hint" class="form-text d-block mt-0 mb-2">${msg("oneTimeCodeHint")}</small>
                <input id="otp" name="otp" autocomplete="one-time-code" type="text"
                       class="form-control form-control-lg text-center<#if codeError> is-invalid</#if>"
                       inputmode="numeric" autofocus dir="ltr"
                       aria-describedby="one-time-code-hint<#if codeError> input-error-otp-code</#if>"
                       aria-invalid="<#if codeError>true</#if>" />
                <#if codeError>
                    <div id="input-error-otp-code" class="invalid-feedback" aria-live="polite">
                        ${kcSanitize(messagesPerField.get('totp'))?no_esc}
                    </div>
                </#if>
            </div>

            <div class="form-check mb-4">
                <input class="form-check-input" type="checkbox" id="rememberMe" name="rememberMe" value="on">
                <label for="rememberMe" class="form-check-label remember-this-device">${msg("rememberThisDevice")}</label>
            </div>

            <div id="kc-form-buttons" class="d-flex flex-column">
                <input class="btn btn-primary login-btn" name="login" id="kc-login" type="submit" value="${msg("doLogIn")}" />
            </div>
        </form>
    </#if>
</@layout.registrationLayout>
