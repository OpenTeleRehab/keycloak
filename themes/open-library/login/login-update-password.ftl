<#import "icons.ftl" as icon>
<#import "template.ftl" as layout>
<@layout.registrationLayout; section>
    <#if section = "title">
        ${msg("updatePasswordTitle")}
    <#elseif section = "header">
        <link href="${url.resourcesPath}/img/favicon.png" rel="icon"/>
    <#elseif section = "form">
        <div class="p-5">
            <div class="d-flex justify-content-center">
                <h3 class="fw-light pb-4 update-password-title">${msg("updatePassword")}</h3>
            </div>
            <#if message?has_content>
                 <#if message.type = 'success'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'warning'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'error'>
                    <div class="alert alert-danger">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
                 <#if message.type = 'info'>
                    <div class="alert alert-${message.type}">${kcSanitize(message.summary)?no_esc}</div>
                 </#if>
            </#if>
            <form id="kc-passwd-update-form" class="form" action="${url.loginAction}" method="post">
                <input type="text" id="username" name="username" value="${username}" autocomplete="username"
                   readonly="readonly" style="display:none;" aria-label="Username"/>
                <input type="password" id="password" name="password" autocomplete="current-password" style="display:none;" aria-label="Password" />

                <div class="mb-3">
                    <label for="password-new" class="form-label password-new">${msg("passwordNew")}</label>
                    <div class="input-group mb-3">
                        <input type="password" id="password-new" name="password-new" class="form-control"
                            autofocus autocomplete="new-password" aria-label="New password"
                        />
                        <button type="button" id="show-new-password" class="input-group-text" aria-label="${msg("showPassword")}" aria-pressed="false"><@icon.eye/><@icon.eyeSlash class="d-none"/></button>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="password-confirm" class="form-label password-confirm">${msg("passwordConfirm")}</label>
                     <div class="input-group mb-3">
                        <input type="password" id="password-confirm" name="password-confirm"
                            class="form-control" autocomplete="new-password"
                        />
                        <button type="button" id="show-confirm-password" class="input-group-text" aria-label="${msg("showPassword")}" aria-pressed="false"><@icon.eye/><@icon.eyeSlash class="d-none"/></button>
                    </div>
                </div>

                <#if isAppInitiatedAction??>
                    <div class="d-flex flex-column gap-2">
                        <input class="btn btn-primary" type="submit" value="${msg("doSubmit")}" />
                        <button class="btn btn-outline-primary" type="submit" name="cancel-aia" value="true" />${msg("doCancel")}</button>
                    </div>
                <#else>
                    <div class="d-flex flex-column">
                        <input class="btn btn-primary btn-submit" type="submit" value="${msg("doSubmit")}" />
                    </div>
                </#if>
            </form>
        </div>
    </#if>
</@layout.registrationLayout>
