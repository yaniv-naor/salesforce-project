@isTest
private class UIBundleSocialLoginConfig_Test {

    private static void setRequest(String startUrlValue) {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/social-login-config';
        req.httpMethod = 'GET';
        if (startUrlValue != null) { req.params.put('startURL', startUrlValue); }
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    // ---- Error path (no community context) ----

    @isTest
    static void testGetConfigNoSiteContext() {
        setRequest('/');
        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();
        System.assertNotEquals(null, result);
        System.assertEquals(0, result.authProviders.size());
        System.assertEquals(0, result.samlProviders.size());
        System.assertEquals(null, result.autoRedirectUrl);
    }

    @isTest
    static void testGetConfigNoStartUrl() {
        setRequest(null);
        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();
        System.assertNotEquals(null, result);
    }

    // ---- Happy path with mocks: no providers ----

    @isTest
    static void testGetConfigMockEmpty() {
        setRequest('/');
        UIBundleSocialLoginConfig.mockAuthConfig = true;

        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();

        System.assertNotEquals(null, result);
        System.assertEquals(0, result.authProviders.size());
        System.assertEquals(0, result.samlProviders.size());
        System.assertEquals(null, result.autoRedirectUrl);
    }

    // ---- Happy path: multiple providers (no auto-redirect) ----

    @isTest
    static void testGetConfigMockMultipleProviders() {
        setRequest('/dashboard');
        UIBundleSocialLoginConfig.mockAuthConfig = true;
        UIBundleSocialLoginConfig.mockAuthProviders = new List<UIBundleSocialLoginConfig.AuthProviderInfo>{
            new UIBundleSocialLoginConfig.AuthProviderInfo('Google', 'Google', 'icon.png', 'https://sso1'),
            new UIBundleSocialLoginConfig.AuthProviderInfo('Facebook', 'Facebook', 'icon2.png', 'https://sso2')
        };
        UIBundleSocialLoginConfig.mockSamlProviders = new List<UIBundleSocialLoginConfig.SamlProviderInfo>();

        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();

        System.assertEquals(2, result.authProviders.size());
        System.assertEquals(0, result.samlProviders.size());
        System.assertEquals(null, result.autoRedirectUrl);
    }

    // ---- Happy path: single auth provider, no username/password → auto-redirect ----

    @isTest
    static void testGetConfigMockSingleAuthProviderAutoRedirect() {
        setRequest('/');
        UIBundleSocialLoginConfig.mockAuthConfig = true;
        UIBundleSocialLoginConfig.mockUsernamePasswordEnabled = false;
        UIBundleSocialLoginConfig.mockAuthProviders = new List<UIBundleSocialLoginConfig.AuthProviderInfo>{
            new UIBundleSocialLoginConfig.AuthProviderInfo('Google', 'Google', 'icon.png', 'https://sso-google')
        };
        UIBundleSocialLoginConfig.mockSamlProviders = new List<UIBundleSocialLoginConfig.SamlProviderInfo>();

        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();

        System.assertEquals(1, result.authProviders.size());
        System.assertEquals('https://sso-google', result.autoRedirectUrl);
    }

    // ---- Happy path: single SAML provider, no username/password → auto-redirect ----

    @isTest
    static void testGetConfigMockSingleSamlProviderAutoRedirect() {
        setRequest('/');
        UIBundleSocialLoginConfig.mockAuthConfig = true;
        UIBundleSocialLoginConfig.mockUsernamePasswordEnabled = false;
        UIBundleSocialLoginConfig.mockAuthProviders = new List<UIBundleSocialLoginConfig.AuthProviderInfo>();
        UIBundleSocialLoginConfig.mockSamlProviders = new List<UIBundleSocialLoginConfig.SamlProviderInfo>{
            new UIBundleSocialLoginConfig.SamlProviderInfo('001', 'Corp SAML', 'https://saml-sso')
        };

        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();

        System.assertEquals(1, result.samlProviders.size());
        System.assertEquals('https://saml-sso', result.autoRedirectUrl);
    }

    // ---- Happy path: single provider but username/password enabled → no auto-redirect ----

    @isTest
    static void testGetConfigMockSingleProviderWithUsernamePassword() {
        setRequest('/');
        UIBundleSocialLoginConfig.mockAuthConfig = true;
        UIBundleSocialLoginConfig.mockUsernamePasswordEnabled = true;
        UIBundleSocialLoginConfig.mockAuthProviders = new List<UIBundleSocialLoginConfig.AuthProviderInfo>{
            new UIBundleSocialLoginConfig.AuthProviderInfo('Google', 'Google', 'icon.png', 'https://sso')
        };
        UIBundleSocialLoginConfig.mockSamlProviders = new List<UIBundleSocialLoginConfig.SamlProviderInfo>();

        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();

        System.assertEquals(null, result.autoRedirectUrl);
    }

    // ---- Inner class constructors ----

    @isTest
    static void testInnerClassConstructors() {
        UIBundleSocialLoginConfig.AuthProviderInfo a = new UIBundleSocialLoginConfig.AuthProviderInfo('dev', 'friendly', 'icon', 'sso');
        System.assertEquals('dev', a.developerName);
        System.assertEquals('friendly', a.friendlyName);
        System.assertEquals('icon', a.iconUrl);
        System.assertEquals('sso', a.ssoUrl);

        UIBundleSocialLoginConfig.SamlProviderInfo s = new UIBundleSocialLoginConfig.SamlProviderInfo('id', 'label', 'sso');
        System.assertEquals('id', s.id);
        System.assertEquals('label', s.masterLabel);
        System.assertEquals('sso', s.ssoUrl);

        UIBundleSocialLoginConfig.SocialLoginConfigResponse r = new UIBundleSocialLoginConfig.SocialLoginConfigResponse(
            new List<UIBundleSocialLoginConfig.AuthProviderInfo>{ a },
            new List<UIBundleSocialLoginConfig.SamlProviderInfo>{ s },
            'redirect'
        );
        System.assertEquals(1, r.authProviders.size());
        System.assertEquals(1, r.samlProviders.size());
        System.assertEquals('redirect', r.autoRedirectUrl);
    }

    // ---- Open-redirect sanitization ----

    @isTest
    static void resolveStartUrlRejectsAbsoluteUrl() { assertNotReflected('https://evil-attacker.com'); }

    @isTest
    static void resolveStartUrlRejectsProtocolRelativeUrl() { assertNotReflected('//evil-attacker.com'); }

    @isTest
    static void resolveStartUrlRejectsBackslashVariant() { assertNotReflected('/\\evil-attacker.com'); }

    @isTest
    static void resolveStartUrlRejectsEncodedBypass() { assertNotReflected('%2f%2fevil-attacker.com'); }

    @isTest
    static void resolveStartUrlAllowsRelativePath() {
        setRequest('/dashboard');
        String resolved = UIBundleSocialLoginConfig.resolveStartUrl();
        System.assertNotEquals(null, resolved);
        System.assert(resolved.endsWith('/dashboard'));
    }

    @isTest
    static void getConfigWithMaliciousStartUrl() {
        setRequest('https://evil-attacker.com');
        UIBundleSocialLoginConfig.SocialLoginConfigResponse result = UIBundleSocialLoginConfig.getConfig();
        System.assertNotEquals(null, result);
        System.assertEquals(0, result.authProviders.size());
    }

    private static void assertNotReflected(String maliciousStartUrl) {
        setRequest(maliciousStartUrl);
        String resolved = UIBundleSocialLoginConfig.resolveStartUrl();
        String safe = resolved == null ? '' : resolved;
        System.assert(!safe.contains('evil-attacker'));
    }
}
