<%@ Page Title="Register" Language="C#" MasterPageFile="~/Auth.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="MyApplication01.Register" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

<style>
.register-page { min-height: 100vh; padding: 0; margin: 0; background: #eaf0f8; display: block; font-family: Arial, sans-serif; box-sizing: border-box; }
.register-layout { width: 100%; min-height: 100vh; display: grid; grid-template-columns: minmax(320px, 1fr) minmax(650px, 1.08fr); background: #00363d; }
.register-visual { min-height: 100vh; padding: 30px clamp(28px, 5vw, 76px) 24px; box-sizing: border-box; background: linear-gradient(145deg, #f3f7fc 0%, #e6edf7 100%); color: #14213d; display: flex; flex-direction: column; position: relative; overflow: hidden; }
.register-visual:before { content: ""; position: absolute; width: 440px; height: 440px; border-radius: 50%; background: rgba(42, 91, 151, .055); right: -180px; top: 22%; }
.visual-brand { display: flex; align-items: center; gap: 11px; position: relative; z-index: 1; }
.brand-mark { width: 36px; height: 36px; border-radius: 10px; display: grid; place-items: center; background: #102b50; color: #fff; font-weight: 800; font-size: 20px; box-shadow: 0 5px 14px rgba(16,43,80,.18); }
.brand-name { font-size: 16px; font-weight: 800; letter-spacing: 1.2px; color: #102b50; }
.brand-name span { display: block; font-size: 8px; letter-spacing: 2.5px; margin-top: 3px; color: #64748b; }
.visual-copy { margin: clamp(42px, 8vh, 86px) 0 22px; position: relative; z-index: 1; max-width: 520px; }
.visual-eyebrow { color: #0b927d; font-size: 10px; letter-spacing: 2.4px; font-weight: 800; }
.visual-copy h1 { margin: 14px 0 13px; font-size: clamp(32px, 3.3vw, 49px); line-height: 1.12; color: #10213e; letter-spacing: -1.5px; }
.visual-copy h1 span { color: #0b927d; }
.visual-copy p { max-width: 420px; color: #63718a; font-size: 14px; line-height: 1.8; margin: 0; }
.visual-image-wrap { width: min(100%, 510px); height: clamp(190px, 28vh, 290px); position: relative; z-index: 1; border-radius: 18px; overflow: hidden; box-shadow: 0 18px 42px rgba(20,43,77,.18); margin: 10px auto 22px; background: #cbd5e1; }
.visual-image { width: 100%; height: 100%; display: block; object-fit: cover; }
.image-caption { position: absolute; left: 14px; bottom: 14px; padding: 10px 14px; border-radius: 30px; background: rgba(8,24,49,.82); color: #fff; font-size: 11px; display: flex; align-items: center; gap: 8px; backdrop-filter: blur(8px); }
.caption-dot { width: 7px; height: 7px; background: #2dd4a7; border-radius: 50%; }
.visual-benefits { display: flex; flex-wrap: wrap; gap: 10px 18px; position: relative; z-index: 1; }
.visual-benefits div { display: flex; align-items: center; gap: 7px; color: #53627b; font-size: 11px; font-weight: 600; }
.benefit-icon { width: 17px; height: 17px; border-radius: 50%; display: grid; place-items: center; background: #d5f3eb; color: #07866f; font-size: 11px; font-weight: 800; }
.visual-footer { margin-top: auto; padding-top: 28px; color: #8a97aa; font-size: 10px; position: relative; z-index: 1; }

.register-form-side { min-width: 0; min-height: 100vh; padding: 28px clamp(22px, 4vw, 62px); box-sizing: border-box; display: flex; justify-content: center; align-items: center; background: linear-gradient(135deg, #00363d, #075b55); }
.register-wrapper { width: 100%; max-width: 850px; }
.register-header { text-align: center; color: #fff; margin-bottom: 18px; }
.register-header h2 { color: #fff; font-size: 21px; margin: 0 0 7px; }
.register-header p { color: #aebbd0; font-size: 13px; margin: 0; }
.register-steps { display: flex; align-items: center; justify-content: center; margin-bottom: 20px; gap: 12px; }
.step { display: flex; flex-direction: column; align-items: center; gap: 7px; color: #a7c8c1; font-size: 11px; white-space: nowrap; }
.step-circle { width: 30px; height: 30px; border-radius: 50%; display: flex; align-items: center; justify-content: center; background: #315b57; color: #fff; font-weight: bold; }
.step.active { color: #fff; }
.step.active .step-circle { background: #10b995; border: 2px solid #6ee7b7; }
.step.completed .step-circle { background: #10b981; }
.step-line { height: 2px; background: rgba(255,255,255,.28); width: clamp(20px,3vw,48px); }
.register-card { width: 100%; text-align: center; }
.form-message { display: block; margin: 12px 0; font-size: 12px; font-weight: 600; color: #fff; }
.form-message.error { color: #fca5a5; }
.form-message.success { color: #6ee7b7; }
.step-panel { width: 100%; box-sizing: border-box; }
.phone-step, .otp-step { background: #075b55; border: 1px solid rgba(255,255,255,.12); border-radius: 10px; padding: 28px 20px; color: #fff; display: flex; flex-direction: column; align-items: center; }
.phone-step h3, .otp-step h3 { color: #fff; font-size: 19px; margin: 0 0 18px; }
.otp-description { max-width: 360px; color: #b9c9c1; font-size: 12px; line-height: 1.6; margin: 0 auto 22px; }
.form-group { margin-bottom: 17px; width: 100%; min-width: 0; text-align: left; }
.phone-step .form-group, .otp-step .form-group { width: 280px; max-width: 100%; margin: 0 auto 17px; }
.form-group label { display: block; font-size: 12px; font-weight: 700; color: #e7f3ef; margin-bottom: 7px; }
.required { color: #ef4444; }
.register-input { width: 100%; height: 43px; border: 1px solid #dbe2ea; border-radius: 6px; padding: 0 12px; font-size: 13px; outline: none; box-sizing: border-box; background: #fff; color: #334155; }
.register-input:focus { border-color: #10b995; box-shadow: 0 0 0 3px rgba(16,185,149,.12); }
.otp-input { text-align: center; font-size: 22px; letter-spacing: 8px; font-weight: bold; }
.field-err { display: block; color: #fca5a5; font-size: 11px; margin-top: 4px; }
.account-step .field-err { color: #dc2626; }
.register-button { width: 280px; max-width: 100%; height: 44px; border: none; border-radius: 25px; background: #10b995; color: #fff; font-size: 14px; font-weight: 700; cursor: pointer; transition: .3s; margin: 8px auto 0; }
.register-button:hover { background: #087f68; }
.register-button:disabled { opacity: 0.65; cursor: not-allowed; }
.secondary-button { background: #e2e8f0; color: #334155; }
.secondary-button:hover { background: #cbd5e1; }
.password-hint { color: #b9c9c1; font-size: 10px; line-height: 1.5; max-width: 280px; margin: 5px auto 18px; }
.otp-countdown { display: block; margin-top: 8px; text-align: center; color: #d1fae5; font-size: 11.5px; }
.resend-otp-button { margin-top: 6px; background: transparent; border: 0; color: #6ee7c5; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: underline; }
.resend-otp-button:disabled { color: #94a3b8; cursor: not-allowed; text-decoration: none; }

.account-step { background: #075b55; border: 1px solid rgba(255,255,255,.12); padding: 14px; border-radius: 10px; text-align: left; }
.account-step > h3 { color: #fff; text-align: center; font-size: 16px; margin: 0 0 14px; }
.account-form-card { background: #fff; padding: 18px; border-radius: 9px; }
.account-form-title { display: flex; align-items: center; gap: 9px; color: #1e293b; font-size: 15px; font-weight: 700; margin-bottom: 16px; }
.account-step .form-group { margin-bottom: 10px; }
.account-step .form-group label { color: #334155; font-size: 11px; }
.account-step .register-input { height: 39px; font-size: 12px; border-color: #dce3eb; }
.account-step .form-row-three { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 10px; }
.account-step .form-row { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
.account-step .password-hint { color: #94a3b8; max-width: none; text-align: left; margin: -2px 0 14px; }
.dob-picker { cursor: pointer; color-scheme: light; }
.account-step .gender-group { margin-top: 12px; }
.account-step .checkbox-group { display: flex; align-items: flex-start; gap: 8px; margin: 8px 0; font-size: 11px; line-height: 1.5; color: #334155; }
.account-step .checkbox-group label { font-size: 11px; font-weight: 400; margin: 0; color: #334155; }
.account-step .checkbox-group a { color: #365f9c; text-decoration: none; }
.account-step .account-submit { width: 100%; height: 42px; border: none; border-radius: 25px; background: #10b981; color: #fff; font-size: 14px; font-weight: 700; cursor: pointer; margin-top: 8px; }
.account-step .account-submit:hover { background: #087f68; }
.account-step .account-submit:disabled { opacity: 0.65; cursor: not-allowed; }
.login-link { text-align: center; margin-top: 14px; font-size: 12px; color: #aebbd0; }
.login-link a { color: #6ee7c5; font-weight: bold; text-decoration: none; }
.d-none { display: none !important; }

@media (max-width: 1050px) {
    .register-layout { grid-template-columns: minmax(280px,.8fr) minmax(580px,1.2fr); }
    .register-form-side { padding: 24px 20px; }
    .register-visual { padding: 26px 28px 22px; }
}
@media (max-width: 850px) {
    .register-layout { grid-template-columns: 1fr; }
    .register-visual { min-height: auto; padding: 24px; }
    .visual-copy { margin: 28px 0 14px; }
    .visual-image-wrap { height: 190px; margin: 8px 0 16px; }
    .visual-footer { padding-top: 18px; }
    .register-form-side { min-height: auto; padding: 28px 18px 36px; }
}
@media (max-width: 560px) {
    .register-form-side { padding: 22px 12px 30px; }
    .register-steps { gap: 5px; }
    .step { font-size: 9px; }
    .step-line { width: 15px; }
    .account-step { padding: 9px; }
    .account-form-card { padding: 13px; }
    .account-step .form-row, .account-step .form-row-three { grid-template-columns: 1fr; gap: 0; }
}
</style>

<div class="register-page">
    <div class="register-layout">

        <!-- LEFT BRAND / VISUAL SECTION -->
        <section class="register-visual">
            <div class="visual-brand">
                <div class="brand-mark">R</div>
                <div class="brand-name">REKON <span>CONSTRUCTION</span></div>
            </div>

            <div class="visual-copy">
                <span class="visual-eyebrow">BUILD WITH CONFIDENCE</span>
                <h1>Build your future<br />with <span>REKON.</span></h1>
                <p>Create your account to stay connected with our projects, services and construction solutions.</p>
            </div>

            <div class="visual-image-wrap">
                <img class="visual-image" src="https://images.unsplash.com/photo-1504307651254-35680f356dfd?auto=format&fit=crop&w=1100&q=85" alt="Construction professionals working on a building project" />
                <div class="image-caption"><span class="caption-dot"></span> Building quality. Creating trust.</div>
            </div>

            <div class="visual-benefits">
                <div><span class="benefit-icon">✓</span><span>Project updates</span></div>
                <div><span class="benefit-icon">✓</span><span>Reliable services</span></div>
                <div><span class="benefit-icon">✓</span><span>One connected account</span></div>
            </div>
            <div class="visual-footer">© REKON Construction</div>
        </section>

        <!-- RIGHT REGISTRATION SECTION -->
        <section class="register-form-side">
            <div class="register-wrapper">

                <div class="register-header">
                    <h2>Create Your Account</h2>
                    <p>Join REKON Construction</p>
                </div>

                <!-- STEP INDICATOR -->
                <div class="register-steps">
                    <div class="step active" id="step1Indicator">
                        <div class="step-circle">1</div>
                        <span>Phone Number</span>
                    </div>
                    <div class="step-line"></div>
                    <div class="step" id="step2Indicator">
                        <div class="step-circle">2</div>
                        <span>Verify OTP</span>
                    </div>
                    <div class="step-line"></div>
                    <div class="step" id="step3Indicator">
                        <div class="step-circle">3</div>
                        <span>Account Details</span>
                    </div>
                </div>

                <div class="register-card">
                    <span id="lblMessage" class="form-message"></span>

                    <!-- STEP 1: PHONE NUMBER -->
                    <div id="pnlPhone" class="step-panel phone-step">
                        <h3>Register Your Phone Number</h3>
                        <div class="form-group">
                            <label for="txtPhone">Phone Number <span class="required">*</span></label>
                            <input id="txtPhone" type="text" class="register-input" maxlength="10"
                                   placeholder="Enter 10-digit mobile number"
                                   oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10); hideErr('errPhone');" />
                            <span id="errPhone" class="field-err d-none"></span>
                        </div>
                        <p class="password-hint">Enter your active mobile number. We will send an OTP to verify your phone number.</p>
                        <button type="button" id="btnSendOTP" class="register-button" onclick="sendRegOtp();">Send OTP</button>
                    </div>

                    <!-- STEP 2: OTP VERIFICATION -->
                    <div id="pnlOTP" class="step-panel otp-step d-none">
                        <h3>Verify Your Phone Number</h3>
                        <p class="otp-description">Enter the OTP sent to your registered mobile number.</p>
                        <div class="form-group">
                            <label for="txtOTP">Enter OTP <span class="required">*</span></label>
                            <input id="txtOTP" type="text" class="register-input otp-input" maxlength="6"
                                   placeholder="------"
                                   oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 6); hideErr('errOTP');" />
                            <span id="errOTP" class="field-err d-none"></span>
                            <span id="regOtpTimer" class="otp-countdown"></span>
                            <button type="button" id="btnResendRegOTP" class="resend-otp-button" onclick="resendRegOtp();">Resend OTP</button>
                        </div>
                        <button type="button" id="btnVerifyOTP" class="register-button" onclick="verifyRegOtp();">Verify OTP</button>
                        <button type="button" class="register-button secondary-button" onclick="backToPhone();">Change Phone Number</button>
                    </div>

                    <!-- STEP 3: ACCOUNT DETAILS -->
                    <div id="pnlAccount" class="step-panel account-step d-none">
                        <h3>Tell Us More About Yourself</h3>
                        <div class="account-form-card">
                            <div class="account-form-title">
                                <span class="title-icon">▣</span>
                                <span>Name as in Government Issued ID</span>
                            </div>

                            <div class="form-row-three">
                                <div class="form-group">
                                    <label for="txtFirstName">Legal First Name <span class="required">*</span></label>
                                    <input id="txtFirstName" type="text" class="register-input" placeholder="First name"
                                           oninput="this.value = this.value.replace(/[^A-Za-z]/g, ''); hideErr('errFirstName');" />
                                    <span id="errFirstName" class="field-err d-none"></span>
                                </div>
                                <div class="form-group">
                                    <label for="txtMiddleName">Legal Middle Name</label>
                                    <input id="txtMiddleName" type="text" class="register-input" placeholder="Middle name"
                                           oninput="this.value = this.value.replace(/[^A-Za-z]/g, ''); hideErr('errMiddleName');" />
                                    <span id="errMiddleName" class="field-err d-none"></span>
                                </div>
                                <div class="form-group">
                                    <label for="txtLastName">Legal Last Name <span class="required">*</span></label>
                                    <input id="txtLastName" type="text" class="register-input" placeholder="Last name"
                                           oninput="this.value = this.value.replace(/[^A-Za-z]/g, ''); hideErr('errLastName');" />
                                    <span id="errLastName" class="field-err d-none"></span>
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label for="txtEmail">Email <span class="required">*</span></label>
                                    <input id="txtEmail" type="email" class="register-input" placeholder="Email address" oninput="hideErr('errEmail');" />
                                    <span id="errEmail" class="field-err d-none"></span>
                                </div>
                                <div class="form-group">
                                    <label for="txtConfirmEmail">Confirm Email <span class="required">*</span></label>
                                    <input id="txtConfirmEmail" type="email" class="register-input" placeholder="Confirm email" oninput="hideErr('errConfirmEmail');" />
                                    <span id="errConfirmEmail" class="field-err d-none"></span>
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label for="txtPassword">Your Password <span class="required">*</span></label>
                                    <input id="txtPassword" type="password" class="register-input" placeholder="Password" oninput="hideErr('errPassword');" />
                                    <span id="errPassword" class="field-err d-none"></span>
                                </div>
                                <div class="form-group">
                                    <label for="txtConfirmPassword">Confirm Password <span class="required">*</span></label>
                                    <input id="txtConfirmPassword" type="password" class="register-input" placeholder="Confirm password" oninput="hideErr('errConfirmPassword');" />
                                    <span id="errConfirmPassword" class="field-err d-none"></span>
                                </div>
                            </div>

                            <p class="password-hint">
                                Password must contain at least one uppercase letter, one lowercase letter, one number and one special character. Minimum 8 characters.
                            </p>

                            <div class="form-group">
                                <label for="dobPicker">Date of Birth <span class="required">*</span></label>
                                <input id="dobPicker" type="date" class="register-input dob-picker"
                                       min="1900-01-01"
                                       max="<%= DateTime.Today.AddDays(-1).ToString("yyyy-MM-dd") %>"
                                       oninput="hideErr('errDOB');" />
                                <span id="errDOB" class="field-err d-none"></span>
                            </div>

                            <div class="form-group gender-group">
                                <label for="ddlGender">Gender <span class="required">*</span></label>
                                <select id="ddlGender" class="register-input" onchange="hideErr('errGender');">
                                    <option value="">Select Gender</option>
                                    <option value="Male">Male</option>
                                    <option value="Female">Female</option>
                                    <option value="Other">Other</option>
                                    <option value="PreferNotToSay">Prefer not to say</option>
                                </select>
                                <span id="errGender" class="field-err d-none"></span>
                            </div>

                            <div class="checkbox-group">
                                <input id="chkOffers" type="checkbox" />
                                <label for="chkOffers">Please keep me informed of new services and special offers.</label>
                            </div>

                            <div class="checkbox-group">
                                <input id="chkTerms" type="checkbox" onchange="hideErr('errTerms');" />
                                <label for="chkTerms">
                                    I have reviewed and accepted the
                                    <a href="<%= ResolveUrl("~/Terms.aspx") %>">Terms of Service</a>
                                    and
                                    <a href="<%= ResolveUrl("~/Privacy.aspx") %>">Privacy Policy</a>.
                                </label>
                            </div>
                            <span id="errTerms" class="field-err d-none"></span>

                            <button type="button" id="btnCreateAccount" class="account-submit" onclick="submitRegistration();">Submit</button>
                        </div>
                    </div>

                    <div class="login-link">
                        Already a user?
                        <a href="<%= ResolveUrl("~/UserLogin.aspx") %>">Login Here</a>
                    </div>
                </div>
            </div>
        </section>
    </div>
</div>

<script type="text/javascript">
    var regTimerId = null;

    function showErr(id, msg) {
        var el = document.getElementById(id);
        if (!el) return;
        el.textContent = msg;
        el.classList.remove("d-none");
    }

    function hideErr(id) {
        var el = document.getElementById(id);
        if (!el) return;
        el.textContent = "";
        el.classList.add("d-none");
    }

    function showMessage(text, isSuccess) {
        var el = document.getElementById("lblMessage");
        el.textContent = text || "";
        el.className = "form-message " + (text ? (isSuccess ? "success" : "error") : "");
    }

    function setStep(step) {
        document.getElementById("pnlPhone").classList.toggle("d-none", step !== 1);
        document.getElementById("pnlOTP").classList.toggle("d-none", step !== 2);
        document.getElementById("pnlAccount").classList.toggle("d-none", step !== 3);

        document.getElementById("step1Indicator").className = step === 1 ? "step active" : "step completed";
        document.getElementById("step2Indicator").className = step === 2 ? "step active" : (step > 2 ? "step completed" : "step");
        document.getElementById("step3Indicator").className = step === 3 ? "step active" : "step";
    }

    function startRegCountdown(seconds) {
        if (regTimerId) clearInterval(regTimerId);
        var timer = document.getElementById("regOtpTimer");
        var btn = document.getElementById("btnResendRegOTP");
        var remaining = Math.max(0, parseInt(seconds, 10) || 0);

        function tick() {
            if (remaining <= 0) {
                timer.textContent = "You can resend the OTP now.";
                btn.disabled = false;
                clearInterval(regTimerId);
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
        regTimerId = setInterval(tick, 1000);
    }

    function postReg(method, payload, btnId, onDone) {
        var btn = btnId ? document.getElementById(btnId) : null;
        if (btn) btn.disabled = true;

        $.ajax({
            url: '<%= ResolveUrl("~/Register.aspx/") %>' + method,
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

    function sendRegOtp() {
        var phone = document.getElementById("txtPhone").value.trim();
        if (!/^[6-9][0-9]{9}$/.test(phone)) {
            showErr("errPhone", "Enter a valid 10-digit Indian phone number.");
            return;
        }
        hideErr("errPhone");

        postReg("SendRegistrationOtp", { phone: phone }, "btnSendOTP", function (res) {
            if (res.Status === "otp") {
                document.getElementById("txtOTP").value = "";
                setStep(2);
                showMessage(res.Message, true);
                startRegCountdown(res.ResendSeconds);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function resendRegOtp() {
        postReg("ResendRegistrationOtp", {}, "btnResendRegOTP", function (res) {
            if (res.Status === "restart") {
                setStep(1);
                showMessage(res.Message, false);
            } else if (res.Status === "otp") {
                showMessage(res.Message, true);
                startRegCountdown(res.ResendSeconds);
            } else {
                showMessage(res.Message, false);
                if (res.ResendSeconds > 0) startRegCountdown(res.ResendSeconds);
            }
        });
    }

    function verifyRegOtp() {
        var otp = document.getElementById("txtOTP").value.trim();
        if (!/^[0-9]{6}$/.test(otp)) {
            showErr("errOTP", "OTP must contain exactly 6 digits.");
            return;
        }
        hideErr("errOTP");

        postReg("VerifyRegistrationOtp", { otp: otp }, "btnVerifyOTP", function (res) {
            if (res.Status === "verified") {
                setStep(3);
                showMessage(res.Message, true);
            } else if (res.Status === "restart") {
                setStep(1);
                showMessage(res.Message, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }

    function backToPhone() {
        if (regTimerId) clearInterval(regTimerId);
        postReg("ResetRegistration", {}, null, function () {
            setStep(1);
            showMessage("", true);
        });
    }

    function submitRegistration() {
        var firstName = document.getElementById("txtFirstName").value.trim();
        var middleName = document.getElementById("txtMiddleName").value.trim();
        var lastName = document.getElementById("txtLastName").value.trim();
        var email = document.getElementById("txtEmail").value.trim();
        var confirmEmail = document.getElementById("txtConfirmEmail").value.trim();
        var password = document.getElementById("txtPassword").value;
        var confirmPassword = document.getElementById("txtConfirmPassword").value;
        var dob = document.getElementById("dobPicker").value;
        var gender = document.getElementById("ddlGender").value;
        var offersAccepted = document.getElementById("chkOffers").checked;
        var termsAccepted = document.getElementById("chkTerms").checked;

        var ok = true;
        if (!/^[A-Za-z]+$/.test(firstName)) { showErr("errFirstName", "First Name must contain letters only."); ok = false; }
        if (middleName && !/^[A-Za-z]+$/.test(middleName)) { showErr("errMiddleName", "Middle Name must contain letters only."); ok = false; }
        if (!/^[A-Za-z]+$/.test(lastName)) { showErr("errLastName", "Last Name must contain letters only."); ok = false; }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { showErr("errEmail", "Enter a valid email address."); ok = false; }
        if (email.toLowerCase() !== confirmEmail.toLowerCase()) { showErr("errConfirmEmail", "Email addresses do not match."); ok = false; }
        if (!/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,}$/.test(password)) {
            showErr("errPassword", "Password must contain 8+ chars, uppercase, lowercase, number and special character.");
            ok = false;
        }
        if (password !== confirmPassword) { showErr("errConfirmPassword", "Passwords do not match."); ok = false; }
        if (!dob) { showErr("errDOB", "Please select your date of birth."); ok = false; }
        if (!gender) { showErr("errGender", "Please select your gender."); ok = false; }
        if (!termsAccepted) { showErr("errTerms", "Please accept the Terms and Conditions."); ok = false; }
        if (!ok) return;

        postReg("RegisterUser", {
            firstName: firstName,
            middleName: middleName,
            lastName: lastName,
            email: email,
            confirmEmail: confirmEmail,
            password: password,
            confirmPassword: confirmPassword,
            dob: dob,
            gender: gender,
            offersAccepted: offersAccepted,
            termsAccepted: termsAccepted
        }, "btnCreateAccount", function (res) {
            if (res.Status === "success") {
                showMessage(res.Message, true);
                document.getElementById("btnCreateAccount").disabled = true;
            } else if (res.Status === "restart") {
                setStep(1);
                showMessage(res.Message, false);
            } else {
                showMessage(res.Message, false);
            }
        });
    }
</script>

</asp:Content>