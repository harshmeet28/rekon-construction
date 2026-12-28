<%@ Page Title="Employee Dashboard" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MyApplication01.EmployeeDashboard" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* ============ RECIPIENT TOOLBAR & TABLE ============ */
        .emp-toolbar {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
        }
        .emp-search {
            height: 38px;
            min-width: 220px;
            padding: 0 12px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .emp-search:focus, .emp-filter:focus { border-color: var(--rk-emerald); }
        .emp-filter {
            height: 38px;
            padding: 0 10px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
            cursor: pointer;
        }
        .add-recipient-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            height: 38px;
            padding: 0 18px;
            border: none;
            border-radius: 8px;
            background: linear-gradient(135deg, #059669, #10b995);
            color: #fff;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 6px 16px rgba(16, 185, 149, 0.25);
            transition: 0.2s;
            white-space: nowrap;
        }
        .add-recipient-btn:hover { background: linear-gradient(135deg, #047857, #059669); transform: translateY(-1px); }
        .plus-sign { font-size: 16px; line-height: 1; font-weight: 800; }

        .page-toast {
            display: none;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .page-toast.success { display: block; background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .page-toast.error { display: block; background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

        .rcp-count {
            padding: 4px 10px;
            border-radius: 999px;
            background: #ecfdf5;
            color: #075b55;
            font-size: 12px;
            font-weight: 700;
            border: 1px solid #a7f3d0;
            white-space: nowrap;
        }
        .rcp-table-wrap { width: 100%; overflow-x: auto; }
        .rcp-table { width: 100%; border-collapse: collapse; font-size: 13px; min-width: 780px; }
        .rcp-table th {
            text-align: left;
            padding: 12px 14px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .rcp-table td {
            padding: 12px 14px;
            border-bottom: 1px solid #eef2f1;
            color: #1e293b;
            vertical-align: top;
        }
        .rcp-table tbody tr:hover { background: #f8fbfa; }
        .rcp-badge {
            display: inline-block;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 700;
            background: #ecfdf5;
            color: #075b55;
            border: 1px solid #bbf7d0;
            white-space: nowrap;
        }
        .rcp-badge.type-jointaccount { background: #e0f2fe; color: #075985; border-color: #bae6fd; }
        .rcp-badge.type-business { background: #fef3c7; color: #92400e; border-color: #fde68a; }
        .rcp-sub { display: block; font-size: 11.5px; color: #64748b; margin-top: 2px; }
        .rcp-empty { text-align: center; padding: 32px 16px; color: #64748b; font-size: 13.5px; }

        /* ============ ADD RECIPIENT MODAL ============ */
        .popup-bg {
            display: none;
            position: fixed;
            inset: 0;
            z-index: 10000;
            background: rgba(15, 23, 42, 0.55);
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .popup-bg.open { display: flex; }
        .popup-box {
            width: 100%;
            max-width: 720px;
            max-height: 92vh;
            background: #fff;
            border-radius: 10px;
            box-shadow: 0 24px 60px rgba(3, 47, 53, 0.28);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .popup-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 18px 24px;
            border-bottom: 1px solid #e5e7eb;
            flex-shrink: 0;
        }
        .popup-head h3 { margin: 0; font-size: 17px; font-weight: 700; color: #032f35; }
        .close-btn {
            width: 32px;
            height: 32px;
            border: none;
            border-radius: 6px;
            background: transparent;
            color: #64748b;
            font-size: 22px;
            cursor: pointer;
        }
        .close-btn:hover { background: #f1f5f9; color: #032f35; }
        .popup-body { padding: 18px 24px 24px; flex: 1; overflow-y: auto; }
        .type-tabs { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-bottom: 18px; }
        .tab-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 10px 12px;
            border: 1.5px solid #dbe7e3;
            border-radius: 8px;
            background: #fff;
            color: #475569;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: 0.2s;
        }
        .tab-btn:hover { border-color: #10b995; color: #032f35; background: #f0fdf9; }
        .tab-btn.active { border-color: #075b55; background: #ecfdf5; color: #032f35; font-weight: 700; }
        .tab-panel { display: none; }
        .tab-panel.active { display: block; }
        .form-row { margin-bottom: 14px; }
        .form-row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 14px; }
        .form-row-phone { display: grid; grid-template-columns: 150px 1fr; gap: 12px; }
        .form-row-dob { display: grid; grid-template-columns: 100px 1fr 140px; gap: 12px; }
        .field-label { display: block; font-size: 12px; font-weight: 600; color: #334155; margin-bottom: 6px; }
        .req-star { color: #dc2626; margin-left: 2px; }
        .form-input, .form-select {
            width: 100%;
            height: 40px;
            padding: 0 12px;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            font-size: 13px;
            color: #1e293b;
            background: #fff;
            outline: none;
        }
        .form-select { padding: 0 10px; cursor: pointer; }
        .form-input:focus, .form-select:focus { border-color: #075b55; box-shadow: 0 0 0 2px rgba(7, 91, 85, 0.12); }
        .section-bar {
            background: #075b55;
            color: #fff;
            font-size: 13px;
            font-weight: 700;
            padding: 10px 14px;
            border-radius: 4px;
            margin: 18px 0 14px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .help-dot {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 16px;
            height: 16px;
            border: 1.5px solid #c9ece1;
            border-radius: 50%;
            font-size: 10px;
            font-weight: 700;
            color: #fff;
            cursor: help;
        }
        .popup-foot {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            padding: 14px 24px;
            border-top: 1px solid #e5e7eb;
            background: #fff;
            flex-shrink: 0;
        }
        .confirm-btn {
            padding: 9px 28px;
            border: none;
            border-radius: 999px;
            background: #075b55;
            color: #fff;
            font-size: 13.5px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.2s;
        }
        .confirm-btn:hover:not(:disabled) { background: #059669; }
        .confirm-btn:disabled { opacity: 0.6; cursor: not-allowed; }
        body.no-scroll { overflow: hidden; }
        .bank-extra-row { display: none; }
        .bank-extra-row.show { display: grid; }
        .form-input[readonly] { background: #f8fafc; color: #475569; cursor: not-allowed; }
        .form-input.input-error, .form-select.input-error { border-color: #dc2626; background: #fef2f2; }
        .err-msg { display: block; color: #dc2626; font-size: 11.5px; font-weight: 600; margin-top: 4px; }
        .rcp-status { display: none; padding: 10px 14px; border-radius: 6px; font-size: 12.5px; font-weight: 600; margin-bottom: 14px; }
        .rcp-status.error { display: block; background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .rcp-status.success { display: block; background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }

        @media (max-width: 600px) {
            .type-tabs, .form-row-2, .form-row-phone, .form-row-dob { grid-template-columns: 1fr; }
            .emp-search { min-width: 0; width: 100%; }
        }
    </style>
</asp:Content>

<asp:Content ID="DashboardContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO BANNER -->
    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Employee Portal &bull; Unified Workspace</div>
            <h1>Your Employee Workspace</h1>
            <p>Manage saved payment recipients, follow up on project updates, and keep your REKON account up to date from one dashboard.</p>
            <div class="rk-hero-actions">
                <button type="button" id="btnAddRecipientHero" class="rk-hero-btn" style="cursor:pointer;">+ Add a Recipient</button>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Profile.aspx") %>">My Profile</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/ApiExplorer.aspx") %>">API Explorer</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/apiMap.aspx") %>">Site Map API</a>
            </div>
        </div>
    </section>

    <!-- 2. LIVE KPI CARDS (POPULATED FROM SAVED RECIPIENTS) -->
    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Saved Recipients</div>
            <div class="rk-kpi-val" id="kpiTotalRecipients">--</div>
            <div class="rk-kpi-sub">All beneficiaries linked to your account</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Individual &amp; Joint</div>
            <div class="rk-kpi-val" id="kpiPersonalRecipients">--</div>
            <div class="rk-kpi-sub">Someone Else &amp; Joint Account records</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Business Vendors</div>
            <div class="rk-kpi-val" id="kpiBusinessRecipients">--</div>
            <div class="rk-kpi-sub">Contractors, suppliers &amp; partners</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Bank Details Linked</div>
            <div class="rk-kpi-val" id="kpiBankLinked">--</div>
            <div class="rk-kpi-sub">Records with bank &amp; IFSC saved</div>
        </article>
    </section>

    <!-- 3. SAVED RECIPIENTS PANEL -->
    <div id="pageToast" class="page-toast"></div>

    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Saved Recipients <span id="lblRecipientCount" class="rcp-count" style="margin-left:8px;">0 Total</span></h2>
                <p>Add, search, and filter individual, joint, and business beneficiary records.</p>
            </div>
            <div class="emp-toolbar">
                <input type="text" id="recipientSearch" class="emp-search" placeholder="Search name, phone, bank..." />
                <select id="recipientTypeFilter" class="emp-filter">
                    <option value="">All Types</option>
                    <option value="SomeoneElse">Someone Else</option>
                    <option value="JointAccount">Joint Account</option>
                    <option value="Business">Business</option>
                </select>
                <button type="button" id="btnAddRecipient" class="add-recipient-btn">
                    <span class="plus-sign">+</span>
                    <span>Add a recipient</span>
                </button>
            </div>
        </div>

        <div class="rcp-table-wrap">
            <table class="rcp-table">
                <thead>
                    <tr>
                        <th>Type</th>
                        <th>Account Name</th>
                        <th>Contact &amp; Location</th>
                        <th>Bank Details</th>
                        <th>Currency</th>
                        <th>Relation</th>
                        <th>Added On</th>
                    </tr>
                </thead>
                <tbody id="recipientsTableBody">
                    <tr>
                        <td colspan="7" class="rcp-empty">Loading recipients...</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 4. WORKSPACE SHORTCUT TILES (MERGED FROM ORIGINAL DASHBOARD) -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Workspace Modules</h2>
                <p>Quick links to tools connected to your Employee account.</p>
            </div>
        </div>
        <div class="rk-tile-grid">
            <a class="rk-tile" href="<%= ResolveUrl("~/Profile.aspx") %>">
                <h3>My Profile</h3>
                <p>Keep your contact details, billing address, and password up to date.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Cart.aspx") %>">
                <h3>Cart &amp; Checkout</h3>
                <p>Review pending bookings, coupons, and GST invoice summaries.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/ApiExplorer.aspx") %>">
                <h3>API Explorer</h3>
                <p>Inspect project and user REST endpoints and test live responses.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/apiMap.aspx") %>">
                <h3>Users &amp; Map API</h3>
                <p>Browse site locations and coordinate views across REKON projects.</p>
            </a>
        </div>
    </section>

    <!-- 5. ADD RECIPIENT MODAL -->
    <div id="recipientPopup" class="popup-bg">
        <div class="popup-box">
            <div class="popup-head">
                <h3>Add Recipient</h3>
                <button type="button" id="btnClosePopup" class="close-btn">&times;</button>
            </div>

            <div class="popup-body">
                <div id="rcpStatusMsg" class="rcp-status"></div>
                <div class="type-tabs">
                    <button type="button" class="tab-btn active" data-type="SomeoneElse" data-panel="#panelSomeoneElse">&#128100; Someone Else</button>
                    <button type="button" class="tab-btn" data-type="JointAccount" data-panel="#panelJointAccount">&#128101; Joint Account</button>
                    <button type="button" class="tab-btn" data-type="Business" data-panel="#panelBusiness">&#128188; Business</button>
                </div>

                <input type="hidden" id="hdnRecipientType" value="SomeoneElse" />

                <!-- TAB 1: SOMEONE ELSE -->
                <div id="panelSomeoneElse" class="tab-panel active">
                    <div class="form-row">
                        <label class="field-label" for="ddlSeCurrency">Currency</label>
                        <select id="ddlSeCurrency" class="form-select">
                            <option value="INR" data-code="+91">&#127470;&#127475; INR (India)</option>
                            <option value="USD" data-code="+1">&#127482;&#127480; USD (United States)</option>
                            <option value="GBP" data-code="+44">&#127468;&#127463; GBP (United Kingdom)</option>
                            <option value="AED" data-code="+971">&#127462;&#127466; AED (UAE)</option>
                            <option value="CAD" data-code="+1">&#127464;&#127462; CAD (Canada)</option>
                            <option value="AUD" data-code="+61">&#127462;&#127482; AUD (Australia)</option>
                            <option value="PKR" data-code="+92">&#127477;&#127472; PKR (Pakistan)</option>
                        </select>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtSeFirstName">First Name &amp; Middle Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtSeFirstName" class="form-input" maxlength="100" />
                        </div>
                        <div>
                            <label class="field-label" for="txtSeLastName">Last Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtSeLastName" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="txtSePhone">Phone<span class="req-star">*</span></label>
                        <div class="form-row-phone">
                            <select id="ddlSePhoneCode" class="form-select">
                                <option value="+91">+91 (IN)</option>
                                <option value="+1">+1 (US/CA)</option>
                                <option value="+44">+44 (UK)</option>
                                <option value="+971">+971 (AE)</option>
                                <option value="+61">+61 (AU)</option>
                                <option value="+92">+92 (PK)</option>
                            </select>
                            <input type="tel" id="txtSePhone" class="form-input" maxlength="15" />
                        </div>
                    </div>

                    <div class="section-bar">
                        <span>Recipient's address</span>
                        <span class="help-dot" title="Enter the street address of the recipient">?</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtSeAddress">Address<span class="req-star">*</span></label>
                            <input type="text" id="txtSeAddress" class="form-input" placeholder="Enter a location" maxlength="200" />
                        </div>
                        <div>
                            <label class="field-label" for="txtSeCity">City<span class="req-star">*</span></label>
                            <input type="text" id="txtSeCity" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtSeState">State<span class="req-star">*</span></label>
                            <input type="text" id="txtSeState" class="form-input" maxlength="80" />
                        </div>
                        <div>
                            <label class="field-label" for="txtSePostCode">Post Code<span class="req-star">*</span></label>
                            <input type="text" id="txtSePostCode" class="form-input" maxlength="20" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label">Date Of Birth (Optional)</label>
                        <div class="form-row-dob">
                            <input type="text" id="txtSeDobDay" class="form-input" placeholder="DD" maxlength="2" />
                            <select id="ddlSeDobMonth" class="form-select">
                                <option value="">Select Month</option>
                                <option value="01">January</option>
                                <option value="02">February</option>
                                <option value="03">March</option>
                                <option value="04">April</option>
                                <option value="05">May</option>
                                <option value="06">June</option>
                                <option value="07">July</option>
                                <option value="08">August</option>
                                <option value="09">September</option>
                                <option value="10">October</option>
                                <option value="11">November</option>
                                <option value="12">December</option>
                            </select>
                            <input type="text" id="txtSeDobYear" class="form-input" placeholder="YYYY" maxlength="4" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlSeRelation">Relation To Beneficiary<span class="req-star">*</span></label>
                        <select id="ddlSeRelation" class="form-select">
                            <option value="" disabled="disabled" selected="selected">Select Relation</option>
                            <option value="Branch/Representative office">Branch/Representative office</option>
                            <option value="Business Associate/Partner">Business Associate/Partner</option>
                            <option value="Child">Child</option>
                            <option value="Creditor">Creditor</option>
                            <option value="Customer">Customer</option>
                            <option value="Debtor">Debtor</option>
                            <option value="Employee">Employee</option>
                            <option value="Ex-spouse">Ex-spouse</option>
                            <option value="Franchisee/Franchisor">Franchisee/Franchisor</option>
                            <option value="Friend">Friend</option>
                            <option value="Holding company">Holding company</option>
                            <option value="Parent">Parent</option>
                            <option value="Relative">Relative</option>
                            <option value="Self">Self</option>
                            <option value="Sibling">Sibling</option>
                            <option value="Spouse">Spouse</option>
                            <option value="Subsidiary company">Subsidiary company</option>
                            <option value="Supplier">Supplier</option>
                        </select>
                    </div>

                    <div class="section-bar">
                        <span>Recipient bank details</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtSeAccountName">Account Name<span class="req-star">*</span></label>
                            <input type="text" id="txtSeAccountName" class="form-input" placeholder="Account Name" maxlength="120" readonly="readonly" />
                        </div>
                        <div>
                            <label class="field-label" for="txtSeAccountNumber">Account Number<span class="req-star">*</span></label>
                            <input type="text" id="txtSeAccountNumber" class="form-input" placeholder="Account Number" maxlength="34" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlSeBankName">Bank Name</label>
                        <select id="ddlSeBankName" class="form-select">
                            <option value="">SELECT BANK</option>
                            <option value="State Bank of India">State Bank of India</option>
                            <option value="HDFC Bank">HDFC Bank</option>
                            <option value="ICICI Bank">ICICI Bank</option>
                            <option value="Axis Bank">Axis Bank</option>
                            <option value="Punjab National Bank">Punjab National Bank</option>
                            <option value="Kotak Mahindra Bank">Kotak Mahindra Bank</option>
                            <option value="Bank of Baroda">Bank of Baroda</option>
                            <option value="Yes Bank">Yes Bank</option>
                        </select>
                    </div>

                    <div id="seBankExtraRow" class="form-row-2 bank-extra-row">
                        <div>
                            <label class="field-label" for="txtSeIfscCode">IFSC Code<span class="req-star">*</span></label>
                            <input type="text" id="txtSeIfscCode" class="form-input" placeholder="IFSC Code" maxlength="11" style="text-transform:uppercase;" />
                        </div>
                        <div>
                            <label class="field-label" for="txtSeBranchName">Branch Name<span class="req-star">*</span></label>
                            <input type="text" id="txtSeBranchName" class="form-input" placeholder="Branch Name" maxlength="120" />
                        </div>
                    </div>
                </div>

                <!-- TAB 2: JOINT ACCOUNT -->
                <div id="panelJointAccount" class="tab-panel">
                    <div class="form-row">
                        <label class="field-label" for="ddlJaCurrency">Currency</label>
                        <select id="ddlJaCurrency" class="form-select">
                            <option value="INR" data-code="+91">&#127470;&#127475; INR (India)</option>
                            <option value="USD" data-code="+1">&#127482;&#127480; USD (United States)</option>
                            <option value="GBP" data-code="+44">&#127468;&#127463; GBP (United Kingdom)</option>
                            <option value="AED" data-code="+971">&#127462;&#127466; AED (UAE)</option>
                            <option value="CAD" data-code="+1">&#127464;&#127462; CAD (Canada)</option>
                            <option value="AUD" data-code="+61">&#127462;&#127482; AUD (Australia)</option>
                            <option value="PKR" data-code="+92">&#127477;&#127472; PKR (Pakistan)</option>
                        </select>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtJaFirstName">First Name &amp; Middle Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtJaFirstName" class="form-input" maxlength="100" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaLastName">Last Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtJaLastName" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtJaJointFirstName">First Name &amp; Middle Name of the joint account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtJaJointFirstName" class="form-input" maxlength="100" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaJointLastName">Last Name of the joint account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtJaJointLastName" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="txtJaPhone">Phone<span class="req-star">*</span></label>
                        <div class="form-row-phone">
                            <select id="ddlJaPhoneCode" class="form-select">
                                <option value="+91">+91 (IN)</option>
                                <option value="+1">+1 (US/CA)</option>
                                <option value="+44">+44 (UK)</option>
                                <option value="+971">+971 (AE)</option>
                                <option value="+61">+61 (AU)</option>
                                <option value="+92">+92 (PK)</option>
                            </select>
                            <input type="tel" id="txtJaPhone" class="form-input" maxlength="15" />
                        </div>
                    </div>

                    <div class="section-bar">
                        <span>Recipient's address</span>
                        <span class="help-dot" title="Enter the street address of the joint account recipient">?</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtJaAddress">Address<span class="req-star">*</span></label>
                            <input type="text" id="txtJaAddress" class="form-input" placeholder="Enter a location" maxlength="200" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaCity">City<span class="req-star">*</span></label>
                            <input type="text" id="txtJaCity" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtJaState">State<span class="req-star">*</span></label>
                            <input type="text" id="txtJaState" class="form-input" maxlength="80" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaPostCode">Post Code<span class="req-star">*</span></label>
                            <input type="text" id="txtJaPostCode" class="form-input" maxlength="20" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label">Date Of Birth (Optional)</label>
                        <div class="form-row-dob">
                            <input type="text" id="txtJaDobDay" class="form-input" placeholder="DD" maxlength="2" />
                            <select id="ddlJaDobMonth" class="form-select">
                                <option value="">Select Month</option>
                                <option value="01">January</option>
                                <option value="02">February</option>
                                <option value="03">March</option>
                                <option value="04">April</option>
                                <option value="05">May</option>
                                <option value="06">June</option>
                                <option value="07">July</option>
                                <option value="08">August</option>
                                <option value="09">September</option>
                                <option value="10">October</option>
                                <option value="11">November</option>
                                <option value="12">December</option>
                            </select>
                            <input type="text" id="txtJaDobYear" class="form-input" placeholder="YYYY" maxlength="4" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlJaRelation">Relation To Beneficiary<span class="req-star">*</span></label>
                        <select id="ddlJaRelation" class="form-select">
                            <option value="" disabled="disabled" selected="selected">Select Relation</option>
                            <option value="Branch/Representative office">Branch/Representative office</option>
                            <option value="Business Associate/Partner">Business Associate/Partner</option>
                            <option value="Child">Child</option>
                            <option value="Creditor">Creditor</option>
                            <option value="Customer">Customer</option>
                            <option value="Debtor">Debtor</option>
                            <option value="Employee">Employee</option>
                            <option value="Ex-spouse">Ex-spouse</option>
                            <option value="Franchisee/Franchisor">Franchisee/Franchisor</option>
                            <option value="Friend">Friend</option>
                            <option value="Holding company">Holding company</option>
                            <option value="Parent">Parent</option>
                            <option value="Relative">Relative</option>
                            <option value="Self">Self</option>
                            <option value="Sibling">Sibling</option>
                            <option value="Spouse">Spouse</option>
                            <option value="Subsidiary company">Subsidiary company</option>
                            <option value="Supplier">Supplier</option>
                        </select>
                    </div>

                    <div class="section-bar">
                        <span>Recipient bank details</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtJaAccountName">Account Name<span class="req-star">*</span></label>
                            <input type="text" id="txtJaAccountName" class="form-input" placeholder="Account Name" maxlength="120" readonly="readonly" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaAccountNumber">Account Number<span class="req-star">*</span></label>
                            <input type="text" id="txtJaAccountNumber" class="form-input" placeholder="Account Number" maxlength="34" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlJaBankName">Bank Name</label>
                        <select id="ddlJaBankName" class="form-select">
                            <option value="">SELECT BANK</option>
                            <option value="State Bank of India">State Bank of India</option>
                            <option value="HDFC Bank">HDFC Bank</option>
                            <option value="ICICI Bank">ICICI Bank</option>
                            <option value="Axis Bank">Axis Bank</option>
                            <option value="Punjab National Bank">Punjab National Bank</option>
                            <option value="Kotak Mahindra Bank">Kotak Mahindra Bank</option>
                            <option value="Bank of Baroda">Bank of Baroda</option>
                            <option value="Yes Bank">Yes Bank</option>
                        </select>
                    </div>

                    <div id="jaBankExtraRow" class="form-row-2 bank-extra-row">
                        <div>
                            <label class="field-label" for="txtJaIfscCode">IFSC Code<span class="req-star">*</span></label>
                            <input type="text" id="txtJaIfscCode" class="form-input" placeholder="IFSC Code" maxlength="11" style="text-transform:uppercase;" />
                        </div>
                        <div>
                            <label class="field-label" for="txtJaBranchName">Branch Name<span class="req-star">*</span></label>
                            <input type="text" id="txtJaBranchName" class="form-input" placeholder="Branch Name" maxlength="120" />
                        </div>
                    </div>
                </div>

                <!-- TAB 3: BUSINESS -->
                <div id="panelBusiness" class="tab-panel">
                    <div class="form-row">
                        <label class="field-label" for="ddlBizCurrency">Currency</label>
                        <select id="ddlBizCurrency" class="form-select">
                            <option value="INR" data-code="+91">&#127470;&#127475; INR (India)</option>
                            <option value="USD" data-code="+1">&#127482;&#127480; USD (United States)</option>
                            <option value="GBP" data-code="+44">&#127468;&#127463; GBP (United Kingdom)</option>
                            <option value="AED" data-code="+971">&#127462;&#127466; AED (UAE)</option>
                            <option value="CAD" data-code="+1">&#127464;&#127462; CAD (Canada)</option>
                            <option value="AUD" data-code="+61">&#127462;&#127482; AUD (Australia)</option>
                            <option value="PKR" data-code="+92">&#127477;&#127472; PKR (Pakistan)</option>
                        </select>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtBizFirstName">First Name &amp; Middle Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtBizFirstName" class="form-input" maxlength="100" />
                        </div>
                        <div>
                            <label class="field-label" for="txtBizLastName">Last Name of the account holder<span class="req-star">*</span></label>
                            <input type="text" id="txtBizLastName" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="txtBizPhone">Phone<span class="req-star">*</span></label>
                        <div class="form-row-phone">
                            <select id="ddlBizPhoneCode" class="form-select">
                                <option value="+91">+91 (IN)</option>
                                <option value="+1">+1 (US/CA)</option>
                                <option value="+44">+44 (UK)</option>
                                <option value="+971">+971 (AE)</option>
                                <option value="+61">+61 (AU)</option>
                                <option value="+92">+92 (PK)</option>
                            </select>
                            <input type="tel" id="txtBizPhone" class="form-input" maxlength="15" />
                        </div>
                    </div>

                    <div class="section-bar">
                        <span>Recipient's address</span>
                        <span class="help-dot" title="Enter the registered street address of the business or recipient">?</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtBizAddress">Address<span class="req-star">*</span></label>
                            <input type="text" id="txtBizAddress" class="form-input" placeholder="Enter a location" maxlength="200" />
                        </div>
                        <div>
                            <label class="field-label" for="txtBizCity">City<span class="req-star">*</span></label>
                            <input type="text" id="txtBizCity" class="form-input" maxlength="80" />
                        </div>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtBizState">State<span class="req-star">*</span></label>
                            <input type="text" id="txtBizState" class="form-input" maxlength="80" />
                        </div>
                        <div>
                            <label class="field-label" for="txtBizPostCode">Post Code<span class="req-star">*</span></label>
                            <input type="text" id="txtBizPostCode" class="form-input" maxlength="20" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label">Date Of Birth (Optional)</label>
                        <div class="form-row-dob">
                            <input type="text" id="txtBizDobDay" class="form-input" placeholder="DD" maxlength="2" />
                            <select id="ddlBizDobMonth" class="form-select">
                                <option value="">Select Month</option>
                                <option value="01">January</option>
                                <option value="02">February</option>
                                <option value="03">March</option>
                                <option value="04">April</option>
                                <option value="05">May</option>
                                <option value="06">June</option>
                                <option value="07">July</option>
                                <option value="08">August</option>
                                <option value="09">September</option>
                                <option value="10">October</option>
                                <option value="11">November</option>
                                <option value="12">December</option>
                            </select>
                            <input type="text" id="txtBizDobYear" class="form-input" placeholder="YYYY" maxlength="4" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="txtBizName">Business Name<span class="req-star">*</span></label>
                        <input type="text" id="txtBizName" class="form-input" maxlength="150" />
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlBizOwnersCount">No of owners<span class="req-star">*</span></label>
                        <select id="ddlBizOwnersCount" class="form-select">
                            <option value="1">1</option>
                            <option value="2">2</option>
                            <option value="3">3</option>
                            <option value="4">4</option>
                            <option value="5">5</option>
                        </select>
                    </div>

                    <div id="bizOwnersContainer"></div>

                    <div class="form-row">
                        <label class="field-label" for="ddlBizRelation">Relation To Beneficiary<span class="req-star">*</span></label>
                        <select id="ddlBizRelation" class="form-select">
                            <option value="" disabled="disabled" selected="selected">Select Relation</option>
                            <option value="Supplier">Supplier</option>
                            <option value="Contractor">Contractor</option>
                            <option value="Vendor">Vendor</option>
                            <option value="Business Partner">Business Partner</option>
                            <option value="Client">Client</option>
                            <option value="Consultant">Consultant</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>

                    <div class="section-bar">
                        <span>Recipient bank details</span>
                    </div>

                    <div class="form-row-2">
                        <div>
                            <label class="field-label" for="txtBizAccountName">Account Name<span class="req-star">*</span></label>
                            <input type="text" id="txtBizAccountName" class="form-input" placeholder="Account Name" maxlength="120" readonly="readonly" />
                        </div>
                        <div>
                            <label class="field-label" for="txtBizAccountNumber">Account Number<span class="req-star">*</span></label>
                            <input type="text" id="txtBizAccountNumber" class="form-input" placeholder="Account Number" maxlength="34" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label class="field-label" for="ddlBizBankName">Bank Name</label>
                        <select id="ddlBizBankName" class="form-select">
                            <option value="">SELECT BANK</option>
                            <option value="State Bank of India">State Bank of India</option>
                            <option value="HDFC Bank">HDFC Bank</option>
                            <option value="ICICI Bank">ICICI Bank</option>
                            <option value="Axis Bank">Axis Bank</option>
                            <option value="Punjab National Bank">Punjab National Bank</option>
                            <option value="Kotak Mahindra Bank">Kotak Mahindra Bank</option>
                            <option value="Bank of Baroda">Bank of Baroda</option>
                            <option value="Yes Bank">Yes Bank</option>
                        </select>
                    </div>

                    <div id="bizBankExtraRow" class="form-row-2 bank-extra-row">
                        <div>
                            <label class="field-label" for="txtBizIfscCode">IFSC Code<span class="req-star">*</span></label>
                            <input type="text" id="txtBizIfscCode" class="form-input" placeholder="IFSC Code" maxlength="11" style="text-transform:uppercase;" />
                        </div>
                        <div>
                            <label class="field-label" for="txtBizBranchName">Branch Name<span class="req-star">*</span></label>
                            <input type="text" id="txtBizBranchName" class="form-input" placeholder="Branch Name" maxlength="120" />
                        </div>
                    </div>
                </div>
            </div>

            <div class="popup-foot">
                <button type="button" id="btnConfirmRecipient" class="confirm-btn">Confirm</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        $(document).ready(function () {
            var getRecipientsUrl = "<%= ResolveUrl("~/Employee/Dashboard.aspx/GetRecipients") %>";
            var saveRecipientUrl = "<%= ResolveUrl("~/Employee/Dashboard.aspx/SaveRecipient") %>";

            var allRecipients = [];
            var toastTimer = null;

            var rxName = /^[A-Za-z][A-Za-z\s'.-]{0,99}$/;
            var rxPlace = /^[A-Za-z][A-Za-z\s.-]{1,79}$/;
            var rxPhoneCode = /^\+[0-9]{1,4}$/;
            var rxPhone = /^[0-9]{7,15}$/;
            var rxAddress = /^[A-Za-z0-9\s,./#()-]{5,200}$/;
            var rxPostCode = /^[A-Za-z0-9\s-]{3,20}$/;
            var rxDobDay = /^(0?[1-9]|[12][0-9]|3[01])$/;
            var rxDobMonth = /^(0[1-9]|1[0-2])$/;
            var rxDobYear = /^(19|20)[0-9]{2}$/;
            var rxBizName = /^[A-Za-z0-9][A-Za-z0-9\s&.,'()/-]{1,149}$/;
            var rxAccountNo = /^[A-Za-z0-9]{6,34}$/;
            var rxIfsc = /^[A-Z]{4}0[A-Z0-9]{6}$/;
            var rxBranch = /^[A-Za-z0-9][A-Za-z0-9\s,.'()-]{1,119}$/;

            var nameFields = "#txtSeFirstName, #txtSeLastName, #txtJaFirstName, #txtJaLastName, #txtJaJointFirstName, #txtJaJointLastName, #txtBizFirstName, #txtBizLastName, .biz-owner-input";
            var placeFields = "#txtSeCity, #txtSeState, #txtJaCity, #txtJaState, #txtBizCity, #txtBizState";
            var digitFields = "#txtSePhone, #txtJaPhone, #txtBizPhone, #txtSeDobDay, #txtSeDobYear, #txtJaDobDay, #txtJaDobYear, #txtBizDobDay, #txtBizDobYear";
            var ifscFields = "#txtSeIfscCode, #txtJaIfscCode, #txtBizIfscCode";

            function getPrefix(type) {
                if (type === "JointAccount") return "Ja";
                if (type === "Business") return "Biz";
                return "Se";
            }

            function formatTypeLabel(type) {
                if (type === "JointAccount") return "Joint Account";
                if (type === "Business") return "Business";
                return "Someone Else";
            }

            function escapeHtml(str) {
                return $("<div/>").text(str || "").html();
            }

            function joinName(first, last) {
                return $.trim((first || "") + " " + (last || "")).replace(/\s+/g, " ");
            }

            function showPageToast(type, msg) {
                var toast = $("#pageToast");
                if (toastTimer) clearTimeout(toastTimer);
                toast.removeClass("success error").addClass(type).text(msg);
                toastTimer = setTimeout(function() {
                    toast.removeClass("success error").text("");
                }, 4000);
            }

            function clearAllErrors() {
                $("#recipientPopup .input-error").removeClass("input-error");
                $("#recipientPopup .err-msg").remove();
                $("#rcpStatusMsg").removeClass("error success").text("");
            }

            function clearFieldError(el) {
                var holder = el.closest(".form-row-phone, .form-row-dob").length ? el.closest(".form-row") : el.parent();
                holder.find(".input-error").removeClass("input-error");
                holder.find(".err-msg").remove();
            }

            function showFieldError(el, msg) {
                if (!el || !el.length) return;
                el.addClass("input-error");
                var holder = el.closest(".form-row-phone, .form-row-dob").length ? el.closest(".form-row") : el.parent();
                if (!holder.find(".err-msg").length) {
                    holder.append($('<span class="err-msg"></span>').text(msg));
                }
            }

            function showStatus(type, msg) {
                $("#rcpStatusMsg").removeClass("error success").addClass(type).text(msg);
                $(".popup-body").animate({ scrollTop: 0 }, 200);
            }

            function openPopup() {
                switchTab($(".tab-btn").first());
                $("#recipientPopup").addClass("open");
                $("body").addClass("no-scroll");
            }

            function switchTab(btn) {
                clearAllErrors();
                $(".tab-btn").removeClass("active");
                btn.addClass("active");
                $(".tab-panel").removeClass("active");
                $(btn.data("panel")).addClass("active");
                $("#hdnRecipientType").val(btn.data("type"));
            }

            function closePopup() {
                clearAllErrors();
                $("#recipientPopup").removeClass("open");
                $("body").removeClass("no-scroll");
            }

            function resetForms() {
                $("#recipientPopup input[type='text'], #recipientPopup input[type='tel']").val("");
                $("#ddlSeCurrency, #ddlJaCurrency, #ddlBizCurrency").val("INR");
                $("#ddlSePhoneCode, #ddlJaPhoneCode, #ddlBizPhoneCode").val("+91");
                $("#ddlSeDobMonth, #ddlJaDobMonth, #ddlBizDobMonth").val("");
                $("#ddlSeBankName, #ddlJaBankName, #ddlBizBankName").val("");
                $("#ddlSeRelation, #ddlJaRelation, #ddlBizRelation").prop("selectedIndex", 0);
                $("#seBankExtraRow, #jaBankExtraRow, #bizBankExtraRow").removeClass("show");
                $("#ddlBizOwnersCount").val("1");
                renderOwnerInputs(1);
                clearAllErrors();
            }

            function syncAccountNames() {
                $("#txtSeAccountName").val(joinName($("#txtSeFirstName").val(), $("#txtSeLastName").val()));
                $("#txtBizAccountName").val(joinName($("#txtBizFirstName").val(), $("#txtBizLastName").val()));

                var primary = joinName($("#txtJaFirstName").val(), $("#txtJaLastName").val());
                var joint = joinName($("#txtJaJointFirstName").val(), $("#txtJaJointLastName").val());
                $("#txtJaAccountName").val(primary && joint ? primary + " & " + joint : (primary || joint));
            }

            function renderOwnerInputs(count) {
                var ordinals = ["First", "Second", "Third", "Fourth", "Fifth"];
                var saved = [];

                for (var j = 1; j <= 5; j++) {
                    var existing = $("#txtBizOwner" + j);
                    if (existing.length) saved[j] = existing.val();
                }

                var container = $("#bizOwnersContainer");
                container.empty();

                for (var i = 1; i <= count; i++) {
                    var labelText = count === 1 ? "Owner Name" : ordinals[i - 1] + " Owner Name";
                    var row = $('<div class="form-row"></div>');
                    var label = $('<label class="field-label"></label>')
                        .attr("for", "txtBizOwner" + i)
                        .html(labelText + '<span class="req-star">*</span>');
                    var input = $('<input type="text" class="form-input biz-owner-input" maxlength="100" />')
                        .attr("id", "txtBizOwner" + i)
                        .attr("placeholder", "Enter " + labelText.toLowerCase());

                    if (saved[i]) input.val(saved[i]);

                    row.append(label).append(input);
                    container.append(row);
                }
            }

            function isRealDate(dayStr, monthStr, yearStr) {
                var d = parseInt(dayStr, 10);
                var m = parseInt(monthStr, 10);
                var y = parseInt(yearStr, 10);
                var dt = new Date(y, m - 1, d);
                return dt.getFullYear() === y && dt.getMonth() === m - 1 && dt.getDate() === d && dt <= new Date();
            }

            function collectPayload() {
                var type = $("#hdnRecipientType").val();
                var p = getPrefix(type);

                var payload = {
                    RecipientType: type,
                    Currency: $("#ddl" + p + "Currency").val() || "",
                    FirstName: $.trim($("#txt" + p + "FirstName").val() || ""),
                    LastName: $.trim($("#txt" + p + "LastName").val() || ""),
                    JointFirstName: type === "JointAccount" ? $.trim($("#txtJaJointFirstName").val() || "") : "",
                    JointLastName: type === "JointAccount" ? $.trim($("#txtJaJointLastName").val() || "") : "",
                    PhoneCode: $("#ddl" + p + "PhoneCode").val() || "",
                    Phone: $.trim($("#txt" + p + "Phone").val() || ""),
                    Address: $.trim($("#txt" + p + "Address").val() || ""),
                    City: $.trim($("#txt" + p + "City").val() || ""),
                    State: $.trim($("#txt" + p + "State").val() || ""),
                    PostCode: $.trim($("#txt" + p + "PostCode").val() || ""),
                    DobDay: $.trim($("#txt" + p + "DobDay").val() || ""),
                    DobMonth: $("#ddl" + p + "DobMonth").val() || "",
                    DobYear: $.trim($("#txt" + p + "DobYear").val() || ""),
                    BusinessName: type === "Business" ? $.trim($("#txtBizName").val() || "") : "",
                    OwnersCount: type === "Business" ? (parseInt($("#ddlBizOwnersCount").val(), 10) || 1) : 0,
                    OwnerNames: [],
                    Relation: $("#ddl" + p + "Relation").val() || "",
                    AccountName: $.trim($("#txt" + p + "AccountName").val() || ""),
                    AccountNumber: $.trim($("#txt" + p + "AccountNumber").val() || ""),
                    BankName: $("#ddl" + p + "BankName").val() || "",
                    IfscCode: $.trim($("#txt" + p + "IfscCode").val() || "").toUpperCase(),
                    BranchName: $.trim($("#txt" + p + "BranchName").val() || "")
                };

                if (type === "Business") {
                    for (var i = 1; i <= payload.OwnersCount; i++) {
                        payload.OwnerNames.push($.trim($("#txtBizOwner" + i).val() || ""));
                    }
                }

                return payload;
            }

            function getFieldElement(type, key) {
                var p = getPrefix(type);
                var map = {
                    Currency: "#ddl" + p + "Currency",
                    FirstName: "#txt" + p + "FirstName",
                    LastName: "#txt" + p + "LastName",
                    JointFirstName: "#txtJaJointFirstName",
                    JointLastName: "#txtJaJointLastName",
                    Phone: "#txt" + p + "Phone",
                    Address: "#txt" + p + "Address",
                    City: "#txt" + p + "City",
                    State: "#txt" + p + "State",
                    PostCode: "#txt" + p + "PostCode",
                    Dob: "#txt" + p + "DobDay",
                    BusinessName: "#txtBizName",
                    OwnersCount: "#ddlBizOwnersCount",
                    Relation: "#ddl" + p + "Relation",
                    AccountName: "#txt" + p + "AccountName",
                    AccountNumber: "#txt" + p + "AccountNumber",
                    BankName: "#ddl" + p + "BankName",
                    IfscCode: "#txt" + p + "IfscCode",
                    BranchName: "#txt" + p + "BranchName"
                };

                if (key.indexOf("Owner") === 0) return $("#txtBiz" + key);
                return map[key] ? $(map[key]) : $();
            }

            function validateClient(data) {
                var errors = {};

                if (!rxName.test(data.FirstName))
                    errors.FirstName = "Enter a valid first & middle name (letters only, no numbers).";

                if (!rxName.test(data.LastName))
                    errors.LastName = "Enter a valid last name (letters only, no numbers).";

                if (data.RecipientType === "JointAccount") {
                    if (!rxName.test(data.JointFirstName))
                        errors.JointFirstName = "Enter a valid joint holder first & middle name (no numbers).";

                    if (!rxName.test(data.JointLastName))
                        errors.JointLastName = "Enter a valid joint holder last name (no numbers).";
                }

                if (!rxPhoneCode.test(data.PhoneCode) || !rxPhone.test(data.Phone))
                    errors.Phone = "Enter a valid phone number (7 to 15 digits).";

                if (!rxAddress.test(data.Address))
                    errors.Address = "Enter a valid address (5 to 200 characters).";

                if (!rxPlace.test(data.City))
                    errors.City = "Enter a valid city name (letters only, no numbers).";

                if (!rxPlace.test(data.State))
                    errors.State = "Enter a valid state name (letters only, no numbers).";

                if (!rxPostCode.test(data.PostCode))
                    errors.PostCode = "Enter a valid post code (3 to 20 characters).";

                if (data.DobDay || data.DobMonth || data.DobYear) {
                    if (!rxDobDay.test(data.DobDay) || !rxDobMonth.test(data.DobMonth) || !rxDobYear.test(data.DobYear) || !isRealDate(data.DobDay, data.DobMonth, data.DobYear)) {
                        errors.Dob = "Enter a valid Date of Birth (DD, Month, YYYY) or leave blank.";
                    }
                }

                if (data.RecipientType === "Business") {
                    if (!rxBizName.test(data.BusinessName))
                        errors.BusinessName = "Enter a valid business name (2 to 150 characters).";

                    for (var i = 0; i < data.OwnersCount; i++) {
                        if (!rxName.test(data.OwnerNames[i] || ""))
                            errors["Owner" + (i + 1)] = "Enter a valid owner name (letters only, no numbers).";
                    }
                }

                if (!data.Relation)
                    errors.Relation = "Please select a relation to beneficiary.";

                if (!data.AccountName)
                    errors.AccountName = "Account name is required.";

                if (!rxAccountNo.test(data.AccountNumber))
                    errors.AccountNumber = "Enter a valid account number (6 to 34 letters/digits).";

                if (data.BankName) {
                    if (!rxIfsc.test(data.IfscCode))
                        errors.IfscCode = "Enter a valid 11-character IFSC code (e.g. SBIN0001234).";

                    if (!rxBranch.test(data.BranchName))
                        errors.BranchName = "Enter a valid branch name (2 to 120 characters).";
                }

                return errors;
            }

            function applyErrors(type, errors) {
                var firstErrEl = null;

                $.each(errors, function(key, msg) {
                    var el = getFieldElement(type, key);
                    showFieldError(el, msg);
                    if (!firstErrEl && el.length) firstErrEl = el;
                });

                if (firstErrEl) {
                    var body = $(".popup-body");
                    body.animate({ scrollTop: body.scrollTop() + (firstErrEl.offset().top - body.offset().top) - 80 }, 200);
                    firstErrEl.focus();
                }
            }

            function updateKpis(rows) {
                var total = rows.length;
                var personal = 0;
                var business = 0;
                var bankLinked = 0;

                $.each(rows, function(_, r) {
                    if (r.RecipientType === "Business") business++;
                    else personal++;
                    if (r.BankName) bankLinked++;
                });

                $("#kpiTotalRecipients").text(total);
                $("#kpiPersonalRecipients").text(personal);
                $("#kpiBusinessRecipients").text(business);
                $("#kpiBankLinked").text(bankLinked);
            }

            function renderRecipientsTable() {
                var query = ($("#recipientSearch").val() || "").toLowerCase().trim();
                var typeFilter = $("#recipientTypeFilter").val() || "";
                var tbody = $("#recipientsTableBody");

                var filtered = $.grep(allRecipients, function(r) {
                    if (typeFilter && r.RecipientType !== typeFilter) return false;
                    if (!query) return true;
                    var haystack = [
                        r.AccountName, r.BusinessName, r.OwnerNames,
                        r.Phone, r.CityState, r.AccountNumber,
                        r.BankName, r.IfscCode, r.Relation, r.Currency
                    ].join(" ").toLowerCase();
                    return haystack.indexOf(query) > -1;
                });

                var countLabel = (query || typeFilter)
                    ? filtered.length + " of " + allRecipients.length
                    : allRecipients.length + " Total";
                $("#lblRecipientCount").text(countLabel);

                if (!allRecipients.length) {
                    tbody.html('<tr><td colspan="7" class="rcp-empty">No recipients added yet. Click <strong>+ Add a recipient</strong> to create one.</td></tr>');
                    return;
                }

                if (!filtered.length) {
                    tbody.html('<tr><td colspan="7" class="rcp-empty">No recipients match your search or filter.</td></tr>');
                    return;
                }

                var html = "";
                $.each(filtered, function(_, r) {
                    var badgeClass = "rcp-badge type-" + (r.RecipientType || "").toLowerCase();
                    var extraInfo = "";
                    if (r.BusinessName) {
                        extraInfo += '<span class="rcp-sub">Business: ' + escapeHtml(r.BusinessName) + '</span>';
                    }
                    if (r.OwnerNames) {
                        extraInfo += '<span class="rcp-sub">Owners: ' + escapeHtml(r.OwnerNames) + '</span>';
                    }

                    var bankInfo = '<strong>' + escapeHtml(r.AccountNumber) + '</strong>';
                    if (r.BankName) {
                        bankInfo += '<span class="rcp-sub">' + escapeHtml(r.BankName) + ' (' + escapeHtml(r.IfscCode) + ') - ' + escapeHtml(r.BranchName) + '</span>';
                    }

                    html += '<tr>' +
                        '<td><span class="' + escapeHtml(badgeClass) + '">' + escapeHtml(formatTypeLabel(r.RecipientType)) + '</span></td>' +
                        '<td><strong>' + escapeHtml(r.AccountName) + '</strong>' + extraInfo + '</td>' +
                        '<td>' + escapeHtml(r.Phone) + '<span class="rcp-sub">' + escapeHtml(r.CityState) + '</span></td>' +
                        '<td>' + bankInfo + '</td>' +
                        '<td>' + escapeHtml(r.Currency) + '</td>' +
                        '<td>' + escapeHtml(r.Relation) + '</td>' +
                        '<td>' + escapeHtml(r.CreatedAt) + '</td>' +
                        '</tr>';
                });

                tbody.html(html);
            }

            function loadRecipients() {
                $.ajax({
                    type: "POST",
                    url: getRecipientsUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: "{}",
                    success: function(res) {
                        var result = res && res.d ? res.d : null;
                        var tbody = $("#recipientsTableBody");

                        if (!result || !result.Success) {
                            allRecipients = [];
                            updateKpis(allRecipients);
                            tbody.html('<tr><td colspan="7" class="rcp-empty">' + escapeHtml(result ? result.Message : "Unable to load recipients.") + '</td></tr>');
                            return;
                        }

                        allRecipients = result.Recipients || [];
                        updateKpis(allRecipients);
                        renderRecipientsTable();
                    },
                    error: function() {
                        $("#recipientsTableBody").html('<tr><td colspan="7" class="rcp-empty">Error loading recipients.</td></tr>');
                    }
                });
            }

            renderOwnerInputs(parseInt($("#ddlBizOwnersCount").val(), 10) || 1);
            loadRecipients();

            $("#recipientSearch").on("keyup", renderRecipientsTable);
            $("#recipientSearch").on("keydown", function(e) { if (e.key === "Enter") e.preventDefault(); });
            $("#recipientTypeFilter").on("change", renderRecipientsTable);

            $("#ddlBizOwnersCount").on("change", function() {
                renderOwnerInputs(parseInt($(this).val(), 10) || 1);
            });

            $("#btnAddRecipient, #btnAddRecipientHero").on("click", function(e) {
                e.preventDefault();
                openPopup();
            });

            $("#btnClosePopup").on("click", function(e) {
                e.preventDefault();
                closePopup();
            });

            $(".tab-btn").on("click", function(e) {
                e.preventDefault();
                switchTab($(this));
            });

            $("#recipientPopup").on("input", nameFields, function() {
                var cleaned = $(this).val().replace(/[^A-Za-z\s'.-]/g, "");
                if ($(this).val() !== cleaned) $(this).val(cleaned);
                syncAccountNames();
                clearFieldError($(this));
            });

            $("#recipientPopup").on("input", placeFields, function() {
                var cleaned = $(this).val().replace(/[^A-Za-z\s.-]/g, "");
                if ($(this).val() !== cleaned) $(this).val(cleaned);
                clearFieldError($(this));
            });

            $("#recipientPopup").on("input", digitFields, function() {
                var cleaned = $(this).val().replace(/[^0-9]/g, "");
                if ($(this).val() !== cleaned) $(this).val(cleaned);
                clearFieldError($(this));
            });

            $("#recipientPopup").on("input", ifscFields, function() {
                var cleaned = $(this).val().replace(/[^A-Za-z0-9]/g, "").toUpperCase();
                if ($(this).val() !== cleaned) $(this).val(cleaned);
                clearFieldError($(this));
            });

            $("#recipientPopup").on("input change", "input, select", function() {
                clearFieldError($(this));
            });

            $("#ddlSeCurrency").on("change", function() {
                var dialCode = $(this).find(":selected").data("code");
                if (dialCode) $("#ddlSePhoneCode").val(dialCode);
            });

            $("#ddlJaCurrency").on("change", function() {
                var dialCode = $(this).find(":selected").data("code");
                if (dialCode) $("#ddlJaPhoneCode").val(dialCode);
            });

            $("#ddlBizCurrency").on("change", function() {
                var dialCode = $(this).find(":selected").data("code");
                if (dialCode) $("#ddlBizPhoneCode").val(dialCode);
            });

            $("#ddlSeBankName").on("change", function() {
                if ($(this).val() !== "") {
                    $("#seBankExtraRow").addClass("show");
                } else {
                    $("#seBankExtraRow").removeClass("show");
                    $("#txtSeIfscCode, #txtSeBranchName").val("");
                    clearFieldError($("#txtSeIfscCode"));
                    clearFieldError($("#txtSeBranchName"));
                }
            });

            $("#ddlJaBankName").on("change", function() {
                if ($(this).val() !== "") {
                    $("#jaBankExtraRow").addClass("show");
                } else {
                    $("#jaBankExtraRow").removeClass("show");
                    $("#txtJaIfscCode, #txtJaBranchName").val("");
                    clearFieldError($("#txtJaIfscCode"));
                    clearFieldError($("#txtJaBranchName"));
                }
            });

            $("#ddlBizBankName").on("change", function() {
                if ($(this).val() !== "") {
                    $("#bizBankExtraRow").addClass("show");
                } else {
                    $("#bizBankExtraRow").removeClass("show");
                    $("#txtBizIfscCode, #txtBizBranchName").val("");
                    clearFieldError($("#txtBizIfscCode"));
                    clearFieldError($("#txtBizBranchName"));
                }
            });

            $("#btnConfirmRecipient").on("click", function(e) {
                e.preventDefault();
                clearAllErrors();
                syncAccountNames();

                var payload = collectPayload();
                var clientErrors = validateClient(payload);

                if (Object.keys(clientErrors).length > 0) {
                    showStatus("error", "Please fix the highlighted fields before continuing.");
                    applyErrors(payload.RecipientType, clientErrors);
                    return;
                }

                var btn = $(this);
                btn.prop("disabled", true).text("Saving...");

                $.ajax({
                    type: "POST",
                    url: saveRecipientUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ data: payload }),
                    success: function(res) {
                        var result = res && res.d ? res.d : null;
                        if (!result) {
                            showStatus("error", "Unexpected server response.");
                            return;
                        }

                        if (!result.Success) {
                            showStatus("error", result.Message || "Validation failed on server.");
                            if (result.FieldErrors) applyErrors(payload.RecipientType, result.FieldErrors);
                            return;
                        }

                        resetForms();
                        closePopup();
                        showPageToast("success", result.Message || "Recipient saved successfully.");
                        loadRecipients();
                    },
                    error: function(xhr) {
                        var errMsg = "Server error (" + xhr.status + ") while saving recipient.";
                        if (xhr.responseJSON && xhr.responseJSON.Message) {
                            errMsg = xhr.responseJSON.Message;
                        }
                        showStatus("error", errMsg);
                    },
                    complete: function() {
                        btn.prop("disabled", false).text("Confirm");
                    }
                });
            });

            $("#recipientPopup").on("keydown", "input", function(e) {
                if (e.key === "Enter") e.preventDefault();
            });

            $(document).on("keydown", function(e) {
                if (e.key === "Escape" && $("#recipientPopup").hasClass("open")) closePopup();
            });
        });
    </script>
</asp:Content>