<#import "template.ftl" as layout>
<@layout.registrationLayout displayInfo=social.displayInfo; section>
    <#if section == "form">
        <form action="${url.loginAction}" method="post" class="p-5">
            <center>
                <h4 class="ask-otp-configuration-title">${msg("askToSetupMfaTitle")}</h4>
            </center>
            <center>
                <p class="ask-otp-configuration-description">${msg("askToSetupMfaDescription")}</p>
            </center>
            <br />
            <div class="d-flex flex-column gap-2">
                <div class="d-flex flex-column">
                    <button type="submit" name="choice" value="setup" class="btn btn-primary ask-otp-configuration-setup-btn" id="setupTOTPBtn">
                        ${msg("doSetupMfa")}
                    </button>
                </div>
                <center>
                    <button type="submit" name="choice" value="skip" class="btn btn-link text-decoration-none fw-normal ask-otp-configuration-skip-btn" id="skipTOTPBtn">
                        ${msg("doSkipMfaSetup")}
                    </button>
                </center>
            </div>
        </form>
    </#if>
</@layout.registrationLayout>
