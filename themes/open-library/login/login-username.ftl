<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=social.displayInfo; section>
    <#if section = "title">
        ${msg("loginTitle")}
    <#elseif section = "form">
        <div class="p-5 mb-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 login-title">${msg('login')}</h3>
            </div>

            <#if message?has_content>
                <#if message.type = 'error'>
                    <div class="alert alert-danger">${kcSanitize(message.summary)?no_esc}</div>
                </#if>
            </#if>

            <form id="kc-form-login" class="form" action="${url.loginAction}" method="post">
                <div class="mb-3">
                    <label for="username" class="form-label username-label">${msg("username")}</label>
                    <input id="username" class="form-control" placeholder="${msg("enterUsername")}" type="text" name="username" tabindex="1" required autofocus>
                </div>
                <div class="d-flex flex-column">
                    <input class="btn btn-primary login-btn" type="submit" value="${msg("Login")}" tabindex="2">
                </div>
            </form>
        </div>
    </#if>
</@layout.registrationLayout>
