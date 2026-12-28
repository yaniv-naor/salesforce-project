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

        // Without a Site context, Site.changePassword throws — hits the catch block
        System.assert(result instanceof UIBundleChangePassword.ErrorPasswordChangeResponse);
    }

    @isTest
    static void testChangePasswordNullInputs() {
        setupRestContext();

        Test.startTest();
        UIBundleChangePassword.PasswordChangeResponse result =
            UIBundleChangePassword.changePassword(null, null);
        Test.stopTest();

        System.assert(result instanceof UIBundleChangePassword.ErrorPasswordChangeResponse);
    }

    @isTest
    static void testResponseClasses() {
        UIBundleChangePassword.SuccessPasswordChangeResponse success =
            new UIBundleChangePassword.SuccessPasswordChangeResponse();
        System.assertNotEquals(null, success);

        UIBundleChangePassword.ErrorPasswordChangeResponse error =
            new UIBundleChangePassword.ErrorPasswordChangeResponse('test error');
        System.assertNotEquals(null, error);
    }
}
