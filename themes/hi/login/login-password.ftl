<#import "icons.ftl" as icon>
<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=social.displayInfo; section>
    <#if section = "title">
        ${msg("loginTitle")}
    <#elseif section = "form">
        <#assign passwordInvalid = messagesPerField.existsError('password')>
        <div class="p-5 mb-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 login-title">${msg('login')}</h3>
            </div>

            <#if message?has_content>
                <#if message.type = 'error'>
                    <#assign errorType = "">
                    <#if message.summary == msg("missingPasswordMessage")>
                        <#assign errorType = "missing-password">
                    <#elseif message.summary == msg("invalidPasswordMessage")>
                        <#assign errorType = "invalid-password">
                    </#if>
                    <div id="login-error" class="alert alert-danger login-error-message" role="alert" data-error="${errorType}">${kcSanitize(message.summary)?no_esc}</div>
                <#else>
                    <div class="alert alert-${message.type}" role="status">${kcSanitize(message.summary)?no_esc}</div>
                </#if>
            </#if>

            <form id="kc-form-login" class="form" onsubmit="this.elements.login.disabled = true; return true;" action="${url.loginAction}" method="post">
                <div class="mb-3">
                    <label for="password" class="form-label password-label">${msg("password")}</label>
                    <div class="input-group mb-3">
                        <input id="password" class="form-control<#if passwordInvalid> is-invalid</#if>" placeholder="${msg("enterPassword")}" type="password" name="password" data-missing-message="${msg("missingPasswordMessage")}" tabindex="1" autofocus
                            <#if passwordInvalid>aria-invalid="true" aria-describedby="login-error"</#if>>
                        <button type="button" id="show-password" class="input-group-text" aria-label="${msg("showPassword")}" aria-pressed="false"><@icon.eye/><@icon.eyeSlash class="d-none"/></button>
                    </div>
                </div>

                <#if realm.resetPasswordAllowed>
                    <p><a class="forgot-password-link" href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a></p>
                </#if>

                <div class="d-flex flex-column">
                    <input class="btn btn-primary login-btn" type="submit" name="login" value="${msg("doLogIn")}" tabindex="2">
                </div>
            </form>
        </div>
    </#if>
</@layout.registrationLayout>
