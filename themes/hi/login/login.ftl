<#import "icons.ftl" as icon>
<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=social.displayInfo; section>
    <#if section = "title">
        ${msg("loginTitle")}
    <#elseif section = "header">
        <link href="${url.resourcesPath}/img/favicon.png" rel="icon"/>
    <#elseif section = "form">
        <div class="p-5 mb-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 login-title">${msg('login')}</h3>
            </div>
            <#if message?has_content>
                 <#if message.type = 'success'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'warning'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'error'>
                    <div class="alert alert-danger login-error-message">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'info'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
            </#if>
        <#if realm.password>
            <div>
               <form id="kc-form-login" class="form" onsubmit="this.elements.login.disabled = true; return true;" action="${url.loginAction}" method="post">
                   <div class="mb-3">
                       <label for="username" class="form-label username-label">${msg("username")}</label>
                       <input id="username" class="form-control" placeholder="${msg("enterUsername")}" type="text" name="username" tabindex="1">
                   </div>
                   <div class="mb-3">
                       <label for="password" class="form-label password-label">${msg("password")}</label>
                       <div class="input-group mb-3">
                         <input id="password" class="form-control" placeholder="${msg("enterPassword")}" type="password" name="password" tabindex="2">
                         <button type="button" id="show-password" class="input-group-text" aria-label="${msg("showPassword")}" aria-pressed="false"><@icon.eye/><@icon.eyeSlash class="d-none"/></button>
                       </div>
                   </div>
                   <#if realm.resetPasswordAllowed>
                       <p><a class="forgot-password-link" href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a></p>
                   </#if>
                   <div class="d-flex flex-column">
                       <input class="btn btn-primary login-btn" type="submit" name="login" value="${msg("doLogIn")}" tabindex="3">
                   </div>
                </form>
            </div>
        </#if>
        </div>
    </#if>
</@layout.registrationLayout>
