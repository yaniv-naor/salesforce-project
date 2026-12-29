@isTest
private class UIBundleRegistration_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/register';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    private static void enableMocks() {
        UIBundleRegistration.mockSiteMethods = true;
    }

    @isTest
    static void testRegistrationMissingFirstName() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'test@test.com'; r.firstName = ''; r.lastName = 'Test'; r.password = 'Test1234!';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testRegistrationMissingLastName() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'test@test.com'; r.firstName = 'Test'; r.lastName = ''; r.password = 'Test1234!';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testRegistrationMissingPassword() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'test@test.com'; r.firstName = 'Test'; r.lastName = 'User'; r.password = '';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testRegistrationMissingAllFields() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = ''; r.firstName = ''; r.lastName = ''; r.password = '';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleRegistration.ErrorRegistrationResponse err = (UIBundleRegistration.ErrorRegistrationResponse) result;
        System.assert(err.errors.size() >= 3);
    }

    @isTest
    static void testRegistrationNullFields() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testRegistrationInvalidEmail() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'not-an-email'; r.firstName = 'Test'; r.lastName = 'User'; r.password = 'Test1234!';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    @isTest
    static void testRegistrationSuccess() {
        setupRestContext();
        enableMocks();
        UIBundleRegistration.mockLoginResult = new PageReference('/home');

        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'newuser_unique_xyz@test.com'; r.firstName = 'Test'; r.lastName = 'User'; r.password = 'Test1234!';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);

        System.assert(result instanceof UIBundleRegistration.SuccessRegistrationResponse);
        UIBundleRegistration.SuccessRegistrationResponse s = (UIBundleRegistration.SuccessRegistrationResponse) result;
        System.assertEquals(true, s.success);
    }

    @isTest
    static void testRegistrationSuccessNullLogin() {
        setupRestContext();
        enableMocks();
        UIBundleRegistration.mockLoginResult = null;

        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'newuser_unique_abc@test.com'; r.firstName = 'Test'; r.lastName = 'User'; r.password = 'Test1234!';
        r.startUrl = '/dashboard';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);

        System.assert(result instanceof UIBundleRegistration.SuccessRegistrationResponse);
    }

    @isTest
    static void testRegistrationPasswordValidationFails() {
        setupRestContext();
        enableMocks();
        UIBundleRegistration.mockValidatePasswordThrows = true;
        UIBundleRegistration.mockValidatePasswordError = 'Password must be at least 8 characters';

        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'newuser_pass_fail@test.com'; r.firstName = 'Test'; r.lastName = 'User'; r.password = 'weak';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    @isTest
    static void testRegistrationCreateUserFails() {
        setupRestContext();
        enableMocks();
        UIBundleRegistration.mockCreateUserThrows = true;

        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        r.email = 'newuser_create_fail@test.com'; r.firstName = 'Test'; r.lastName = 'User'; r.password = 'Test1234!';
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(r);

        System.assertEquals(500, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    @isTest
    static void testSuccessRegistrationResponse() {
        UIBundleRegistration.SuccessRegistrationResponse s = new UIBundleRegistration.SuccessRegistrationResponse('/x');
        System.assertEquals(true, s.success);
        System.assertEquals('/x', s.redirectUrl);
    }

    @isTest
    static void testErrorRegistrationResponseSingle() {
        UIBundleRegistration.ErrorRegistrationResponse e = new UIBundleRegistration.ErrorRegistrationResponse('err');
        System.assertEquals(1, e.errors.size());
    }

    @isTest
    static void testErrorRegistrationResponseMulti() {
        UIBundleRegistration.ErrorRegistrationResponse e = new UIBundleRegistration.ErrorRegistrationResponse(new List<String>{ 'a', 'b' });
        System.assertEquals(2, e.errors.size());
    }

    @isTest
    static void testValidateMethodDirectly() {
        UIBundleRegistration.RegistrationRequest r = new UIBundleRegistration.RegistrationRequest();
        try {
            r.validate();
            System.assert(false, 'Should have thrown');
        } catch (UIBundleAuthUtils.AuthException ex) {
            System.assertEquals(400, ex.statusCode);
            System.assert(ex.messages.size() >= 3);
        }
    }
}
