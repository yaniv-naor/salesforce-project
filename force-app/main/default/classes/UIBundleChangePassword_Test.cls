@isTest
private class UIBundleChangePassword_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/change-password';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void testChangePasswordSuccess() {
        setupRestContext();
        UIBundleChangePassword.mockSiteChangePassword = true;

        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword('newPass123!', 'oldPass123!');

        System.assert(result instanceof UIBundleChangePassword.SuccessPasswordChangeResponse);
    }

    @isTest
    static void testChangePasswordSecurityException() {
        setupRestContext();
        UIBundleChangePassword.mockSiteChangePassword = true;
        UIBundleChangePassword.mockChangePasswordThrows = true;
        UIBundleChangePassword.mockThrowsSecurityException = true;

        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword('newPass123!', 'oldPass123!');

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleChangePassword.ErrorPasswordChangeResponse);
    }

    @isTest
    static void testChangePasswordSystemError() {
        setupRestContext();
        UIBundleChangePassword.mockSiteChangePassword = true;
        UIBundleChangePassword.mockChangePasswordThrows = true;
        UIBundleChangePassword.mockThrowsSecurityException = false;

        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword('newPass123!', 'oldPass123!');

        System.assertEquals(500, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleChangePassword.ErrorPasswordChangeResponse);
    }

    @isTest
    static void testChangePasswordNullInputs() {
        setupRestContext();
        UIBundleChangePassword.mockSiteChangePassword = true;

        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword(null, null);

        System.assert(result instanceof UIBundleChangePassword.SuccessPasswordChangeResponse);
    }
}
