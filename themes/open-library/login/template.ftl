<#import "icons.ftl" as icon>
<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN"  "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml" lang="en">

    <head>
        <meta charset="utf-8">
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
        <meta name="robots" content="noindex, nofollow">

        <title><#nested "title"></title>
        <link rel="icon" href="${url.resourcesPath}/img/favicon.ico" />
        <link href="https://fonts.googleapis.com/css2?family=Nunito:ital,wght@0,400;0,700;1,300&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">

        <#if properties.styles?has_content>
            <#list properties.styles?split(' ') as style>
                <link href="${url.resourcesPath}/${style}?v=1.5" rel="stylesheet" />
            </#list>
        </#if>
        <script>
            const setText = function(selector, value) {
                document.querySelectorAll(selector).forEach(el => el.textContent = value);
            };

            const setAttr = function(selector, name, value) {
                document.querySelectorAll(selector).forEach(el => el.setAttribute(name, value));
            };

            // Translations come from the API, so only links and basic formatting are kept
            const sanitizeHtml = function(html) {
                const allowedTags = ['A', 'B', 'STRONG', 'I', 'EM', 'BR'];
                const doc = new DOMParser().parseFromString(html, 'text/html');
                const clean = function(node) {
                    Array.from(node.childNodes).forEach(child => {
                        if (child.nodeType === Node.TEXT_NODE) {
                            return;
                        }
                        if (child.nodeType !== Node.ELEMENT_NODE || ['SCRIPT', 'STYLE'].includes(child.tagName)) {
                            child.remove();
                            return;
                        }
                        clean(child);
                        if (!allowedTags.includes(child.tagName)) {
                            child.replaceWith(...child.childNodes);
                            return;
                        }
                        const href = child.getAttribute('href');
                        Array.from(child.attributes).forEach(attr => child.removeAttribute(attr.name));
                        if (child.tagName === 'A' && href && /^https?:\/\//i.test(href)) {
                            child.setAttribute('href', href);
                            child.setAttribute('target', '_blank');
                            child.setAttribute('rel', 'noopener');
                        }
                    });
                };
                clean(doc.body);
                return doc.body.innerHTML;
            };

            const setHtml = function(selector, value) {
                document.querySelectorAll(selector).forEach(el => el.innerHTML = sanitizeHtml(value));
            };

            const getJson = function(url) {
                return fetch(url).then(response => response.ok ? response.json() : Promise.reject(response));
            };

            const logError = function(error) {
                console.log('Request failed: ', error);
            };

            const redirect = function(url, params) {
                url = url || window.location.href || '';
                url = url.split('#')[0];
                url =  url.match(/\?/) ? url : url + '?';

                for ( var key in params ) {
                    var re = RegExp( '[;&]' + key + '=?[^&;]*', 'g' );
                    url = url.replace( re, '');
                    url += '&' + key + '=' + params[key];
                }
                url = url.replace(/[;&]$/, '');
                url = url.replace(/\?[;&]/, '?');
                url = url.replace(/[;&]{2}/g, ';');
                window.location.replace( url );
            };

            // [translation key, selector, attribute ('html' for sanitized HTML, text content when omitted), prefix]
            const translationTargets = [
                ['common.login', '.login-title'],
                ['common.login', '.login-btn', 'value'],
                ['common.email', '.username-label'],
                ['placeholder.email', '#username', 'placeholder'],
                ['common.password', '.password-label'],
                ['placeholder.password', '#password', 'placeholder'],
                ['common.forgot_password', '.forgot-password-link'],
                ['common.password-recovery', '.password-recovery-title'],
                ['common.recovery-password-instruction', '.recovery-password-instruction'],
                ['common.recover_password', '.btn-recover-password', 'value'],
                ['common.login', '.login-link', null, '< '],
                ['common.update-password', '.update-password-title'],
                ['common.new-password', '.password-new'],
                ['placeholder.new-password', '#password-new', 'placeholder'],
                ['common.confirm-password', '.password-confirm'],
                ['placeholder.confirm-password', '#password-confirm', 'placeholder'],
                ['common.submit', '.btn-submit', 'value'],
                ['common.information', '.info-title'],
                ['common.back-to-application', '.back-to-application', null, '< '],
                ['common.proceed-with-action', '.proceed-with-action', null, '< '],
                ['common.error', '.error-title'],
                ['term.of.service', '.term-condition-title'],
                ['term.of.service.agree', '.agree-term-of-service'],
                ['privacy.policy.agree', '.agree-privacy-policy'],
                ['privacy.policy.detail.link', '.privacy-policy-link'],
                ['term.of.service.detail.link', '.term-condition-link'],
                ['term.of.service.accept', '.btn-accept', 'value'],
                ['ask.otp.configuration.title', '.ask-otp-configuration-title'],
                ['ask.otp.configuration.description', '.ask-otp-configuration-description'],
                ['ask.otp.configuration.setup.btn', '.ask-otp-configuration-setup-btn'],
                ['ask.otp.configuration.skip.btn', '.ask-otp-configuration-skip-btn'],
                ['totp.form.title', '.totp-form-title'],
                ['otp.login.heading', '.otp-login-heading'],
                ['totp.step.install.app', '.totp-step-install-app', 'html'],
                ['totp.step.open.app', '.totp-step-open-app'],
                ['totp.step.configure.app', '.totp-step-configure-app'],
                ['totp.step.finish.setup', '.totp-step-finish-setup'],
                ['mode.manual', '#mode-manual'],
                ['mode.barcode', '#mode-barcode'],
                ['totp.form.step4', '#kc-totp-settings li:nth-child(3) p'],
                ['one.time.code', '#kc-totp-settings-form label'],
                ['one.time.code', '.one-time-code'],
                ['one.time.code.hint', '#one-time-code-hint'],
                ['remember.this.device', '.remember-this-device'],
            ];

            const findTranslation = function(translations, key) {
                return translations.find(item => item.key === key);
            };

            const applyTranslations = function(translations) {
                translationTargets.forEach(([key, selector, attribute, prefix]) => {
                    const translation = findTranslation(translations, key);
                    if (!translation) {
                        return;
                    }
                    const value = (prefix || '') + translation.value;
                    if (attribute === 'html') {
                        setHtml(selector, value);
                    } else if (attribute) {
                        setAttr(selector, attribute, value);
                    } else {
                        setText(selector, value);
                    }
                });
            };

            const initLanguageSelector = function(languagesUrl, language) {
                const languageSelector = document.getElementById('languageSelector');
                let languages = [];

                getJson(languagesUrl).then(data => {
                    if (data.data.length) {
                        languages = data.data;
                        languages.forEach(item => languageSelector.add(new Option(item.name, item.id)));
                        languageSelector.value = language;
                    }
                }).catch(logError);

                languageSelector.addEventListener('change', function() {
                    localStorage.setItem('hiPreferredLanguage', this.value);
                    const languageObj = languages.find(item => item.id == this.value);
                    redirect(location.href, { kc_locale: languageObj ? languageObj.code : 'en' });
                });
            };

            const initTermsAcceptance = function() {
                document.querySelectorAll('.form-check-input').forEach(el => el.addEventListener('change', function() {
                    const acceptTerm = document.getElementById('acceptTermAndCondition')?.checked;
                    const acceptPrivacy = document.getElementById('acceptPrivacy')?.checked;
                    const acceptButton = document.getElementById('kc-accept');
                    if (acceptButton) {
                        acceptButton.disabled = !(acceptTerm && acceptPrivacy);
                    }
                }));
            };

            const initShowPassword = function() {
                document.querySelectorAll('#show-password, #show-new-password, #show-confirm-password').forEach(el => el.addEventListener('click', function(e) {
                    const input = e.currentTarget.parentElement.querySelector('input');
                    const show = input.getAttribute('type') == 'password';
                    input.setAttribute('type', show ? 'text' : 'password');
                    e.currentTarget.querySelectorAll('.bi').forEach(svg => svg.classList.toggle('d-none'));
                    e.currentTarget.setAttribute('aria-pressed', show);
                }));
            };

            const getPreferredLanguage = function() {
                let language = localStorage.getItem('hiPreferredLanguage');
                if (!language) {
                    localStorage.setItem('hiPreferredLanguage', 1);
                    language = 1;
                }
                return language;
            };

            const translate = function(translations) {
                applyTranslations(translations);
            };

            document.addEventListener('DOMContentLoaded', function () {
                document.getElementById('banner').style.backgroundImage = 'url("${url.resourcesPath}/img/banner.jpg")';

                let language = getPreferredLanguage();

                // Get translation
                getJson(('${properties.LIBRARY_APP_URL}') + '/api/library/translation/i18n/admin_portal?lang=' + (language))
                    .then(data => translate(data.data))
                    .catch(logError);

                // Get languages
                initLanguageSelector(('${properties.LIBRARY_APP_URL}') + '/api/library/language', language);

                // Append Term&Condition and Privacy link
                setAttr('#termConditionLink', 'href', `${properties.LIBRARY_APP_URL}/api/library/page/term-condition?lang=` + language);
                setAttr('#privacyLink', 'href', `${properties.LIBRARY_APP_URL}/api/library/page/privacy?lang=` + language);

                // Enable/disable accept term and condition, privacy
                initTermsAcceptance();

                initShowPassword();
            });

            // Going back (e.g. from the password screen) restores the page with the button the inline onsubmit disabled
            window.addEventListener('pageshow', function() {
                document.querySelectorAll('.login-btn').forEach(el => el.disabled = false);
            });
        </script>
    </head>

    <body>
        <#nested "header">
        <div class="main container-fluid min-vh-100 px-0">
            <div class="row g-0">
                <div class="col-lg-6" id="banner"></div>
                <div class="col-lg-6 d-flex justify-content-center align-items-center flex-column p-5">
                    <img width="186" src="${url.resourcesPath}/img/logo.svg" alt="OpenTeleRehab logo">
                    <div class="block block-transparent block-rounded w-100 overflow-hidden mt-5">
                        <div class="block-content bg-white">
                            <div class="p-5 pb-0">
                                <div class="d-flex justify-content-end align-items-center">
                                    <@icon.globe class="bi-lg me-3"/>
                                    <select id="languageSelector" class="form-select form-select-sm w-auto"></select>
                                </div>
                            </div>
                            <#nested "form">
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </body>
</html>
</#macro>
