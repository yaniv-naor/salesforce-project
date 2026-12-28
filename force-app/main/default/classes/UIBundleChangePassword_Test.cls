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
    static void testChangePasswordNoSiteContext() {
        setupRestContext();

        Test.startTest();
        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword('newPass123!', 'oldPass123!');
        Test.stopTest();

        System.assertNotEquals(null, result);
    }

    @isTest
    static void testChangePasswordNullInputs() {
        setupRestContext();

        Test.startTest();
        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword(null, null);
        Test.stopTest();

        System.assertNotEquals(null, result);
    }

    @isTest
    static void testChangePasswordEmptyStrings() {
        setupRestContext();

        Test.startTest();
        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword('', '');
        Test.stopTest();

        System.assertNotEquals(null, result);
    }
}
