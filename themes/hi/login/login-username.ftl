<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=social.displayInfo; section>
    <#if section = "title">
        ${msg("loginTitle")}
    <#elseif section = "form">
        <#assign usernameInvalid = messagesPerField.existsError('username')>
        <div class="p-5 mb-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 login-title">${msg('login')}</h3>
            </div>

            <#if message?has_content>
                <#if message.type = 'error'>
                    <#assign errorType = "">
                    <#if message.summary == msg("missingUsernameMessage")>
                        <#assign errorType = "missing-email">
                    <#elseif message.summary == msg("invalidUsernameOrEmailMessage") || message.summary == msg("invalidUsernameMessage")>
                        <#assign errorType = "invalid-email">
                    </#if>
                    <div id="login-error" class="alert alert-danger login-error-message" role="alert" data-error="${errorType}">${kcSanitize(message.summary)?no_esc}</div>
                <#else>
                    <div class="alert alert-${message.type}" role="status">${kcSanitize(message.summary)?no_esc}</div>
                </#if>
            </#if>

            <form id="kc-form-login" class="form" onsubmit="this.elements.login.disabled = true; return true;" action="${url.loginAction}" method="post">
                <div class="mb-3">
                    <label for="username" class="form-label username-label">${msg("username")}</label>
                    <input id="username" class="form-control<#if usernameInvalid> is-invalid</#if>" placeholder="${msg("enterUsername")}" type="text" name="username" value="${(login.username!'')}" data-missing-message="${msg("missingUsernameMessage")}" tabindex="1" autofocus
                        <#if usernameInvalid>aria-invalid="true" aria-describedby="login-error"</#if>>
                </div>
                <div class="d-flex flex-column">
                    <input class="btn btn-primary login-btn" type="submit" name="login" value="${msg("doNext")}" tabindex="2">
                </div>
            </form>
        </div>
    </#if>
</@layout.registrationLayout>
