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

        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('   ');
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleForgotPassword.ErrorForgotPasswordResponse);
    }

    @isTest
    static void testForgotPasswordNonExistentUser() {
        setupRestContext();

        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('nonexistent@test.com');
        Test.stopTest();

        // Site.forgotPassword with invalid user either succeeds silently or throws
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testResponseClasses() {
        UIBundleForgotPassword.SuccessForgotPasswordResponse success =
            new UIBundleForgotPassword.SuccessForgotPasswordResponse();
        System.assertNotEquals(null, success);

        UIBundleForgotPassword.ErrorForgotPasswordResponse error =
            new UIBundleForgotPassword.ErrorForgotPasswordResponse('test error');
        System.assertNotEquals(null, error);
    }
}
