<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="MyApplication01.Profile" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .pf-wrap { max-width: 1020px; margin: 0 auto; }
        .pf-card {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 14px;
            padding: 28px;
            margin-bottom: 22px;
            box-shadow: 0 6px 20px rgba(3, 47, 53, .05);
        }
        .pf-header {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding-bottom: 22px;
            border-bottom: 1px solid #e5efec;
            margin-bottom: 24px;
        }
        .pf-identity { display: flex; align-items: center; gap: 18px; }
        .pf-avatar {
            width: 82px;
            height: 82px;
            border-radius: 50%;
            object-fit: cover;
            border: 3px solid #10b995;
            background: #e6f4f1;
        }
        .pf-identity h2 { margin: 0 0 4px; color: #032f35; font-size: 22px; }
        .pf-role-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            background: #ecfdf5;
            color: #065f46;
            border: 1px solid #6ee7b7;
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: .6px;
        }
        .pf-meter-box { min-width: 240px; }
        .pf-meter-top {
            display: flex;
            justify-content: space-between;
            font-size: 12.5px;
            font-weight: 700;
            color: #183b3a;
            margin-bottom: 6px;
        }
        .pf-bar-track {
            width: 100%;
            height: 10px;
            border-radius: 999px;
            background: #e2ece9;
            overflow: hidden;
        }
        .pf-bar-fill {
            height: 100%;
            background: linear-gradient(90deg, #075b55, #10b995);
            border-radius: 999px;
            transition: width .25s ease;
        }
        .pf-sec-title {
            font-size: 15px;
            font-weight: 800;
            color: #032f35;
            margin: 24px 0 14px;
            padding-bottom: 8px;
            border-bottom: 1px solid #edf3f1;
        }
        .pf-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px 20px;
        }
        .pf-field.full { grid-column: 1 / -1; }
        .pf-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #183b3a;
            margin-bottom: 6px;
        }
        .pf-input, .pf-textarea {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13.5px;
            font-family: inherit;
            color: #0f172a;
            background: #fff;
            outline: none;
        }
        .pf-input { height: 42px; }
        .pf-input[readonly] { background: #f3f7f6; color: #64748b; }
        .pf-textarea { min-height: 90px; resize: vertical; }
        .pf-input:focus, .pf-textarea:focus {
            border-color: #10b995;
            box-shadow: 0 0 0 3px rgba(16, 185, 149, .14);
        }
        .pf-input.is-invalid { border-color: #dc2626; }
        .pf-err {
            display: block;
            color: #dc2626;
            font-size: 11.5px;
            font-weight: 600;
            margin-top: 4px;
            min-height: 15px;
        }
        .pf-alert {
            padding: 13px 16px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 18px;
        }
        .pf-alert-ok { background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .pf-alert-err { background: #fef2f2; border: 1px solid #fca5a5; color: #991b1b; }
        .pf-actions {
            margin-top: 26px;
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }
        .pf-btn {
            padding: 12px 28px;
            border: none;
            border-radius: 8px;
            background: #075b55;
            color: #fff;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: background .2s ease;
        }
        .pf-btn:hover { background: #10b995; }
        @media (max-width: 720px) {
            .pf-grid { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">
    <div class="pf-wrap">
        <div class="pf-card">

            <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="pf-alert">
                <asp:Label ID="lblAlert" runat="server" />
            </asp:Panel>

            <div class="pf-header">
                <div class="pf-identity">
                    <img id="imgPreview" runat="server" class="pf-avatar" alt="Profile Photo"
                         src="https://ui-avatars.com/api/?name=REKON&background=032f35&color=34d399&size=128" />
                    <div>
                        <h2><asp:Label ID="lblHeaderName" runat="server" /></h2>
                        <span class="pf-role-badge"><asp:Label ID="lblHeaderRole" runat="server" /></span>
                    </div>
                </div>

                <div class="pf-meter-box">
                    <div class="pf-meter-top">
                        <span>Profile Completion</span>
                        <span id="lblPercentText"><asp:Literal ID="litCompletion" runat="server" Text="0" />%</span>
                    </div>
                    <div class="pf-bar-track">
                        <div id="barFill" class="pf-bar-fill" runat="server"></div>
                    </div>
                </div>
            </div>

            <!-- BASIC DETAILS -->
            <div class="pf-sec-title">Basic Information</div>
            <div class="pf-grid">
                <div class="pf-field">
                    <label for="<%= txtFullName.ClientID %>">Full Name *</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="pf-input pf-track" MaxLength="150" />
                    <span class="pf-err" id="errFullName"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtEmail.ClientID %>">Registered Email (Read-Only)</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="pf-input" ReadOnly="true" />
                    <span class="pf-err"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtPhone.ClientID %>">Mobile Number (10 Digits) *</label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="pf-input pf-track" MaxLength="10" placeholder="e.g., 9876543210" />
                    <span class="pf-err" id="errPhone"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= fuPhoto.ClientID %>">Profile Photo (JPG / PNG / WEBP, max 2 MB)</label>
                    <asp:FileUpload ID="fuPhoto" runat="server" CssClass="pf-input" accept=".jpg,.jpeg,.png,.webp" />
                    <span class="pf-err" id="errPhoto"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= ddlGender.ClientID %>">Gender *</label>
                    <asp:DropDownList ID="ddlGender" runat="server" CssClass="pf-input pf-track">
                        <asp:ListItem Value="">Select Gender</asp:ListItem>
                        <asp:ListItem Value="Male">Male</asp:ListItem>
                        <asp:ListItem Value="Female">Female</asp:ListItem>
                        <asp:ListItem Value="Other">Other</asp:ListItem>
                    </asp:DropDownList>
                    <span class="pf-err" id="errGender"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtDob.ClientID %>">Date of Birth *</label>
                    <asp:TextBox ID="txtDob" runat="server" CssClass="pf-input pf-track" TextMode="Date" />
                    <span class="pf-err" id="errDob"></span>
                </div>
            </div>

            <!-- ADDRESS & TAX DETAILS (USED ON GST INVOICES) -->
            <div class="pf-sec-title">Address &amp; Tax Information (Used on GST Invoices)</div>
            <div class="pf-grid">
                <div class="pf-field full">
                    <label for="<%= txtAddress.ClientID %>">Street Address *</label>
                    <asp:TextBox ID="txtAddress" runat="server" CssClass="pf-input pf-track" MaxLength="300" placeholder="House / Plot No., Sector, Locality" />
                    <span class="pf-err" id="errAddress"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtCity.ClientID %>">City *</label>
                    <asp:TextBox ID="txtCity" runat="server" CssClass="pf-input pf-track" MaxLength="100" placeholder="e.g., Mohali" />
                    <span class="pf-err" id="errCity"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= ddlState.ClientID %>">State * (Punjab = CGST+SGST, Others = IGST)</label>
                    <asp:DropDownList ID="ddlState" runat="server" CssClass="pf-input pf-track">
                        <asp:ListItem Value="">Select State</asp:ListItem>
                        <asp:ListItem Value="Punjab">Punjab</asp:ListItem>
                        <asp:ListItem Value="Chandigarh">Chandigarh</asp:ListItem>
                        <asp:ListItem Value="Haryana">Haryana</asp:ListItem>
                        <asp:ListItem Value="Delhi">Delhi</asp:ListItem>
                        <asp:ListItem Value="Himachal Pradesh">Himachal Pradesh</asp:ListItem>
                        <asp:ListItem Value="Uttarakhand">Uttarakhand</asp:ListItem>
                        <asp:ListItem Value="Rajasthan">Rajasthan</asp:ListItem>
                        <asp:ListItem Value="Maharashtra">Maharashtra</asp:ListItem>
                        <asp:ListItem Value="Karnataka">Karnataka</asp:ListItem>
                        <asp:ListItem Value="Uttar Pradesh">Uttar Pradesh</asp:ListItem>
                        <asp:ListItem Value="Other">Other</asp:ListItem>
                    </asp:DropDownList>
                    <span class="pf-err" id="errState"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtPincode.ClientID %>">PIN Code (6 Digits) *</label>
                    <asp:TextBox ID="txtPincode" runat="server" CssClass="pf-input pf-track" MaxLength="6" placeholder="e.g., 160062" />
                    <span class="pf-err" id="errPincode"></span>
                </div>

                <div class="pf-field">
                    <label for="<%= txtPan.ClientID %>">PAN Number (Optional — e.g., ABCDE1234F)</label>
                    <asp:TextBox ID="txtPan" runat="server" CssClass="pf-input" MaxLength="10" style="text-transform:uppercase;" placeholder="ABCDE1234F" />
                    <span class="pf-err" id="errPan"></span>
                </div>

                <div class="pf-field full">
                    <label for="<%= txtGstin.ClientID %>">GSTIN (Optional — 15 Characters for Business Tax Credit)</label>
                    <asp:TextBox ID="txtGstin" runat="server" CssClass="pf-input" MaxLength="15" style="text-transform:uppercase;" placeholder="03ABCDE1234F1Z5" />
                    <span class="pf-err" id="errGstin"></span>
                </div>
            </div>

            <!-- EMPLOYEE SPECIFIC -->
            <asp:Panel ID="pnlEmployeeSection" runat="server" Visible="false">
                <div class="pf-sec-title">Employee Details</div>
                <div class="pf-grid">
                    <div class="pf-field">
                        <label for="<%= txtEmployeeCode.ClientID %>">Employee Code *</label>
                        <asp:TextBox ID="txtEmployeeCode" runat="server" CssClass="pf-input pf-track" MaxLength="40" placeholder="e.g., EMP-1042" />
                        <span class="pf-err" id="errEmpCode"></span>
                    </div>
                    <div class="pf-field">
                        <label for="<%= txtDepartment.ClientID %>">Department *</label>
                        <asp:TextBox ID="txtDepartment" runat="server" CssClass="pf-input pf-track" MaxLength="100" placeholder="e.g., Civil Engineering / Support" />
                        <span class="pf-err" id="errDept"></span>
                    </div>
                    <div class="pf-field full">
                        <label for="<%= txtDesignation.ClientID %>">Designation *</label>
                        <asp:TextBox ID="txtDesignation" runat="server" CssClass="pf-input pf-track" MaxLength="100" placeholder="e.g., Project Architect" />
                        <span class="pf-err" id="errDesig"></span>
                    </div>
                </div>
            </asp:Panel>

            <!-- AGENT / BROKER SPECIFIC -->
            <asp:Panel ID="pnlAgentSection" runat="server" Visible="false">
                <div class="pf-sec-title">Broker / Agency Credentials</div>
                <div class="pf-grid">
                    <div class="pf-field">
                        <label for="<%= txtAgencyName.ClientID %>">Agency / Brokerage Name *</label>
                        <asp:TextBox ID="txtAgencyName" runat="server" CssClass="pf-input pf-track" MaxLength="150" placeholder="e.g., Apex Realty Partners" />
                        <span class="pf-err" id="errAgency"></span>
                    </div>
                    <div class="pf-field">
                        <label for="<%= txtRera.ClientID %>">RERA / Broker License No. *</label>
                        <asp:TextBox ID="txtRera" runat="server" CssClass="pf-input pf-track" MaxLength="60" placeholder="e.g., PBRERA-SAS81-REA0123" />
                        <span class="pf-err" id="errRera"></span>
                    </div>
                    <div class="pf-field full">
                        <label for="<%= txtExperience.ClientID %>">Years of Real-Estate / Construction Experience *</label>
                        <asp:TextBox ID="txtExperience" runat="server" CssClass="pf-input pf-track" TextMode="Number" placeholder="e.g., 5" />
                        <span class="pf-err" id="errExp"></span>
                    </div>
                </div>
            </asp:Panel>

            <!-- CUSTOMER SPECIFIC -->
            <asp:Panel ID="pnlCustomerSection" runat="server" Visible="false">
                <div class="pf-sec-title">Project Preferences</div>
                <div class="pf-grid">
                    <div class="pf-field">
                        <label for="<%= ddlPrefCategory.ClientID %>">Preferred Project Type *</label>
                        <asp:DropDownList ID="ddlPrefCategory" runat="server" CssClass="pf-input pf-track">
                            <asp:ListItem Value="">Select Category</asp:ListItem>
                            <asp:ListItem Value="Houses">Houses</asp:ListItem>
                            <asp:ListItem Value="Villas">Villas</asp:ListItem>
                            <asp:ListItem Value="Mansions">Mansions</asp:ListItem>
                            <asp:ListItem Value="Buildings">Buildings</asp:ListItem>
                            <asp:ListItem Value="Skyscrapers">Skyscrapers</asp:ListItem>
                            <asp:ListItem Value="Schools">Schools</asp:ListItem>
                            <asp:ListItem Value="Hospitals">Hospitals</asp:ListItem>
                            <asp:ListItem Value="Parks">Parks</asp:ListItem>
                            <asp:ListItem Value="Roads">Roads</asp:ListItem>
                            <asp:ListItem Value="Bridges">Bridges</asp:ListItem>
                            <asp:ListItem Value="Railroads">Railroads</asp:ListItem>
                        </asp:DropDownList>
                        <span class="pf-err" id="errPrefCat"></span>
                    </div>
                    <div class="pf-field">
                        <label for="<%= txtPrefBudget.ClientID %>">Estimated Construction Budget (INR) *</label>
                        <asp:TextBox ID="txtPrefBudget" runat="server" CssClass="pf-input pf-track" TextMode="Number" placeholder="e.g., 20000000" />
                        <span class="pf-err" id="errPrefBudget"></span>
                    </div>
                </div>
            </asp:Panel>

            <div class="pf-sec-title">About / Bio</div>
            <div class="pf-grid">
                <div class="pf-field full">
                    <label for="<%= txtBio.ClientID %>">Short Bio (Optional)</label>
                    <asp:TextBox ID="txtBio" runat="server" CssClass="pf-textarea" TextMode="MultiLine" MaxLength="500" placeholder="Tell us about your work or project goals..." />
                </div>
            </div>

            <div class="pf-actions">
                <asp:Button
                    ID="btnSaveProfile"
                    runat="server"
                    Text="Save Profile"
                    CssClass="pf-btn"
                    OnClientClick="return validateProfileForm();"
                    OnClick="btnSaveProfile_Click" />
            </div>

        </div>
    </div>

    <script type="text/javascript">
        function setFieldErr(inputId, errId, msg) {
            var el = document.getElementById(inputId);
            var err = document.getElementById(errId);
            if (!el || !err) return true;
            if (msg) {
                el.classList.add("is-invalid");
                err.textContent = msg;
                return false;
            }
            el.classList.remove("is-invalid");
            err.textContent = "";
            return true;
        }

        function updateLiveMeter() {
            var tracked = document.querySelectorAll(".pf-track");
            if (!tracked.length) return;
            var filled = 0;
            for (var i = 0; i < tracked.length; i++) {
                if (tracked[i].value && tracked[i].value.trim() !== "") filled++;
            }
            var pct = Math.round((filled / tracked.length) * 100);
            document.getElementById("lblPercentText").textContent = pct + "%";
            document.getElementById("barFill").style.width = pct + "%";
        }

        function validateProfileForm() {
            var ok = true;

            var nameId = "<%= txtFullName.ClientID %>";
            var phoneId = "<%= txtPhone.ClientID %>";
            var genderId = "<%= ddlGender.ClientID %>";
            var dobId = "<%= txtDob.ClientID %>";
            var addrId = "<%= txtAddress.ClientID %>";
            var cityId = "<%= txtCity.ClientID %>";
            var stateId = "<%= ddlState.ClientID %>";
            var pinId = "<%= txtPincode.ClientID %>";
            var panId = "<%= txtPan.ClientID %>";
            var gstId = "<%= txtGstin.ClientID %>";

            var nameVal = document.getElementById(nameId).value.trim();
            ok = setFieldErr(nameId, "errFullName", nameVal.length < 2 ? "Enter your full name (min 2 chars)." : "") && ok;

            var phoneVal = document.getElementById(phoneId).value.trim();
            ok = setFieldErr(phoneId, "errPhone", !/^[6-9]\d{9}$/.test(phoneVal) ? "Enter a valid 10-digit Indian mobile number." : "") && ok;

            ok = setFieldErr(genderId, "errGender", !document.getElementById(genderId).value ? "Please select gender." : "") && ok;
            ok = setFieldErr(dobId, "errDob", !document.getElementById(dobId).value ? "Please enter date of birth." : "") && ok;
            ok = setFieldErr(addrId, "errAddress", document.getElementById(addrId).value.trim().length < 5 ? "Enter your full street address." : "") && ok;
            ok = setFieldErr(cityId, "errCity", document.getElementById(cityId).value.trim().length < 2 ? "Enter your city." : "") && ok;
            ok = setFieldErr(stateId, "errState", !document.getElementById(stateId).value ? "Please select your state." : "") && ok;

            var pinVal = document.getElementById(pinId).value.trim();
            ok = setFieldErr(pinId, "errPincode", !/^\d{6}$/.test(pinVal) ? "Enter a valid 6-digit PIN code." : "") && ok;

            var panVal = document.getElementById(panId).value.trim().toUpperCase();
            ok = setFieldErr(panId, "errPan", (panVal && !/^[A-Z]{5}[0-9]{4}[A-Z]$/.test(panVal)) ? "Invalid PAN format (e.g., ABCDE1234F)." : "") && ok;

            var gstVal = document.getElementById(gstId).value.trim().toUpperCase();
            ok = setFieldErr(gstId, "errGstin", (gstVal && !/^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/.test(gstVal)) ? "Invalid 15-character GSTIN format." : "") && ok;

            // Role-specific required checks (only if rendered on page)
            var empCode = document.getElementById("<%= txtEmployeeCode.ClientID %>");
            if (empCode) {
                ok = setFieldErr(empCode.id, "errEmpCode", !empCode.value.trim() ? "Employee code is required." : "") && ok;
                var dept = document.getElementById("<%= txtDepartment.ClientID %>");
                ok = setFieldErr(dept.id, "errDept", !dept.value.trim() ? "Department is required." : "") && ok;
                var desig = document.getElementById("<%= txtDesignation.ClientID %>");
                ok = setFieldErr(desig.id, "errDesig", !desig.value.trim() ? "Designation is required." : "") && ok;
            }

            var agency = document.getElementById("<%= txtAgencyName.ClientID %>");
            if (agency) {
                ok = setFieldErr(agency.id, "errAgency", !agency.value.trim() ? "Agency name is required." : "") && ok;
                var rera = document.getElementById("<%= txtRera.ClientID %>");
                ok = setFieldErr(rera.id, "errRera", !rera.value.trim() ? "RERA / Broker license is required." : "") && ok;
                var exp = document.getElementById("<%= txtExperience.ClientID %>");
                var expNum = parseInt(exp.value, 10);
                ok = setFieldErr(exp.id, "errExp", (isNaN(expNum) || expNum < 0 || expNum > 60) ? "Enter valid years of experience (0-60)." : "") && ok;
            }

            var prefCat = document.getElementById("<%= ddlPrefCategory.ClientID %>");
            if (prefCat) {
                ok = setFieldErr(prefCat.id, "errPrefCat", !prefCat.value ? "Select your preferred project type." : "") && ok;
                var budget = document.getElementById("<%= txtPrefBudget.ClientID %>");
                var bNum = parseFloat(budget.value);
                ok = setFieldErr(budget.id, "errPrefBudget", (isNaN(bNum) || bNum < 100000) ? "Enter estimated budget (min ₹1,00,000)." : "") && ok;
            }

            return ok;
        }

        document.addEventListener("DOMContentLoaded", function () {
            var tracked = document.querySelectorAll(".pf-track");
            for (var i = 0; i < tracked.length; i++) {
                tracked[i].addEventListener("input", updateLiveMeter);
                tracked[i].addEventListener("change", updateLiveMeter);
            }

            // Instant photo preview + client file validation
            var fu = document.getElementById("<%= fuPhoto.ClientID %>");
            var preview = document.getElementById("<%= imgPreview.ClientID %>");
            if (fu && preview) {
                fu.addEventListener("change", function() {
                    var err = document.getElementById("errPhoto");
                    err.textContent = "";
                    if (!fu.files || !fu.files[0]) return;
                    var file = fu.files[0];
                    var allowed = /\.(jpg|jpeg|png|webp)$/i;
                    if (!allowed.test(file.name)) {
                        err.textContent = "Only JPG, PNG, or WEBP images are allowed.";
                        fu.value = "";
                        return;
                    }
                    if (file.size > 5 * 1024 * 1024) {
                        err.textContent = "Image must be under 5 MB.";
                        fu.value = "";
                        return;
                    }
                    var reader = new FileReader();
                    reader.onload = function(ev) { preview.src = ev.target.result; };
                    reader.readAsDataURL(file);
                });
            }
        });
    </script>
</asp:Content>