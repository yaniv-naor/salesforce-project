@isTest
private class UIBundleLogin_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/login';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void testLoginMissingEmail() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin(null, 'password123', null);
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse errorResp = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(errorResp.errors.contains('Email is required.'));
    }

    @isTest
    static void testLoginMissingPassword() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('test@test.com', null, null);
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse errorResp = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(errorResp.errors.contains('Password is required.'));
    }

    @isTest
    static void testLoginMissingBothFields() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('', '', null);
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse errorResp = (UIBundleLogin.ErrorLoginResponse) result;
        System.assertEquals(2, errorResp.errors.size());
    }

    @isTest
    static void testLoginBlankEmail() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('   ', 'password123', null);
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testLoginBlankPassword() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('test@test.com', '   ', null);
        Test.stopTest();
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testLoginInvalidCredentials() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('invalid@test.com', 'wrongpass', null);
        Test.stopTest();
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testLoginInvalidCredentialsWithStartUrl() {
        setupRestContext();
        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('invalid@test.com', 'wrongpass', '/home');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testSuccessLoginResponse() {
        UIBundleLogin.SuccessLoginResponse success = new UIBundleLogin.SuccessLoginResponse('/home');
        System.assertEquals(true, success.success);
        System.assertEquals('/home', success.redirectUrl);
    }

    @isTest
    static void testErrorLoginResponseSingleMessage() {
        UIBundleLogin.ErrorLoginResponse errorResp = new UIBundleLogin.ErrorLoginResponse('error');
        System.assertEquals(1, errorResp.errors.size());
        System.assertEquals('error', errorResp.errors[0]);
    }

    @isTest
    static void testErrorLoginResponseMultipleMessages() {
        UIBundleLogin.ErrorLoginResponse errorResp = new UIBundleLogin.ErrorLoginResponse(
            new List<String>{ 'err1', 'err2', 'err3' }
        );
        System.assertEquals(3, errorResp.errors.size());
    }
}
