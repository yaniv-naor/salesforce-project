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

    @isTest
    static void testForgotPasswordNonExistentUser() {
        setupRestContext();
        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('nonexistent_user_xyz@test.com');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testForgotPasswordValidFormat() {
        setupRestContext();
        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('valid.email@example.com');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testForgotPasswordWithSpaces() {
        setupRestContext();
        Test.startTest();
        UIBundleForgotPassword.ForgotPasswordResponse result =
            UIBundleForgotPassword.forgotPassword('  valid.email@example.com  ');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }
}
