<%@ Page Title="Login"
    Language="C#"
    MasterPageFile="~/Auth.Master"
    AutoEventWireup="true"
    CodeBehind="UserLogin.aspx.cs"
    Inherits="MyApplication01.UserLogin" %>

<asp:Content ID="BodyContent"
    ContentPlaceHolderID="MainContent"
    runat="server">

<style>
    .login-layout {
        width: 100%;
        min-height: 100vh;
        padding: 35px 4%;
        box-sizing: border-box;
        display: grid;
        grid-template-columns: minmax(0, 1fr) minmax(380px, 460px);
        gap: 45px;
        align-items: center;
        background: #f4f7f8;
        font-family: Segoe UI, sans-serif;
    }
    .login-brand {
        position: relative;
        min-height: 650px;
        overflow: hidden;
        border-radius: 18px;
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 55px;
        box-sizing: border-box;
        background: #00363d;
        color: white;
    }
    .login-brand-image { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; z-index: 0; }
    .login-brand-overlay { position: absolute; inset: 0; background: linear-gradient(90deg, rgba(0,35,43,.94), rgba(0,35,43,.35)); z-index: 1; }
    .login-brand-content { position: relative; z-index: 2; }
    .login-brand h1 { font-size: 48px; font-weight: 800; letter-spacing: 2px; margin-bottom: 18px; }
    .login-brand h1 span { color: #10b995; }
    .login-brand h2 { font-size: 34px; line-height: 1.3; max-width: 500px; margin-bottom: 18px; }
    .login-brand p { font-size: 15px; line-height: 1.9; max-width: 450px; color: #d1fae5; margin-bottom: 12px; }
    .login-brand-tagline { margin-top: 25px; font-size: 13px; font-weight: 800; letter-spacing: 2px; color: #10b995; }
    .login-card-wrapper {
        width: 100%;
        max-width: 460px;
        box-sizing: border-box;
        padding: 25px;
        background: linear-gradient(135deg, #00363d, #075b55);
        border-radius: 12px;
        box-shadow: 0 12px 35px rgba(0,54,61,.15);
        justify-self: end;
    }
    .login-card-header { text-align: center; color: white; margin-bottom: 25px; }
    .login-card-header h2 { font-size: 25px; margin-bottom: 8px; }
    .login-card-header p { font-size: 13px; color: #d1fae5; }
    .login-card { background: white; border-radius: 9px; padding: 28px; }
    .login-card h3 { font-size: 20px; color: #0f172a; margin-bottom: 8px; }
    .login-description { color: #64748b; font-size: 12px; line-height: 1.7; margin-bottom: 23px; }
    .login-group { margin-bottom: 18px; }
    .login-group label { display: block; color: #334155; font-size: 12px; font-weight: 700; margin-bottom: 8px; }
    .login-input {
        box-sizing: border-box;
        width: 100%;
        height: 44px;
        border: 1px solid #dbe2ea;
        border-radius: 6px;
        padding: 0 12px;
        font-size: 13px;
        outline: none;
        background: white;
    }
    .login-input:focus { border-color: #10b995; box-shadow: 0 0 0 3px rgba(16,185,149,.12); }
    .login-button {
        width: 100%;
        height: 45px;
        border: none;
        border-radius: 25px;
        background: #10b995;
        color: white;
        font-size: 14px;
        font-weight: 700;
        cursor: pointer;
        transition: .3s;
        margin-top: 8px;
    }
    .login-button:hover { background: #087f68; }
    .login-button:disabled { opacity: 0.65; cursor: not-allowed; }
    .login-secondary { background: #e2e8f0; color: #334155; }
    .login-secondary:hover { background: #cbd5e1; }
    .login-links { display: flex; justify-content: space-between; margin-top: 17px; font-size: 12px; }
    .login-links a { color: #008f75; font-weight: 700; text-decoration: none; cursor: pointer; }
    .login-links a:hover { color: #005e4d; text-decoration: underline; }
    .login-message { display: block; font-size: 12px; font-weight: 600; margin-bottom: 14px; line-height: 1.6; }
    .login-message.error { color: #dc2626; }
    .login-message.success { color: #059669; }
    .login-otp { text-align: center; letter-spacing: 9px; font-size: 22px !important; font-weight: bold; }
    .login-otp::placeholder { font-size: 15px; letter-spacing: normal; font-weight: 400; opacity: 1; }
    .otp-countdown { display: block; margin-top: 9px; text-align: center; color: #64748b; font-size: 12px; }
    .resend-otp-button { margin-top: 8px; background: transparent; border: 0; color: #008f75; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: underline; }
    .resend-otp-button:disabled { color: #94a3b8; cursor: not-allowed; text-decoration: none; }
    .login-card-footer { color: #d1fae5; text-align: center; font-size: 11px; margin-top: 20px; }
    .login-card-footer a { color: white; font-weight: bold; text-decoration: none; }
    .d-none { display: none !important; }
    @media(max-width: 900px) {
        .login-layout { grid-template-columns: 1fr; gap: 25px; padding: 25px; }
        .login-brand { min-height: 300px; padding: 35px; }
        .login-card-wrapper { justify-self: center; }
    }
    @media(max-width: 480px) {
        .login-layout { padding: 12px; }
        .login-brand { min-height: 230px; padding: 25px; }
        .login-brand h1 { font-size: 34px; }
        .login-brand h2 { font-size: 23px; }
        .login-brand p { font-size: 13px; }
        .login-card-wrapper { padding: 17px; }
        .login-card { padding: 20px; }
        .login-card-header h2 { font-size: 22px; }
    }
</style>

<div class="login-layout">

    <!-- LEFT BRANDING SECTION -->
    <section class="login-brand">
        <img src="<%= ResolveUrl("~/Content/Images/rekon-building.png") %>"
             class="login-brand-image"
             alt="REKON Construction Building" />
        <div class="login-brand-overlay"></div>
        <div class="login-brand-content">
            <h1>REKON <span>CONSTRUCTION</span></h1>
            <h2>Building Sustainable Tomorrows.</h2>
            <p>Reliable construction solutions for residential, commercial and industrial projects.</p>
            <p>We build with quality, trust and commitment.</p>
            <div class="login-brand-tagline">BUILD • DESIGN • DEVELOP</div>
        </div>
    </section>

    <!-- RIGHT LOGIN SECTION -->
    <section class="login-card-wrapper">
        <div class="login-card-header">
            <h2>Welcome Back!</h2>
            <p>Login to your REKON Construction account</p>
        </div>

        <div class="login-card">
            <span id="lblMessage" class="login-message"></span>

            <!-- LOGIN STEP 1 & INLINE OTP -->
            <div id="pnlLogin">
                <h3>Sign In</h3>
                <p class="login-description">Select your account type and enter your login credentials.</p>

                <div class="login-group">
                    <label for="ddlRole">User Role *</label>
                    <select id="ddlRole" class="login-input">
                        <option value="">Select User Role</option>
                        <option value="Admin">Admin</option>
                        <option value="Employee">Employee</option>
                        <option value="Agent">Agent</option>
                        <option value="Customer">Customer</option>
                    </select>
                </div>

                <div class="login-group">
                    <label for="txtEmail">Email Address / Phone Number *</label>
                    <input id="txtEmail" type="text" class="login-input" placeholder="Enter phone number or email" />
                </div>

                <div id="pnlPasswordGroup" class="login-group">
                    <label for="txtPassword">Password *</label>
                    <input id="txtPassword" type="password" class="login-input" placeholder="Enter your password" />
                </div>

                <div id="pnlInlineOTP" class="d-none">
                    <div class="login-group">
                        <label for="txtLoginOTP">Verification OTP *</label>
                        <input id="txtLoginOTP" type="text" class="login-input login-otp" maxlength="6"
                               placeholder="Enter 6-digit OTP"
                               oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 6);" />
                        <span id="loginOtpTimer" class="otp-countdown"></span>
                        <button type="button" id="btnResendLoginOTP" class="resend-otp-button" onclick="resendLoginOtp();">Resend OTP</button>
                    </div>

                    <button type="button" id="btnVerifyLoginOTP" class="login-button" onclick="verifyLoginOtp();">Verify &amp; Login</button>
                    <button type="button" class="login-button login-secondary" onclick="backToLogin();">Back to Login</button>
                </div>

                <button type="button" id="btnLogin" class="login-button" onclick="loginUser();">Continue</button>

                <div class="login-links">
                    <a href="javascript:void(0)" onclick="showForgotEmail();">Forgot Password?</a>
                    <a href="<%= ResolveUrl("~/Register.aspx") %>">Create Account</a>
                </div>
            </div>

            <!-- FORGOT PASSWORD STEP 1 -->
            <div id="pnlForgotEmail" class="d-none">
                <h3>Forgot Password?</h3>
                <p class="login-description">Enter your registered email address or mobile number to verify your account.</p>

                <div class="login-group">
                    <label for="txtForgotEmail">Registered Email / Phone Number *</label>
                    <input id="txtForgotEmail" type="text" class="login-input" placeholder="Enter your registered email or phone number" />
                </div>

                <button type="button" id="btnSendResetOTP" class="login-button" onclick="sendResetOtp();">Send Verification OTP</button>
                <button type="button" class="login-button login-secondary" onclick="backToLogin();">Back to Login</button>
            </div>

            <!-- FORGOT PASSWORD STEP 2 -->
            <div id="pnlForgotOTP" class="d-none">
                <h3>Verify Your Identity</h3>
                <p class="login-description">Confirm your registered details and enter the OTP.</p>

                <div class="login-group">
                    <label for="txtResetEmailDisplay">Registered Email</label>
                    <input id="txtResetEmailDisplay" type="text" class="login-input" readonly />
                </div>

                <div class="login-group">
                    <label for="txtResetPhoneDisplay">Registered Phone Number</label>
                    <input id="txtResetPhoneDisplay" type="text" class="login-input" readonly />
                </div>

                <div class="login-group">
                    <label for="txtResetOTP">Verification OTP *</label>
                    <input id="txtResetOTP" type="text" class="login-input login-otp" maxlength="6"
                           placeholder="------"
                           oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 6);" />
                    <span id="resetOtpTimer" class="otp-countdown"></span>
                    <button type="button" id="btnResendResetOTP" class="resend-otp-button" onclick="resendResetOtp();">Resend OTP</button>
                </div>

                <button type="button" id="btnVerifyResetOTP" class="login-button" onclick="verifyResetOtp();">Verify OTP</button>
                <button type="button" class="login-button login-secondary" onclick="backToLogin();">Back to Login</button>
            </div>

            <!-- FORGOT PASSWORD STEP 3 -->
            <div id="pnlResetPassword" class="d-none">
                <h3>Create New Password</h3>
                <p class="login-description">Your identity has been verified. Enter your new password below.</p>

                <div class="login-group">
                    <label for="txtNewPassword">New Password *</label>
                    <input id="txtNewPassword" type="password" class="login-input" placeholder="Enter new password" />
                </div>

                <div class="login-group">
                    <label for="txtConfirmNewPassword">Confirm New Password *</label>
                    <input id="txtConfirmNewPassword" type="password" class="login-input" placeholder="Confirm new password" />
                </div>

                <p style="font-size:11px;color:#94a3b8;line-height:1.5;">
                    Minimum 8 characters, including uppercase, lowercase, number and special character.
                </p>

                <button type="button" id="btnUpdatePassword" class="login-button" onclick="updatePassword();">Update Password</button>
            </div>
        </div>

        <div class="login-card-footer">
            New to REKON?
            <a href="<%= ResolveUrl("~/Register.aspx") %>">Register Here</a>
        </div>
    </section>
</div>

<script type="text/javascript">
    var loginTimerId = null;
    var resetTimerId = null;

    function showMessage(text, isSuccess) {
        var el = document.getElementById("lblMessage");
        el.textContent = text || "";
        el.className = "login-message " + (text ? (isSuccess ? "success" : "error") : "");
    }

    function showPanel(panelId) {
        ["pnlLogin", "pnlForgotEmail", "pnlForgotOTP", "pnlResetPassword"].forEach(function (id) {
            document.getElementById(id).classList.toggle("d-none", id !== panelId);
        });

        if (panelId === "pnlLogin") {
            document.getElementById("pnlInlineOTP").classList.add("d-none");
            document.getElementById("btnLogin").classList.remove("d-none");
            document.getElementById("pnlPasswordGroup").classList.remove("d-none");
            document.getElementById("txtEmail").readOnly = false;
            document.getElementById("txtLoginOTP").value = "";
        }
    }

    function startCountdown(timerElId, btnElId, seconds, isReset) {
        if (isReset && resetTimerId) clearInterval(resetTimerId);
        if (!isReset && loginTimerId) clearInterval(loginTimerId);

        var timer = document.getElementById(timerElId);
        var btn = document.getElementById(btnElId);
        var remaining = Math.max(0, parseInt(seconds, 10) || 0);

        function tick() {
            if (remaining <= 0) {
                timer.textContent = "You can resend the OTP now.";
                btn.disabled = false;
                if (isReset && resetTimerId) clearInterval(resetTimerId);
                if (!isReset && loginTimerId) clearInterval(loginTimerId);
                return;
            }
            btn.disabled = true;
            var m = Math.floor(remaining / 60);
            var s = remaining % 60;
            timer.textContent = "Resend OTP available in " +
                String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0");
            remaining--;
        }

        tick();
        var handle = setInterval(tick, 1000);
        if (isReset) resetTimerId = handle; else loginTimerId = handle;
    }

    function postAuth(method, payload, btnId, onDone) {
        var btn = btnId ? document.getElementById(btnId) : null;
        if (btn) btn.disabled = true;

        $.ajax({
            url: '<%= ResolveUrl("~/UserLogin.aspx/") %>' + method,
            type: "POST",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            data: JSON.stringify(payload || {}),
            success: function (response) {
                if (btn) btn.disabled = false;
                onDone(response.d);
            },
            error: function () {
                if (btn) btn.disabled = false;
                showMessage("Network or server error. Please try again.", false);
            }
        });
    }

    function loginUser() {
        var role = document.getElementById("ddlRole").value;
        var identifier = document.getElementById("txtEmail").value.trim();
        var password = document.getElementById("txtPassword").value;

        if (!role || !identifier || !password) {
            showMessage("Please fill in all login details.", false);
            return;
        }

        postAuth("LoginUser", { identifier: identifier, password: password, role: role }, "btnLogin", function (res) {
            if (res.Status === "otp") {
                document.getElementById("pnlInlineOTP").classList.remove("d-none");
                document.getElementById("btnLogin").classList.add("d-none");
                document.getElementById("pnlPasswordGroup").classList.add("d-none");
                document.getElementById("txtEmail").readOnly = true;
                showMessage(res.Message, true);
                startCountdown("loginOtpTimer", "btnResendLoginOTP", res.ResendSeconds, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function resendLoginOtp() {
        postAuth("ResendLoginOtp", {}, "btnResendLoginOTP", function (res) {
            if (res.Status === "restart") {
                showPanel("pnlLogin");
                showMessage(res.Message, false);
            } else if (res.Status === "otp") {
                showMessage(res.Message, true);
                startCountdown("loginOtpTimer", "btnResendLoginOTP", res.ResendSeconds, false);
            } else {
                showMessage(res.Message, false);
                if (res.ResendSeconds > 0) startCountdown("loginOtpTimer", "btnResendLoginOTP", res.ResendSeconds, false);
            }
        });
    }

    function verifyLoginOtp() {
        var otp = document.getElementById("txtLoginOTP").value.trim();
        if (!/^[0-9]{6}$/.test(otp)) {
            showMessage("Enter a valid 6-digit OTP.", false);
            return;
        }

        postAuth("VerifyLoginOtp", { otp: otp }, "btnVerifyLoginOTP", function (res) {
            if (res.Status === "success") {
                window.location.href = res.RedirectUrl;
            } else if (res.Status === "restart") {
                showPanel("pnlLogin");
                showMessage(res.Message, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function showForgotEmail() {
        document.getElementById("txtForgotEmail").value = document.getElementById("txtEmail").value.trim();
        showPanel("pnlForgotEmail");
        showMessage("", true);
    }

    function sendResetOtp() {
        var identifier = document.getElementById("txtForgotEmail").value.trim();
        if (!identifier) {
            showMessage("Enter your registered email or phone number.", false);
            return;
        }

        postAuth("SendResetOtp", { identifier: identifier }, "btnSendResetOTP", function (res) {
            if (res.Status === "otp") {
                document.getElementById("txtResetEmailDisplay").value = res.MaskedEmail;
                document.getElementById("txtResetPhoneDisplay").value = res.MaskedPhone;
                document.getElementById("txtResetOTP").value = "";
                showPanel("pnlForgotOTP");
                showMessage(res.Message, true);
                startCountdown("resetOtpTimer", "btnResendResetOTP", res.ResendSeconds, true);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function resendResetOtp() {
        postAuth("ResendResetOtp", {}, "btnResendResetOTP", function (res) {
            if (res.Status === "restart") {
                showPanel("pnlForgotEmail");
                showMessage(res.Message, false);
            } else if (res.Status === "otp") {
                document.getElementById("txtResetEmailDisplay").value = res.MaskedEmail;
                document.getElementById("txtResetPhoneDisplay").value = res.MaskedPhone;
                showMessage(res.Message, true);
                startCountdown("resetOtpTimer", "btnResendResetOTP", res.ResendSeconds, true);
            } else {
                showMessage(res.Message, false);
                if (res.ResendSeconds > 0) startCountdown("resetOtpTimer", "btnResendResetOTP", res.ResendSeconds, true);
            }
        });
    }

    function verifyResetOtp() {
        var otp = document.getElementById("txtResetOTP").value.trim();
        if (!/^[0-9]{6}$/.test(otp)) {
            showMessage("Enter a valid 6-digit OTP.", false);
            return;
        }

        postAuth("VerifyResetOtp", { otp: otp }, "btnVerifyResetOTP", function (res) {
            if (res.Status === "verified") {
                document.getElementById("txtNewPassword").value = "";
                document.getElementById("txtConfirmNewPassword").value = "";
                showPanel("pnlResetPassword");
                showMessage(res.Message, true);
            } else if (res.Status === "restart") {
                showPanel("pnlForgotEmail");
                showMessage(res.Message, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function updatePassword() {
        var newPassword = document.getElementById("txtNewPassword").value;
        var confirmPassword = document.getElementById("txtConfirmNewPassword").value;

        postAuth("ResetPassword", { newPassword: newPassword, confirmPassword: confirmPassword }, "btnUpdatePassword", function (res) {
            if (res.Status === "success") {
                showPanel("pnlLogin");
                showMessage(res.Message, true);
            } else if (res.Status === "restart") {
                showPanel("pnlForgotEmail");
                showMessage(res.Message, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function backToLogin() {
        postAuth("ClearResetFlow", {}, null, function () {
            showPanel("pnlLogin");
            showMessage("", true);
        });
    }

    document.addEventListener("DOMContentLoaded", function () {
        var initialMsg = '<%= System.Web.HttpUtility.JavaScriptStringEncode(InitialMessage) %>';
        if (initialMsg) showMessage(initialMsg, true);
    });
</script>

</asp:Content>