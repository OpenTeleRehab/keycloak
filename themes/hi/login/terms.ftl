<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=false; section>
    <#if section = "title">
        ${msg("termsTitle")}
    <#elseif section = "header">
        <link href="${url.resourcesPath}/img/favicon.png" rel="icon"/>
    <#elseif section = "form">
    <div class="p-5 mb-5">
        <div class="d-flex justify-content-center">
            <h3 class="fw-light pb-4 term-condition-title">${msg('termsOfService')}</h3>
        </div>
        <div id="kc-terms-text">
            <div class="form-check mb-2">
              <input type="checkbox" class="form-check-input" id="acceptTermAndCondition">
              <label class="form-check-label agree-term-of-service" for="acceptTermAndCondition">${msg("agreeToTermOfService")}</label>
            </div>
            <div class="form-check mb-3">
              <input type="checkbox" class="form-check-input" id="acceptPrivacy">
              <label class="form-check-label agree-privacy-policy" for="acceptPrivacy">${msg("agreeToPrivacyPolicy")}</label>
            </div>
            <a id="termConditionLink" class="d-block mb-2 term-condition-link" href="#" target="_blank">${msg("viewTermAndCondition")}</a>
            <a id="privacyLink" class="d-block mb-3 privacy-policy-link" href="#" target="_blank">${msg("viewPrivacyPolicy")} privacy</a>
        </div>
        <form class="form-actions d-flex flex-column gap-2" action="${url.loginAction}" method="POST">
            <input class="btn btn-primary btn-accept" name="accept" id="kc-accept" type="submit" value="${msg("doAccept")}" disabled />
            <a id="backToApplication" class="btn btn-outline-primary text-decoration-none d-none" href="${client.baseUrl}">${msg("doDecline")}</a>
        </form>
    </div>
    <div class="clearfix"></div>
    </#if>
</@layout.registrationLayout>
