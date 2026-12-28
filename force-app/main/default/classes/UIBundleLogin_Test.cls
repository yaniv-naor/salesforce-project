@isTest
private class UIBundleLogin_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/login';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    // ---- Validation tests ----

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

    // ---- Site.login returns null (login failed) ----

    @isTest
    static void testLoginReturnsNull() {
        setupRestContext();
        UIBundleLogin.testLoginResult = null;

        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', null);
        Test.stopTest();

        System.assertEquals(401, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleLogin.ErrorLoginResponse);
    }

    // ---- Site.login returns a PageReference (success) ----

    @isTest
    static void testLoginSuccess() {
        setupRestContext();
        UIBundleLogin.testLoginResult = new PageReference('/home');

        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', '/start');
        Test.stopTest();

        System.assert(result instanceof UIBundleLogin.SuccessLoginResponse);
        UIBundleLogin.SuccessLoginResponse successResp = (UIBundleLogin.SuccessLoginResponse) result;
        System.assertEquals(true, successResp.success);
        System.assertNotEquals(null, successResp.redirectUrl);
    }

    // ---- Site.login throws exception ----

    @isTest
    static void testLoginThrowsException() {
        setupRestContext();
        UIBundleLogin.testLoginThrows = true;

        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', null);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse errorResp = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(errorResp.errors.contains('Invalid username or password.'));
    }

    // ---- Response class coverage ----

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
    }

    @isTest
    static void testErrorLoginResponseMultipleMessages() {
        UIBundleLogin.ErrorLoginResponse errorResp = new UIBundleLogin.ErrorLoginResponse(
            new List<String>{ 'err1', 'err2' }
        );
        System.assertEquals(2, errorResp.errors.size());
    }
}
