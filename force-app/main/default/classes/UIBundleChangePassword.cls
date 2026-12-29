@RestResource(urlMapping='/auth/change-password')
global with sharing class UIBundleChangePassword {

    @TestVisible
    private static Boolean mockSiteChangePassword = false;
    @TestVisible
    private static Boolean mockChangePasswordThrows = false;
    @TestVisible
    private static Boolean mockThrowsSecurityException = false;

    @HttpPost
    global static PasswordChangeResponse changePassword(String newPassword, String currentPassword) {
        Savepoint sp = Database.setSavepoint();
        try {
            siteChangePassword(newPassword, currentPassword);
            return new SuccessPasswordChangeResponse();
        } catch (Exception ex) {
            Database.rollback(sp);
            if (ex instanceof System.SecurityException) {
                RestContext.response.statusCode = 400;
                return new ErrorPasswordChangeResponse(ex.getMessage());
            }
            UIBundleAuthUtils.debugLog(ex, LoggingLevel.ERROR);
            RestContext.response.statusCode = 500;
            return new ErrorPasswordChangeResponse('Password change failed');
        }
    }

    private static void siteChangePassword(String newPassword, String currentPassword) {
        if (mockSiteChangePassword) {
            if (mockChangePasswordThrows) {
                if (mockThrowsSecurityException) { throw new System.SecurityException('mock security error'); }
                throw new CalloutException('mock system error');
            }
            return;
        }
        Site.changePassword(newPassword, newPassword, currentPassword);
    }

    global abstract class PasswordChangeResponse {
        protected final Boolean success;
    }

    global class SuccessPasswordChangeResponse extends PasswordChangeResponse {
        private SuccessPasswordChangeResponse() { this.success = true; }
    }

    global class ErrorPasswordChangeResponse extends PasswordChangeResponse {
        private final String error;
        private ErrorPasswordChangeResponse(String error) { this.success = false; this.error = error; }
    }
}
