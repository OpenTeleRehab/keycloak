<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=true; section>
    <#if section = "title">
        ${msg("passwordRecoveryTitle")}
    <#elseif section = "header">
        <link href="${url.resourcesPath}/img/favicon.png" rel="icon"/>
    <#elseif section = "form">
        <#assign usernameInvalid = messagesPerField.existsError('username')>
        <div class="p-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 password-recovery-title">${msg("passwordRecovery")}</h3>
            </div>
            <p class="mb-4 recovery-password-instruction">${msg("recoveryPasswordInstruction")}</p>

            <#if message?has_content>
                <#if message.type = 'error'>
                    <#assign errorType = "">
                    <#if message.summary == msg("missingUsernameMessage")>
                        <#assign errorType = "missing-email">
                    </#if>
                    <div id="login-error" class="alert alert-danger login-error-message" role="alert" data-error="${errorType}">${kcSanitize(message.summary)?no_esc}</div>
                <#else>
                    <div class="alert alert-${message.type}" role="status">${kcSanitize(message.summary)?no_esc}</div>
                </#if>
            </#if>

            <form id="kc-reset-password-form" class="form" action="${url.loginAction}" method="post">
                <div class="${properties.kcFormGroupClass!}">
                    <div class="mb-3">
                        <label for="username" class="form-label">${msg("email")}</label>
                        <input type="text" id="username" name="username" class="form-control<#if usernameInvalid> is-invalid</#if>" value="${(auth.attemptedUsername!'')}" autofocus
                            data-missing-message="${msg("missingUsernameMessage")}" data-invalid-email-message="${msg("invalidEmailMessage")}"
                            <#if usernameInvalid>aria-invalid="true" aria-describedby="login-error"</#if>/>
                    </div>
                    <div class="d-flex flex-column">
                        <input class="btn btn-primary btn-recover-password" type="submit" value="${msg("recoverPassword")}"/>
                    </div>
                    <p class="mt-4"><a class="text-decoration-none login-link" href="${client.baseUrl}">< ${kcSanitize(msg("login"))?no_esc}</a></p>
                </div>
            </form>
        </div>
    <#elseif section = "info" >
        ${msg("emailInstruction")}
    </#if>
</@layout.registrationLayout>
