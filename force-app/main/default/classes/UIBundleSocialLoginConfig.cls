@RestResource(urlMapping='/auth/social-login-config')
global with sharing class UIBundleSocialLoginConfig {

    @TestVisible
    private static Boolean mockAuthConfig = false;
    @TestVisible
    private static List<AuthProviderInfo> mockAuthProviders;
    @TestVisible
    private static List<SamlProviderInfo> mockSamlProviders;
    @TestVisible
    private static Boolean mockUsernamePasswordEnabled = true;

    @HttpGet
    global static SocialLoginConfigResponse getConfig() {
        try {
            String startUrl = resolveStartUrl();

            List<AuthProviderInfo> authProviders;
            List<SamlProviderInfo> samlProviders;
            Boolean usernamePasswordEnabled;

            if (mockAuthConfig) {
                authProviders = mockAuthProviders != null ? mockAuthProviders : new List<AuthProviderInfo>();
                samlProviders = mockSamlProviders != null ? mockSamlProviders : new List<SamlProviderInfo>();
                usernamePasswordEnabled = mockUsernamePasswordEnabled;
            } else {
                authProviders = new List<AuthProviderInfo>();
                samlProviders = new List<SamlProviderInfo>();
                String communityUrl = Site.getBaseUrl();
                Auth.AuthConfiguration authConfig = new Auth.AuthConfiguration(communityUrl, startUrl);

                List<AuthProvider> rawAuthProviders = authConfig.getAuthProviders();
                for (AuthProvider ap : rawAuthProviders) {
                    String ssoUrl = Auth.AuthConfiguration.getAuthProviderSsoDomainUrl(
                        communityUrl, startUrl, ap.DeveloperName
                    );
                    authProviders.add(new AuthProviderInfo(ap.DeveloperName, ap.FriendlyName, ap.IconUrl, ssoUrl));
                }

                List<SamlSsoConfig> rawSamlProviders = authConfig.getSamlProviders();
                for (SamlSsoConfig saml : rawSamlProviders) {
                    String ssoUrl = Auth.AuthConfiguration.getSamlSsoUrl(communityUrl, startUrl, saml.Id);
                    samlProviders.add(new SamlProviderInfo(saml.Id, saml.MasterLabel, ssoUrl));
                }

                usernamePasswordEnabled = authConfig.getUsernamePasswordEnabled();
            }

            String autoRedirectUrl = null;
            Integer totalProviders = authProviders.size() + samlProviders.size();
            if (totalProviders == 1 && !usernamePasswordEnabled) {
                if (!authProviders.isEmpty()) {
                    autoRedirectUrl = authProviders[0].ssoUrl;
                } else if (!samlProviders.isEmpty()) {
                    autoRedirectUrl = samlProviders[0].ssoUrl;
                }
            }

            return new SocialLoginConfigResponse(authProviders, samlProviders, autoRedirectUrl);
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'UIBundleSocialLoginConfig error: ' + ex.getMessage());
            return new SocialLoginConfigResponse(
                new List<AuthProviderInfo>(),
                new List<SamlProviderInfo>(),
                null
            );
        }
    }

    @TestVisible
    private static String resolveStartUrl() {
        return UIBundleAuthUtils.getSanitizedStartUrl(
            RestContext.request.params.get('startURL'),
            Site.getPathPrefix()
        );
    }

    global class SocialLoginConfigResponse {
        global List<AuthProviderInfo> authProviders;
        global List<SamlProviderInfo> samlProviders;
        global String autoRedirectUrl;
        global SocialLoginConfigResponse(List<AuthProviderInfo> authProviders, List<SamlProviderInfo> samlProviders, String autoRedirectUrl) {
            this.authProviders = authProviders;
            this.samlProviders = samlProviders;
            this.autoRedirectUrl = autoRedirectUrl;
        }
    }

    global class AuthProviderInfo {
        global String developerName;
        global String friendlyName;
        global String iconUrl;
        global String ssoUrl;
        global AuthProviderInfo(String developerName, String friendlyName, String iconUrl, String ssoUrl) {
            this.developerName = developerName;
            this.friendlyName = friendlyName;
            this.iconUrl = iconUrl;
            this.ssoUrl = ssoUrl;
        }
    }

    global class SamlProviderInfo {
        global String id;
        global String masterLabel;
        global String ssoUrl;
        global SamlProviderInfo(String id, String masterLabel, String ssoUrl) {
            this.id = id;
            this.masterLabel = masterLabel;
            this.ssoUrl = ssoUrl;
        }
    }
}
