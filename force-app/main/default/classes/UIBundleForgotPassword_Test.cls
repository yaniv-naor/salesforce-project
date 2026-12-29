@isTest
private class UIBundleForgotPassword_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/forgot-password';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void testForgotPasswordBlankUsername() {
        setupRestContext();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('   ');
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testForgotPasswordEmptyString() {
        setupRestContext();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('');
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testForgotPasswordSuccess() {
        setupRestContext();
        UIBundleForgotPassword.mockSiteForgotPassword = true;
        UIBundleForgotPassword.mockForgotPasswordThrows = false;

        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('user@test.com');

        System.assert(result instanceof UIBundleForgotPassword.SuccessForgotPasswordResponse);
    }

    @isTest
    static void testForgotPasswordThrowsException() {
        setupRestContext();
        UIBundleForgotPassword.mockSiteForgotPassword = true;
        UIBundleForgotPassword.mockForgotPasswordThrows = true;

        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('user@test.com');

        System.assertEquals(500, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleForgotPassword.ErrorForgotPasswordResponse);
    }

    @isTest
    static void testForgotPasswordTrimsInput() {
        setupRestContext();
        UIBundleForgotPassword.mockSiteForgotPassword = true;

        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('  User@Test.COM  ');

        System.assert(result instanceof UIBundleForgotPassword.SuccessForgotPasswordResponse);
    }
}
