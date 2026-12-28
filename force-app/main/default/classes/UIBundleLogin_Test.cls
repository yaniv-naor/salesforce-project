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
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin(null, 'password123', null);
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse err = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(err.errors.contains('Email is required.'));
    }

    @isTest
    static void testLoginMissingPassword() {
        setupRestContext();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('test@test.com', null, null);
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse err = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(err.errors.contains('Password is required.'));
    }

    @isTest
    static void testLoginMissingBothFields() {
        setupRestContext();
        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('', '', null);
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse err = (UIBundleLogin.ErrorLoginResponse) result;
        System.assertEquals(2, err.errors.size());
    }

    @isTest
    static void testLoginReturnsNull() {
        setupRestContext();
        UIBundleLogin.mockSiteLogin = true;
        UIBundleLogin.mockLoginResult = null;

        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', null);

        System.assertEquals(401, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleLogin.ErrorLoginResponse);
    }

    @isTest
    static void testLoginSuccess() {
        setupRestContext();
        UIBundleLogin.mockSiteLogin = true;
        UIBundleLogin.mockLoginResult = new PageReference('/home');

        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', '/start');

        System.assert(result instanceof UIBundleLogin.SuccessLoginResponse);
        UIBundleLogin.SuccessLoginResponse s = (UIBundleLogin.SuccessLoginResponse) result;
        System.assertEquals(true, s.success);
        System.assertNotEquals(null, s.redirectUrl);
    }

    @isTest
    static void testLoginThrowsException() {
        setupRestContext();
        UIBundleLogin.mockSiteLogin = true;
        UIBundleLogin.mockLoginThrows = true;

        UIBundleLogin.LoginResponse result = UIBundleLogin.doLogin('user@test.com', 'pass123', null);

        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleLogin.ErrorLoginResponse err = (UIBundleLogin.ErrorLoginResponse) result;
        System.assert(err.errors.contains('Invalid username or password.'));
    }

    @isTest
    static void testSuccessLoginResponse() {
        UIBundleLogin.SuccessLoginResponse s = new UIBundleLogin.SuccessLoginResponse('/x');
        System.assertEquals(true, s.success);
        System.assertEquals('/x', s.redirectUrl);
    }

    @isTest
    static void testErrorLoginResponseSingle() {
        UIBundleLogin.ErrorLoginResponse e = new UIBundleLogin.ErrorLoginResponse('err');
        System.assertEquals(1, e.errors.size());
    }

    @isTest
    static void testErrorLoginResponseMulti() {
        UIBundleLogin.ErrorLoginResponse e = new UIBundleLogin.ErrorLoginResponse(new List<String>{ 'a', 'b' });
        System.assertEquals(2, e.errors.size());
    }
}
