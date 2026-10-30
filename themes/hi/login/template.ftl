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
                <link href="${url.resourcesPath}/${style}?v=2.0" rel="stylesheet" />
            </#list>
        </#if>
        <script>
            const setText = function(selector, value) {
                document.querySelectorAll(selector).forEach(el => el.textContent = value);
            };

            const setAttr = function(selector, name, value) {
                document.querySelectorAll(selector).forEach(el => el.setAttribute(name, value));
            };

            // Translations come from the API, so by default only links and basic formatting are kept
            const TEXT_TAGS = ['A', 'B', 'STRONG', 'I', 'EM', 'BR'];
            // The about page is admin-authored rich text (see admin-service templates/default.blade.php)
            const PAGE_TAGS = TEXT_TAGS.concat(['DIV', 'SPAN', 'P', 'H1', 'H2', 'H3', 'H4', 'H5', 'H6', 'UL', 'OL', 'LI',
                'U', 'S', 'SUB', 'SUP', 'BLOCKQUOTE', 'PRE', 'CODE', 'HR', 'IMG', 'TABLE', 'THEAD', 'TBODY', 'TR', 'TH', 'TD']);
            const PAGE_ATTRS = ['href', 'src', 'alt', 'title', 'class', 'style', 'colspan', 'rowspan'];

            const sanitizeHtml = function(html, allowedTags = TEXT_TAGS, allowedAttrs = ['href']) {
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
                        Array.from(child.attributes).forEach(attr => {
                            const isUrl = ['href', 'src'].includes(attr.name);
                            // Absolute http(s) or same-origin paths only, so no javascript: or data: URLs
                            if (!allowedAttrs.includes(attr.name) || (isUrl && !/^(https?:\/\/|\/(?!\/))/i.test(attr.value))) {
                                child.removeAttribute(attr.name);
                            }
                        });
                        if (child.tagName === 'A' && child.hasAttribute('href')) {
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
                ['back_to.login.page', '.back-to-login-page'],
                ['remember.this.device', '.remember-this-device'],
                ['error.email', '#username[data-missing-message]', 'data-missing-message'],
                ['error.email.format', '#username[data-invalid-email-message]', 'data-invalid-email-message'],
                ['login.error_message.missing_password', '#password[data-missing-message]', 'data-missing-message'],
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

            const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

            // Show field errors in the page's own alert instead of the browser's tooltip.
            // Inputs opt in with data-missing-message, and data-invalid-email-message for an email format check.
            const initFieldValidation = function() {
                document.querySelectorAll('form').forEach(form => {
                    const input = form.querySelector('[data-missing-message]');
                    if (!input) {
                        return;
                    }
                    form.addEventListener('submit', function(e) {
                        const value = input.value.trim();
                        let message;
                        if (!value) {
                            message = input.dataset.missingMessage;
                        } else if (input.dataset.invalidEmailMessage && !EMAIL_PATTERN.test(value)) {
                            message = input.dataset.invalidEmailMessage;
                        } else {
                            return;
                        }
                        e.preventDefault();
                        // An inline onsubmit may have already disabled the button
                        form.querySelectorAll('[type="submit"]').forEach(el => el.disabled = false);

                        let alert = document.getElementById('login-error');
                        if (!alert) {
                            alert = document.createElement('div');
                            alert.id = 'login-error';
                            alert.className = 'alert alert-danger login-error-message';
                            alert.setAttribute('role', 'alert');
                            form.parentNode.insertBefore(alert, form);
                        }
                        alert.textContent = message;

                        input.classList.add('is-invalid');
                        input.setAttribute('aria-invalid', 'true');
                        input.setAttribute('aria-describedby', 'login-error');
                        input.focus();
                    });
                });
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
                let realmName = '${realm.name}';
                let portalName = 'Admin Portal';
                let item;

                if (realmName.includes('therapist')) {
                    item = findTranslation(translations, 'common.therapist_portal');
                    portalName = item ? item.value : 'Therapist Portal';
                } else {
                    item = findTranslation(translations, 'common.admin_portal');
                    portalName = item ? item.value : 'Admin Portal';
                }
                setText('.title', portalName);

                applyTranslations(translations);

                const loginErrorElement = document.querySelector('.login-error-message');
                const loginErrorMessage = Array.from(document.querySelectorAll('.login-error-message')).map(el => el.textContent).join('');
                // Split username/password screens tag their errors; fall back to the generic message when no specific translation exists
                const errorTranslationKeys = {
                    'missing-email': ['error.email'],
                    'invalid-email': ['login.error_message.invalid_email', 'login.error_message.invalid_user'],
                    'missing-password': ['login.error_message.missing_password'],
                    'invalid-password': ['login.error_message.invalid_password', 'login.error_message.invalid_user'],
                };
                const errorType = loginErrorElement ? loginErrorElement.dataset.error : '';
                let errorLogin = findTranslation(translations, 'login.error');
                if (errorTranslationKeys[errorType]) {
                    errorLogin = errorTranslationKeys[errorType].map(key => findTranslation(translations, key)).find(Boolean);
                } else if (loginErrorMessage.includes('Incorrect')) {
                    errorLogin = findTranslation(translations, 'login.error_message.invalid_user');
                } else if (loginErrorMessage.includes('timed out')) {
                    errorLogin = findTranslation(translations, 'login.error_message.time_out');
                }
                errorLogin && setText('.login-error-message', errorLogin.value);
            };

            // Override the theme's default button and link colours (login.css) with the realm's colour scheme
            const applyColorScheme = function(colorScheme) {
                const primary = colorScheme.primary_color;
                const secondary = colorScheme.secondary_color || primary;
                // The values go into a stylesheet, so only accept real colours
                if (!CSS.supports('color', primary) || !CSS.supports('color', secondary)) {
                    return;
                }
                const style = document.createElement('style');
                style.textContent = [
                    '.main { background-color: ' + primary + '; }',
                    '.btn-primary { --bs-btn-bg: ' + primary + '; --bs-btn-hover-bg: ' + primary + '; --bs-btn-active-bg: ' + primary + '; --bs-btn-disabled-bg: ' + primary + '; }',
                    '.btn-outline-primary { --bs-btn-color: ' + primary + '; --bs-btn-hover-bg: ' + primary + '; --bs-btn-active-bg: ' + primary + '; --bs-btn-disabled-color: ' + primary + '; }',
                    '.btn-primary, .btn-outline-primary { --bs-btn-border-color: ' + primary + '; --bs-btn-hover-border-color: ' + primary + '; --bs-btn-active-border-color: ' + primary + '; --bs-btn-disabled-border-color: ' + primary + '; }',
                    'a:not(.btn), .ask-otp-configuration-skip-btn { color: ' + primary + '; }',
                    'a:not(.btn):hover, .ask-otp-configuration-skip-btn:hover { color: ' + secondary + '; }',
                ].join('\n');
                document.head.appendChild(style);
            };

            document.addEventListener('DOMContentLoaded', function () {
                let url = new URL(window.location.href);
                let origin = url.origin.replace('therapist', 'admin');
                let realmName = '${realm.name}';
                let appUrl = realmName.includes('therapist') ? '${properties.THERAPIST_APP_URL}' : '${properties.ADMIN_APP_URL}';
                let language = getPreferredLanguage();

                // Get about us page
                fetch(origin + '/api/admin/page/static?url-segment=about-us&platform=' + (realmName.includes('therapist') ? 'therapist_portal' : 'admin_portal') + '&lang=' + (language))
                    .then(response => response.ok ? response.text() : Promise.reject(response))
                    .then(data => document.getElementById('about').innerHTML = sanitizeHtml(data, PAGE_TAGS, PAGE_ATTRS))
                    .catch(logError);

                // Get translation
                getJson(appUrl + '/api/admin/translation/i18n/admin_portal?lang=' + (language))
                    .then(data => translate(data.data))
                    .catch(logError);

                // Get languages
                initLanguageSelector(appUrl + '/api/admin/language', language);

                // Get color scheme
                getJson(origin + '/api/admin/color-scheme')
                    .then(data => data.data && applyColorScheme(data.data))
                    .catch(logError);

                // Append Term&Condition and Privacy link
                setAttr('#termConditionLink', 'href', `${properties.THERAPIST_APP_URL}/api/admin/page/term-condition?lang=` + language);
                setAttr('#privacyLink', 'href', `${properties.THERAPIST_APP_URL}/api/admin/page/privacy?lang=` + language);

                // Enable/disable accept term and condition, privacy
                initTermsAcceptance();

                initShowPassword();

                initFieldValidation();
            });

            // Going back (e.g. from the password screen) restores the page with the button the inline onsubmit disabled
            window.addEventListener('pageshow', function() {
                document.querySelectorAll('.login-btn').forEach(el => el.disabled = false);
            });
        </script>
    </head>

    <body>
        <#nested "header">
        <div class="main container-fluid min-vh-100">
            <div class="row">
                <div class="col-lg-6 px-5">
                    <div class="d-flex justify-content-center align-items-center flex-column">
                        <img class="logo" width="185" height="80" src="${url.resourcesPath}/img/logo.svg" alt="OpenTeleRehab logo">
                        <h4 class="title text-white mb-5">${(realm.name == 'hi-therapist')?then('Therapist Portal', 'Admin Portal') }</h4>
                    </div>
                    <div class="d-flex justify-content-center align-items-center">
                        <div class="block block-transparent block-rounded w-100 mb-0 overflow-hidden">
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
                    <div class="d-flex justify-content-center align-items-center mb-4 mt-1">
                        <span class="text-white">Powered by:</span>
                        <img class="ms-1 mb-2" width="21" src="${url.resourcesPath}/img/hi-logo.png" alt="OpenTeleRehab logo">
                    </div>
                </div>
                <div class="col-lg-6 px-0 d-flex">
                    <div id="about" class="d-flex flex-column flex-grow-1 bg-white"></div>
                </div>
            </div>
        </div>
    </body>
</html>
</#macro>
