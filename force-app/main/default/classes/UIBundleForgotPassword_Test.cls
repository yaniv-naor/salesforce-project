@isTest
private class UIBundleForgotPassword_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/forgot-password';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    // ---- Validation: blank username ----

    @isTest
    static void testForgotPasswordBlankUsername() {
        setupRestContext();
        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('   ');
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testForgotPasswordEmptyString() {
        setupRestContext();
        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('');
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    // ---- Success path (Site.forgotPassword doesn't throw) ----

    @isTest
    static void testForgotPasswordSuccess() {
        setupRestContext();
        UIBundleForgotPassword.testForgotPasswordThrows = false;

        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('user@test.com');
        Test.stopTest();

        System.assert(result instanceof UIBundleForgotPassword.SuccessForgotPasswordResponse);
    }

    // ---- Error path (Site.forgotPassword throws) ----

    @isTest
    static void testForgotPasswordThrowsException() {
        setupRestContext();
        UIBundleForgotPassword.testForgotPasswordThrows = true;

        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('user@test.com');
        Test.stopTest();

        System.assertEquals(500, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleForgotPassword.ErrorForgotPasswordResponse);
    }

    // ---- Trim and lowercase ----

    @isTest
    static void testForgotPasswordTrimsInput() {
        setupRestContext();
        UIBundleForgotPassword.testForgotPasswordThrows = false;

        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('  User@Test.COM  ');
        Test.stopTest();

        System.assert(result instanceof UIBundleForgotPassword.SuccessForgotPasswordResponse);
    }
}
