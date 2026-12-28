/**
 * REST endpoint for Web Applications for user self-registration.
 *
 * Endpoint: POST /services/apexrest/auth/register/
 *
 * Creates a new external user account, validates credentials against org password policy,
 * and returns a login URL for automatic session creation.
 *
 * Security: Uses 'without sharing' to allow guest users to check for duplicate usernames.
 */
@RestResource(urlMapping='/auth/register')
global without sharing class UIBundleRegistration {

    @TestVisible
    private static Boolean mockSiteMethods = false;
    @TestVisible
    private static Boolean mockValidatePasswordThrows = false;
    @TestVisible
    private static String mockValidatePasswordError;
    @TestVisible
    private static String mockCreateUserResult = 'fakeUserId';
    @TestVisible
    private static Boolean mockCreateUserThrows = false;
    @TestVisible
    private static PageReference mockLoginResult;

    @HttpPost
    global static RegistrationResponse registerUser(RegistrationRequest request) {
        Savepoint sp = Database.setSavepoint();
        try {
            request.validate();

            User u = new User(
                Username = request.email,
                Email = request.email,
                FirstName = request.firstName,
                LastName = request.lastName,
                CommunityNickname = request.firstName.left(1) + request.lastName.left(20) +
                    String.valueOf(Crypto.getRandomInteger()).left(4)
            );

            validatePassword(u, request.password);
            createUser(u, request.password);

            String startUrl = UIBundleAuthUtils.getSanitizedStartUrl(request.startUrl, Site.getPathPrefix());

            PageReference pageRef;
            if (mockSiteMethods) {
                pageRef = mockLoginResult;
            } else {
                pageRef = Site.login(request.email, request.password, startUrl);
            }

            return new SuccessRegistrationResponse(pageRef?.getUrl());
        } catch (UIBundleAuthUtils.AuthException ex) {
            Database.rollback(sp);
            RestContext.response.statusCode = ex.statusCode;
            return new ErrorRegistrationResponse(ex.messages);
        } catch (Exception ex) {
            Database.rollback(sp);
            RestContext.response.statusCode = 500;
            return new ErrorRegistrationResponse(ex.getMessage());
        }
    }

    global abstract class RegistrationResponse {
    }

    global class SuccessRegistrationResponse extends RegistrationResponse {
        global Boolean success = true;
        global String redirectUrl;
        global SuccessRegistrationResponse(String redirectUrl) {
            this.redirectUrl = redirectUrl;
        }
    }

    global class ErrorRegistrationResponse extends RegistrationResponse {
        global List<String> errors;
        global ErrorRegistrationResponse(List<String> errors) {
            this.errors = new List<String>(errors);
        }
        global ErrorRegistrationResponse(String error) {
            this.errors = new List<String>{ error };
        }
    }

    global class RegistrationRequest {
        global String email;
        global String firstName;
        global String lastName;
        global String password;
        global String startUrl;

        public void validate() {
            email = email?.trim()?.toLowerCase();
            firstName = firstName?.trim();
            lastName = lastName?.trim();
            startUrl = startUrl?.trim();

            List<String> errors = new List<String>();
            if (String.isBlank(firstName)) { errors.add('First name is required.'); }
            if (String.isBlank(lastName)) { errors.add('Last name is required.'); }
            if (String.isBlank(password)) { errors.add('Password is required.'); }
            if (!Site.isValidUserName(email)) { errors.add('Email is invalid.'); }
            else if (!isUserUnique(email)) {
                errors.add('A user with this email already exists.');
            }
            if (!errors.isEmpty()) {
                throw new UIBundleAuthUtils.AuthException(400, errors);
            }
        }
    }

    private static void validatePassword(User user, String password) {
        if (mockSiteMethods) {
            if (mockValidatePasswordThrows) {
                throw new UIBundleAuthUtils.AuthException(400,
                    mockValidatePasswordError != null ? mockValidatePasswordError : 'Password too weak');
            }
            return;
        }
        try {
            Site.validatePassword(user, password, password);
        } catch (System.SecurityException ex) {
            throw new UIBundleAuthUtils.AuthException(400, ex.getMessage());
        }
    }

    private static String createUser(User u, String password) {
        if (mockSiteMethods) {
            if (mockCreateUserThrows) {
                throw new UIBundleAuthUtils.AuthException(500, 'Could not register new user.');
            }
            return mockCreateUserResult;
        }
        String userId;
        try {
            userId = Site.createExternalUser(u, null, password);
        } catch (Site.ExternalUserCreateException ex) {
            throw new UIBundleAuthUtils.AuthException(500, ex.getDisplayMessages());
        }
        if (userId == null) {
            throw new UIBundleAuthUtils.AuthException(500, 'Could not register new user.');
        }
        return userId;
    }

    private static Boolean isUserUnique(String username) {
        return [SELECT Id FROM User WHERE Username = :username LIMIT 1].isEmpty();
    }
}
