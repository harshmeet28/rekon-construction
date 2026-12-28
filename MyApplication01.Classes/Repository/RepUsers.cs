using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.SessionState;

namespace MyApplication01.Classes.Repository
{
    public class AuthResult
    {
        public string Status { get; set; }
        public string Message { get; set; }
        public string RedirectUrl { get; set; }
        public string MaskedEmail { get; set; }
        public string MaskedPhone { get; set; }
        public int ResendSeconds { get; set; }
        public int UserId { get; set; }
    }

    public class RepUsers
    {
        private const string EmailDemoOtp = "567890";
        private const string MobileDemoOtp = "123456";
        private const int MaxOtpAttempts = 5;
        private const string PhonePattern = @"^[6-9]\d{9}$";
        private const string EmailPattern = @"^[^@\s]+@[^@\s]+\.[^@\s]+$";
        private const string LettersOnlyPattern = @"^[A-Za-z]+$";
        private const string PasswordPattern = @"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,}$";

        // ---------------- LOGOUT ----------------

        public static AuthResult Logout()
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx != null)
            {
                ctx.Session.Clear();
                ctx.Session.Abandon();
                JwtTokenService.ClearAuthCookie(ctx.Response);
            }
            return new AuthResult { Status = "success", Message = "You have been logged out safely." };
        }

        // ---------------- LOGIN ----------------

        public static AuthResult LoginUser(string identifier, string password, string selectedRole)
        {
            identifier = (identifier ?? "").Trim();
            password = password ?? "";
            selectedRole = (selectedRole ?? "").Trim();

            if (string.IsNullOrWhiteSpace(identifier) ||
                string.IsNullOrWhiteSpace(password) ||
                string.IsNullOrWhiteSpace(selectedRole))
            {
                return Fail("Please fill in all login details.");
            }

            bool isEmail = identifier.Contains("@");
            if (isEmail)
            {
                if (!Regex.IsMatch(identifier, EmailPattern))
                    return Fail("Enter a valid email address.");
            }
            else if (!Regex.IsMatch(identifier, PhonePattern))
            {
                return Fail("Enter a valid 10-digit phone number.");
            }

            try
            {
                UserAccount user = new UserAccount();
                if (!user.GetByIdentifier(identifier))
                    return Fail("Invalid email/phone or password.");

                if (!user.IsActive)
                    return Fail("Your account is inactive. Contact the administrator.");

                if (!string.Equals(user.Role, selectedRole, StringComparison.OrdinalIgnoreCase))
                    return Fail("The selected role does not match your account.");

                if (string.IsNullOrWhiteSpace(user.FullName) ||
                    user.PasswordHash == null ||
                    user.PasswordSalt == null)
                {
                    return Fail("User account details are incomplete.");
                }

                if (!PasswordHelper.VerifyPassword(password, user.PasswordHash, user.PasswordSalt))
                    return Fail("Invalid email/phone or password.");

                HttpSessionState session = HttpContext.Current.Session;
                StagePendingLoginSession(session, user, isEmail, out string generatedOtp);

                return new AuthResult
                {
                    Status = "otp",
                    Message = "Credentials verified! Development OTP: " + generatedOtp,
                    ResendSeconds = 60
                };
            }
            catch (SqlException)
            {
                // new ClsException("RepUsers.cs", "LoginUser", ex);
                return Fail("Database error while checking login details.");
            }
            catch (Exception)
            {
                // new ClsException("RepUsers.cs", "LoginUser", ex);
                return Fail("Something went wrong. Please try again.");
            }
        }

        public static AuthResult ResendLoginOtp()
        {
            HttpSessionState session = HttpContext.Current.Session;
            int wait = GetRemainingSeconds(session, "LoginOTPResendAt");
            if (wait > 0)
            {
                return new AuthResult
                {
                    Status = "error",
                    Message = "Please wait until the timer finishes before requesting another OTP.",
                    ResendSeconds = wait
                };
            }

            string otpType = session["LoginOTPType"] as string;
            if (string.IsNullOrEmpty(otpType) || session["LoginUserId"] == null)
                return new AuthResult { Status = "restart", Message = "Login session expired. Please login again." };

            string generatedOtp = otpType == "Email" ? EmailDemoOtp : MobileDemoOtp;
            session["LoginOTP"] = generatedOtp;
            session["LoginOTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
            session["LoginOTPAttempts"] = 0;
            session["LoginOTPResendAt"] = DateTime.UtcNow.AddMinutes(1);

            return new AuthResult
            {
                Status = "otp",
                Message = "Development OTP: " + generatedOtp + ". A new OTP has been issued.",
                ResendSeconds = 60
            };
        }

        public static AuthResult VerifyLoginOtp(string enteredOtp)
        {
            HttpContext ctx = HttpContext.Current;
            HttpSessionState session = ctx.Session;
            enteredOtp = (enteredOtp ?? "").Trim();

            if (session["LoginUserId"] == null || session["LoginRole"] == null)
                return new AuthResult { Status = "restart", Message = "Login session expired. Please login again." };

            AuthResult otpCheck = ValidateSessionOtp(
                session,
                enteredOtp,
                "LoginOTP",
                "LoginOTPExpiry",
                "LoginOTPAttempts",
                restartOnMaxAttempts: true);

            if (otpCheck != null)
                return otpCheck;

            int verifiedUserId = Convert.ToInt32(session["LoginUserId"]);
            string verifiedName = Convert.ToString(session["LoginName"]);
            string verifiedEmail = Convert.ToString(session["LoginEmail"]);
            string verifiedRole = Convert.ToString(session["LoginRole"]);

            CompleteLoginSession(ctx, verifiedUserId, verifiedName, verifiedEmail, verifiedRole);
            ClearLoginOtpSession(session);

            string appRelativeTarget = string.Equals(verifiedRole, "Employee", StringComparison.OrdinalIgnoreCase)
                ? "~/Employee/Dashboard.aspx"
                : "~/Dashboard.aspx";

            return new AuthResult
            {
                Status = "success",
                Message = "Login successful.",
                RedirectUrl = VirtualPathUtility.ToAbsolute(appRelativeTarget)
            };
        }

        // ---------------- FORGOT PASSWORD ----------------

        public static AuthResult SendResetOtp(string identifier)
        {
            identifier = (identifier ?? "").Trim();
            if (string.IsNullOrWhiteSpace(identifier))
                return Fail("Enter your registered email or phone number.");

            bool isEmail = identifier.Contains("@");
            if (isEmail)
            {
                if (!Regex.IsMatch(identifier, EmailPattern))
                    return Fail("Enter a valid email address.");
            }
            else if (!Regex.IsMatch(identifier, PhonePattern))
            {
                return Fail("Enter a valid 10-digit phone number.");
            }

            try
            {
                UserAccount user = new UserAccount();
                if (!user.GetByIdentifier(identifier) || !user.IsActive)
                    return Fail("No active account was found with these details.");

                HttpSessionState session = HttpContext.Current.Session;
                session["ResetUserId"] = user.UserId;
                session["ResetEmail"] = string.IsNullOrEmpty(user.Email) ? null : user.Email;
                session["ResetPhone"] = user.PhoneNumber ?? "";
                session["ResetOTPType"] = isEmail ? "Email" : "Mobile";
                session["ResetVerified"] = false;

                string generatedOtp = isEmail ? EmailDemoOtp : MobileDemoOtp;
                session["ResetOTP"] = generatedOtp;
                session["ResetOTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
                session["ResetOTPAttempts"] = 0;
                session["ResetOTPResendAt"] = DateTime.UtcNow.AddMinutes(1);

                return new AuthResult
                {
                    Status = "otp",
                    Message = "Development OTP: " + generatedOtp + ". It expires in 5 minutes.",
                    MaskedEmail = MaskEmail(session["ResetEmail"] as string),
                    MaskedPhone = MaskPhone(session["ResetPhone"] as string),
                    ResendSeconds = 60
                };
            }
            catch (SqlException)
            {
                return Fail("Database error while finding your account.");
            }
            catch (Exception)
            {
                return Fail("Something went wrong. Please try again.");
            }
        }

        public static AuthResult ResendResetOtp()
        {
            HttpSessionState session = HttpContext.Current.Session;
            int wait = GetRemainingSeconds(session, "ResetOTPResendAt");
            if (wait > 0)
            {
                return new AuthResult
                {
                    Status = "error",
                    Message = "Please wait until the timer finishes before requesting another OTP.",
                    MaskedEmail = MaskEmail(session["ResetEmail"] as string),
                    MaskedPhone = MaskPhone(session["ResetPhone"] as string),
                    ResendSeconds = wait
                };
            }

            string otpType = session["ResetOTPType"] as string;
            if (string.IsNullOrEmpty(otpType) || session["ResetUserId"] == null)
                return new AuthResult { Status = "restart", Message = "Your reset session expired. Please start again." };

            string generatedOtp = otpType == "Email" ? EmailDemoOtp : MobileDemoOtp;
            session["ResetOTP"] = generatedOtp;
            session["ResetOTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
            session["ResetOTPAttempts"] = 0;
            session["ResetVerified"] = false;
            session["ResetOTPResendAt"] = DateTime.UtcNow.AddMinutes(1);

            return new AuthResult
            {
                Status = "otp",
                Message = "Development OTP: " + generatedOtp + ". It expires in 5 minutes.",
                MaskedEmail = MaskEmail(session["ResetEmail"] as string),
                MaskedPhone = MaskPhone(session["ResetPhone"] as string),
                ResendSeconds = 60
            };
        }

        public static AuthResult VerifyResetOtp(string enteredOtp)
        {
            HttpSessionState session = HttpContext.Current.Session;
            enteredOtp = (enteredOtp ?? "").Trim();

            if (session["ResetUserId"] == null)
                return new AuthResult { Status = "restart", Message = "Your reset session expired. Please start again." };

            AuthResult otpCheck = ValidateSessionOtp(
                session,
                enteredOtp,
                "ResetOTP",
                "ResetOTPExpiry",
                "ResetOTPAttempts",
                restartOnMaxAttempts: true);

            if (otpCheck != null)
            {
                otpCheck.MaskedEmail = MaskEmail(session["ResetEmail"] as string);
                otpCheck.MaskedPhone = MaskPhone(session["ResetPhone"] as string);
                otpCheck.ResendSeconds = GetRemainingSeconds(session, "ResetOTPResendAt");
                return otpCheck;
            }

            session["ResetVerified"] = true;
            return new AuthResult
            {
                Status = "verified",
                Message = "OTP verified successfully. Create your new password."
            };
        }

        public static AuthResult ResetPassword(string newPassword, string confirmPassword)
        {
            HttpSessionState session = HttpContext.Current.Session;
            if (session["ResetVerified"] == null || !(bool)session["ResetVerified"])
                return new AuthResult { Status = "restart", Message = "Please verify your identity first." };

            if (session["ResetUserId"] == null)
                return new AuthResult { Status = "restart", Message = "Reset session expired. Please try again." };

            newPassword = newPassword ?? "";
            confirmPassword = confirmPassword ?? "";

            if (newPassword != confirmPassword)
                return Fail("Passwords do not match.");

            if (!Regex.IsMatch(newPassword, PasswordPattern))
                return Fail("Password must contain uppercase, lowercase, number, special character and at least 8 characters.");

            try
            {
                int userId = Convert.ToInt32(session["ResetUserId"]);
                PasswordHelper.CreatePasswordHash(newPassword, out byte[] newHash, out byte[] newSalt);

                if (!UserAccount.UpdatePassword(userId, newHash, newSalt))
                    return Fail("Unable to update password. Please try again.");

                ClearResetSession(session);
                return new AuthResult
                {
                    Status = "success",
                    Message = "Password updated successfully. Please login."
                };
            }
            catch (SqlException)
            {
                return Fail("Database error while updating password.");
            }
            catch (Exception)
            {
                return Fail("Unable to update password. Please try again.");
            }
        }

        public static AuthResult ClearResetFlow()
        {
            ClearResetSession(HttpContext.Current.Session);
            return new AuthResult { Status = "success" };
        }

        // ---------------- REGISTRATION ----------------

        public static AuthResult SendRegistrationOtp(string phone)
        {
            phone = (phone ?? "").Trim();
            if (!Regex.IsMatch(phone, PhonePattern))
                return Fail("Enter a valid 10-digit mobile number.");

            try
            {
                if (UserAccount.PhoneNumberExists(phone))
                    return Fail("This phone number is already registered. Please login instead.");

                HttpSessionState session = HttpContext.Current.Session;
                session["RegisterPhone"] = phone;
                session["RegOTP"] = MobileDemoOtp;
                session["OTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
                session["OTPAttempts"] = 0;
                session["OTPResendAt"] = DateTime.UtcNow.AddMinutes(1);
                session["PhoneVerified"] = false;

                return new AuthResult
                {
                    Status = "otp",
                    Message = "Development OTP: " + MobileDemoOtp,
                    MaskedPhone = MaskPhone(phone),
                    ResendSeconds = 60
                };
            }
            catch (SqlException)
            {
                return Fail("Database error while checking phone number.");
            }
            catch (Exception)
            {
                return Fail("Something went wrong. Please try again.");
            }
        }

        public static AuthResult ResendRegistrationOtp()
        {
            HttpSessionState session = HttpContext.Current.Session;
            int wait = GetRemainingSeconds(session, "OTPResendAt");
            if (wait > 0)
            {
                return new AuthResult
                {
                    Status = "error",
                    Message = "Please wait until the timer finishes before requesting another OTP.",
                    ResendSeconds = wait
                };
            }

            string phone = session["RegisterPhone"] as string;
            if (string.IsNullOrWhiteSpace(phone))
                return new AuthResult { Status = "restart", Message = "Please enter your phone number again." };

            session["RegOTP"] = MobileDemoOtp;
            session["OTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
            session["OTPAttempts"] = 0;
            session["OTPResendAt"] = DateTime.UtcNow.AddMinutes(1);
            session["PhoneVerified"] = false;

            return new AuthResult
            {
                Status = "otp",
                Message = "Development OTP: " + MobileDemoOtp + ". A new OTP has been issued.",
                ResendSeconds = 60
            };
        }

        public static AuthResult VerifyRegistrationOtp(string enteredOtp)
        {
            HttpSessionState session = HttpContext.Current.Session;
            enteredOtp = (enteredOtp ?? "").Trim();

            if (session["RegisterPhone"] == null || session["OTPExpiry"] == null)
                return new AuthResult { Status = "restart", Message = "Please request a new OTP." };

            AuthResult otpCheck = ValidateSessionOtp(
                session,
                enteredOtp,
                "RegOTP",
                "OTPExpiry",
                "OTPAttempts",
                restartOnMaxAttempts: true);

            if (otpCheck != null)
            {
                otpCheck.ResendSeconds = GetRemainingSeconds(session, "OTPResendAt");
                return otpCheck;
            }

            session["PhoneVerified"] = true;
            return new AuthResult
            {
                Status = "verified",
                Message = "Phone number verified successfully!"
            };
        }

        public static AuthResult ResetRegistration()
        {
            ClearRegistrationSession(HttpContext.Current.Session);
            return new AuthResult { Status = "success" };
        }

        public static AuthResult RegisterUser(
            string firstName,
            string middleName,
            string lastName,
            string email,
            string confirmEmail,
            string password,
            string confirmPassword,
            string dobText,
            string gender,
            bool offersAccepted,
            bool termsAccepted)
        {
            HttpSessionState session = HttpContext.Current.Session;

            if (session["PhoneVerified"] == null || !(bool)session["PhoneVerified"])
                return new AuthResult { Status = "restart", Message = "Please verify your phone number first." };

            if (session["OTPExpiry"] == null || DateTime.UtcNow > (DateTime)session["OTPExpiry"])
            {
                session["PhoneVerified"] = false;
                return new AuthResult { Status = "restart", Message = "OTP expired. Please verify your phone number again." };
            }

            string phone = session["RegisterPhone"] as string;
            if (string.IsNullOrWhiteSpace(phone))
                return new AuthResult { Status = "restart", Message = "Please verify your phone number again." };

            firstName = (firstName ?? "").Trim();
            middleName = (middleName ?? "").Trim();
            lastName = (lastName ?? "").Trim();
            email = (email ?? "").Trim();
            confirmEmail = (confirmEmail ?? "").Trim();
            password = password ?? "";
            confirmPassword = confirmPassword ?? "";
            gender = (gender ?? "").Trim();
            dobText = (dobText ?? "").Trim();

            if (string.IsNullOrWhiteSpace(firstName) ||
                string.IsNullOrWhiteSpace(lastName) ||
                string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrWhiteSpace(gender))
            {
                return Fail("Please fill in all required fields.");
            }

            // NOTE: Confirm your dbo.Users.Gender CHECK constraint allows PreferNotToSay,
            // or remove PreferNotToSay here and from Register.aspx.
            if (gender != "Male" && gender != "Female" && gender != "Other" && gender != "PreferNotToSay")
                return Fail("Please select a valid gender.");

            if (!Regex.IsMatch(firstName, LettersOnlyPattern))
                return Fail("First name must contain letters only.");

            if (!string.IsNullOrWhiteSpace(middleName) && !Regex.IsMatch(middleName, LettersOnlyPattern))
                return Fail("Middle name must contain letters only.");

            if (!Regex.IsMatch(lastName, LettersOnlyPattern))
                return Fail("Last name must contain letters only.");

            string fullName = string.Join(" ",
                new[] { firstName, middleName, lastName }.Where(n => !string.IsNullOrWhiteSpace(n)));

            if (fullName.Length > 200)
                return Fail("Full name cannot exceed 200 characters.");

            if (!Regex.IsMatch(email, EmailPattern))
                return Fail("Please enter a valid email address.");

            if (email.Length > 300)
                return Fail("Email cannot exceed 300 characters.");

            if (!string.Equals(email, confirmEmail, StringComparison.OrdinalIgnoreCase))
                return Fail("Email addresses do not match.");

            if (password != confirmPassword)
                return Fail("Passwords do not match.");

            if (!Regex.IsMatch(password, PasswordPattern))
                return Fail("Password does not meet the required criteria.");

            if (!DateTime.TryParseExact(dobText, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dob) ||
                dob.Year < 1900 ||
                dob.Date >= DateTime.Today)
            {
                return Fail("Enter a valid date of birth.");
            }

            if (!termsAccepted)
                return Fail("Please accept the Terms and Privacy Policy.");

            try
            {
                UserAccount.CheckUserExists(phone, email, out bool phoneExists, out bool emailExists);
                if (phoneExists)
                    return Fail("This phone number is already registered.");
                if (emailExists)
                    return Fail("This email address is already registered.");

                PasswordHelper.CreatePasswordHash(password, out byte[] passwordHash, out byte[] passwordSalt);

                UserAccount account = new UserAccount
                {
                    FullName = fullName,
                    PhoneNumber = phone,
                    Email = email,
                    PasswordHash = passwordHash,
                    PasswordSalt = passwordSalt,
                    DateOfBirth = dob.Date,
                    Gender = gender,
                    OffersAccepted = offersAccepted,
                    TermsAccepted = termsAccepted
                };

                int newUserId = account.Register();
                ClearRegistrationSession(session);

                return new AuthResult
                {
                    Status = "success",
                    UserId = newUserId,
                    Message = "Registration successful! Your User ID is: " + newUserId
                };
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2601 || ex.Number == 2627)
                    return Fail("This phone number or email is already registered.");
                return Fail("A database error occurred during registration.");
            }
            catch (Exception)
            {
                return Fail("Something went wrong during registration. Please try again.");
            }
        }

        // ---------------- SHARED HELPERS ----------------

        private static void StagePendingLoginSession(HttpSessionState session, UserAccount user, bool isEmail, out string generatedOtp)
        {
            session["LoginUserId"] = user.UserId;
            session["LoginEmail"] = user.Email;
            session["LoginPhone"] = user.PhoneNumber;
            session["LoginRole"] = user.Role;
            session["LoginName"] = user.FullName;

            generatedOtp = isEmail ? EmailDemoOtp : MobileDemoOtp;
            session["LoginOTP"] = generatedOtp;
            session["LoginOTPExpiry"] = DateTime.UtcNow.AddMinutes(5);
            session["LoginOTPAttempts"] = 0;
            session["LoginOTPResendAt"] = DateTime.UtcNow.AddMinutes(1);
            session["LoginOTPType"] = isEmail ? "Email" : "Mobile";
        }

        private static void CompleteLoginSession(HttpContext ctx, int userId, string fullName, string email, string role)
        {
            ctx.Session["IsAuthenticated"] = true;
            string jwt = JwtTokenService.GenerateToken(userId, fullName, email, role);
            JwtTokenService.SetAuthCookie(ctx.Response, jwt);
        }

        private static AuthResult ValidateSessionOtp(
            HttpSessionState session,
            string enteredOtp,
            string otpKey,
            string expiryKey,
            string attemptsKey,
            bool restartOnMaxAttempts)
        {
            string savedOtp = session[otpKey] as string;
            if (string.IsNullOrEmpty(savedOtp) || session[expiryKey] == null)
                return new AuthResult { Status = "restart", Message = "OTP session expired. Please request a new OTP." };

            int attempts = session[attemptsKey] == null ? 0 : Convert.ToInt32(session[attemptsKey]);
            if (attempts >= MaxOtpAttempts)
            {
                return new AuthResult
                {
                    Status = restartOnMaxAttempts ? "restart" : "error",
                    Message = "Maximum OTP attempts reached. Please request a new OTP."
                };
            }

            if (DateTime.UtcNow > (DateTime)session[expiryKey])
                return Fail("OTP expired. Please request a new OTP.");

            if (!string.Equals(enteredOtp, savedOtp, StringComparison.Ordinal))
            {
                attempts++;
                session[attemptsKey] = attempts;

                if (attempts >= MaxOtpAttempts && restartOnMaxAttempts)
                {
                    return new AuthResult
                    {
                        Status = "restart",
                        Message = "Maximum OTP attempts reached. Please request a new OTP."
                    };
                }

                return Fail("Invalid OTP. Attempts remaining: " + (MaxOtpAttempts - attempts));
            }

            return null;
        }

        private static int GetRemainingSeconds(HttpSessionState session, string key)
        {
            if (session[key] == null)
                return 0;

            int seconds = (int)Math.Ceiling(((DateTime)session[key] - DateTime.UtcNow).TotalSeconds);
            return Math.Max(0, seconds);
        }

        private static string MaskEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email) || !email.Contains("@"))
                return "Not available";

            string[] parts = email.Split('@');
            string name = parts[0];
            string maskedName = name.Length <= 2
                ? name[0] + "***"
                : name.Substring(0, 2) + new string('*', name.Length - 2);
            return maskedName + "@" + parts[1];
        }

        private static string MaskPhone(string phone)
        {
            if (string.IsNullOrWhiteSpace(phone) || phone.Length < 4)
                return "Not available";

            return new string('*', phone.Length - 4) + phone.Substring(phone.Length - 4);
        }

        private static void ClearLoginOtpSession(HttpSessionState session)
        {
            session.Remove("LoginOTP");
            session.Remove("LoginOTPExpiry");
            session.Remove("LoginOTPAttempts");
            session.Remove("LoginOTPResendAt");
            session.Remove("LoginOTPType");
        }

        private static void ClearResetSession(HttpSessionState session)
        {
            session.Remove("ResetUserId");
            session.Remove("ResetEmail");
            session.Remove("ResetPhone");
            session.Remove("ResetOTP");
            session.Remove("ResetOTPExpiry");
            session.Remove("ResetOTPAttempts");
            session.Remove("ResetOTPResendAt");
            session.Remove("ResetOTPType");
            session.Remove("ResetVerified");
        }

        private static void ClearRegistrationSession(HttpSessionState session)
        {
            session.Remove("RegisterPhone");
            session.Remove("RegOTP");
            session.Remove("OTPExpiry");
            session.Remove("OTPAttempts");
            session.Remove("OTPResendAt");
            session.Remove("PhoneVerified");
        }

        private static AuthResult Fail(string message)
        {
            return new AuthResult { Status = "error", Message = message };
        }

        public static bool IsAllowedRole(string role)
        {
            return role == "Admin" || role == "Employee" || role == "Agent" || role == "Customer";
        }

        public static DataTable GetAllUsers()
        {
            try
            {
                return UserAccount.GetAllUsers();
            }
            catch (Exception ex)
            {
                new ClsException("RepUsers.cs", "GetAllUsers", ex);
                return new DataTable();
            }
        }

        public static UserAccount GetUserById(int userId)
        {
            try
            {
                UserAccount user = new UserAccount();
                return user.GetById(userId) ? user : null;
            }
            catch (Exception ex)
            {
                new ClsException("RepUsers.cs", "GetUserById", ex);
                return null;
            }
        }

        public static AuthResult SaveManagedUser(
            int? userId,
            string fullName,
            string phone,
            string email,
            string role,
            bool isActive,
            string initialPassword,
            int currentUserId)
        {
            fullName = (fullName ?? "").Trim();
            phone = (phone ?? "").Trim();
            email = (email ?? "").Trim();
            role = (role ?? "").Trim();
            bool isEdit = userId.HasValue && userId.Value > 0;

            if (string.IsNullOrWhiteSpace(fullName) ||
                string.IsNullOrWhiteSpace(phone) ||
                string.IsNullOrWhiteSpace(email))
            {
                return Fail("Please enter all required fields.");
            }

            if (!Regex.IsMatch(email, EmailPattern))
                return Fail("Enter a valid email address.");

            if (!IsAllowedRole(role))
                return Fail("Invalid role selected.");

            if (isEdit && userId.Value == currentUserId &&
                !string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
            {
                return Fail("You cannot remove Admin access from your own account.");
            }

            try
            {
                UserAccount account = new UserAccount
                {
                    UserId = isEdit ? userId.Value : 0,
                    FullName = fullName,
                    PhoneNumber = phone,
                    Email = email,
                    Role = role,
                    IsActive = isActive
                };

                if (isEdit)
                {
                    if (!account.UpdateManagedUser())
                        return Fail("User was not found.");

                    return new AuthResult { Status = "success", Message = "User updated successfully." };
                }

                if (string.IsNullOrWhiteSpace(initialPassword))
                    return Fail("Enter an initial password.");

                if (!Regex.IsMatch(initialPassword, PasswordPattern))
                    return Fail("Password must contain uppercase, lowercase, number and special character, with at least 8 characters.");

                PasswordHelper.CreatePasswordHash(initialPassword, out byte[] hash, out byte[] salt);
                account.PasswordHash = hash;
                account.PasswordSalt = salt;

                if (!account.InsertManagedUser())
                    return Fail("Could not create user.");

                return new AuthResult { Status = "success", Message = "User created successfully." };
            }
            catch (SqlException ex)
            {
                new ClsException("RepUsers.cs", "SaveManagedUser", ex);
                return Fail("Database error while saving user. Check dbo.Errors for details.");
            }
            catch (Exception ex)
            {
                new ClsException("RepUsers.cs", "SaveManagedUser", ex);
                return Fail("An unexpected error occurred.");
            }
        }

        public static AuthResult UpdateUserRole(int userId, string newRole, int currentUserId)
        {
            newRole = (newRole ?? "").Trim();

            if (userId == currentUserId)
                return Fail("You cannot change your own role.");

            if (!IsAllowedRole(newRole))
                return Fail("Invalid role selected.");

            try
            {
                UserAccount user = new UserAccount();
                if (!user.GetById(userId))
                    return Fail("User was not found.");

                if (string.Equals(user.Role, newRole, StringComparison.OrdinalIgnoreCase))
                    return new AuthResult { Status = "success", Message = user.FullName + " already has the " + newRole + " role." };

                user.Role = newRole;
                if (!user.UpdateManagedUser())
                    return Fail("Role could not be updated.");

                return new AuthResult
                {
                    Status = "success",
                    Message = "Role for " + user.FullName + " changed to " + newRole + "."
                };
            }
            catch (SqlException ex)
            {
                new ClsException("RepUsers.cs", "UpdateUserRole", ex);
                return Fail("Database error while updating role. Check dbo.Errors for details.");
            }
            catch (Exception ex)
            {
                new ClsException("RepUsers.cs", "UpdateUserRole", ex);
                return Fail("An unexpected error occurred while updating the role.");
            }
        }

        public static AuthResult DeactivateUser(int userId, int currentUserId)
        {
            if (userId == currentUserId)
                return Fail("You cannot deactivate your own account.");

            try
            {
                if (!UserAccount.Deactivate(userId))
                    return Fail("User was not found.");

                return new AuthResult { Status = "success", Message = "User deactivated successfully." };
            }
            catch (SqlException ex)
            {
                new ClsException("RepUsers.cs", "DeactivateUser", ex);
                return Fail("Database error while deactivating user. Check dbo.Errors for details.");
            }
            catch (Exception ex)
            {
                new ClsException("RepUsers.cs", "DeactivateUser", ex);
                return Fail("An unexpected error occurred while deactivating the user.");
            }
        }
        public static string GetDashboardUrlForRole(string role)
        {
            if (string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
                return "~/Admin/Dashboard.aspx";
            if (string.Equals(role, "Employee", StringComparison.OrdinalIgnoreCase))
                return "~/Employee/Dashboard.aspx";
            if (string.Equals(role, "Agent", StringComparison.OrdinalIgnoreCase))
                return "~/Agent/Dashboard.aspx";
            if (string.Equals(role, "Customer", StringComparison.OrdinalIgnoreCase))
                return "~/Customer/Dashboard.aspx";

            return "~/UserLogin.aspx";
        }
    }
}