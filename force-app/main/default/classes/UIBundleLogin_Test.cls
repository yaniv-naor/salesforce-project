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
        System.assert(result instanceof UIBundleLogin.ErrorLoginResponse);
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
        System.assert(result instanceof UIBundleLogin.ErrorLoginResponse);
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
    static void testLoginInvalidCredentials() {
        setupRestContext();

        Test.startTest();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('invalid@test.com', 'wrongpass', '/start');
        Test.stopTest();

        System.assert(result instanceof UIBundleLogin.ErrorLoginResponse);
    }

    @isTest
    static void testResponseClasses() {
        UIBundleLogin.SuccessLoginResponse success = new UIBundleLogin.SuccessLoginResponse('/home');
        System.assertEquals(true, success.success);
        System.assertEquals('/home', success.redirectUrl);

        UIBundleLogin.ErrorLoginResponse errorSingle = new UIBundleLogin.ErrorLoginResponse('error');
        System.assertEquals(1, errorSingle.errors.size());

        UIBundleLogin.ErrorLoginResponse errorMulti = new UIBundleLogin.ErrorLoginResponse(
            new List<String>{ 'err1', 'err2' }
        );
        System.assertEquals(2, errorMulti.errors.size());
    }
}
