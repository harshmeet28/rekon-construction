<%@ Page Title="Contact" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Contact.aspx.cs" Inherits="MyApplication01.Contact" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ct-hero-bg {
            background:
                linear-gradient(115deg, rgba(3, 47, 53, 0.96) 0%, rgba(7, 91, 85, 0.88) 100%),
                url('https://images.unsplash.com/photo-1541888946425-d81bb19240f5?auto=format&fit=crop&w=1800&q=85') center/cover no-repeat;
        }
        .ct-layout {
            display: grid;
            grid-template-columns: 1.3fr 0.9fr;
            gap: 28px;
            align-items: start;
            margin-bottom: 52px;
        }
        .ct-form-card {
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 16px;
            padding: 36px;
            box-shadow: var(--rp-shadow);
        }
        .ct-form-card h2 { font-size: 24px; font-weight: 800; color: var(--rp-deep); margin-bottom: 6px; }
        .ct-form-sub { color: var(--rp-muted); font-size: 14px; margin-bottom: 24px; }
        .ct-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; }
        .ct-field { display: flex; flex-direction: column; gap: 7px; }
        .ct-field.full { grid-column: 1 / -1; }
        .ct-field label { font-size: 13px; font-weight: 700; color: var(--rp-text); }
        .ct-input {
            width: 100%;
            padding: 11px 13px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 14px;
            font-family: inherit;
            color: var(--rp-deep);
            background: #ffffff;
            outline: none;
            transition: border-color 0.18s ease, box-shadow 0.18s ease;
        }
        .ct-input:focus { border-color: var(--rp-emerald); box-shadow: 0 0 0 3px rgba(16, 185, 149, 0.14); }
        .ct-textarea { min-height: 125px; resize: vertical; }
        .ct-alert {
            padding: 14px 18px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 600;
            margin-bottom: 20px;
            line-height: 1.6;
        }
        .ct-alert-success { background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .ct-alert-error { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .ct-side { display: flex; flex-direction: column; gap: 20px; }
        .ct-info-card {
            background: var(--rp-deep);
            color: #ffffff;
            border-radius: 16px;
            padding: 32px;
            box-shadow: var(--rp-shadow);
        }
        .ct-info-card h3 { color: #ffffff; font-size: 20px; font-weight: 800; margin-bottom: 16px; }
        .ct-info-row {
            display: flex;
            gap: 14px;
            padding: 14px 0;
            border-top: 1px solid rgba(255, 255, 255, 0.14);
        }
        .ct-info-icon {
            width: 38px;
            height: 38px;
            border-radius: 9px;
            background: rgba(52, 211, 153, 0.14);
            color: var(--rp-emerald-soft);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .ct-info-row strong {
            display: block;
            font-size: 11.5px;
            text-transform: uppercase;
            letter-spacing: 0.9px;
            color: #6ee7b7;
            margin-bottom: 3px;
        }
        .ct-info-row span, .ct-info-row a { color: #f1f5f9; font-size: 13.5px; line-height: 1.6; }

        .ct-sla-card {
            background: #f0fdfa;
            border: 1px solid #99f6e4;
            border-radius: 14px;
            padding: 24px 26px;
        }
        .ct-sla-card h4 { color: var(--rp-deep); font-size: 16px; font-weight: 800; margin-bottom: 8px; }
        .ct-sla-card p { color: #36524d; font-size: 13.5px; line-height: 1.7; margin: 0; }

        @media (max-width: 960px) { .ct-layout { grid-template-columns: 1fr; } }
        @media (max-width: 680px) {
            .ct-grid { grid-template-columns: 1fr; }
            .ct-form-card, .ct-info-card { padding: 24px; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO -->
    <section class="rp-hero ct-hero-bg">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> Contact REKON Construction</span>
            <h1>Start Your Next Project<br /><span>With Confidence.</span></h1>
            <p>
                Whether you need a turnkey commercial build, industrial facility, or structural
                consultation, our estimation and engineering team is ready to help.
            </p>
        </div>
    </section>

    <!-- FORM + INFO -->
    <section class="ct-layout" id="contactForm">
        <div class="ct-form-card">
            <h2>Request a Project Consultation</h2>
            <p class="ct-form-sub">Share your project requirements and our engineering desk will respond within 1 business day.</p>

            <asp:Panel ID="pnlContactAlert" runat="server" Visible="false" CssClass="ct-alert">
                <asp:Label ID="lblContactAlert" runat="server" />
            </asp:Panel>

            <div class="ct-grid">
                <div class="ct-field">
                    <label for="<%= txtName.ClientID %>">Full Name *</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="ct-input" MaxLength="120" placeholder="Your full name" />
                </div>
                <div class="ct-field">
                    <label for="<%= txtCompany.ClientID %>">Company / Organization</label>
                    <asp:TextBox ID="txtCompany" runat="server" CssClass="ct-input" MaxLength="150" placeholder="Optional" />
                </div>
                <div class="ct-field">
                    <label for="<%= txtEmail.ClientID %>">Work Email *</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="ct-input" TextMode="Email" MaxLength="150" placeholder="name@company.com" />
                </div>
                <div class="ct-field">
                    <label for="<%= txtPhone.ClientID %>">Phone Number *</label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="ct-input" MaxLength="10" placeholder="10-digit mobile number" />
                </div>
                <div class="ct-field">
                    <label for="<%= ddlProjectType.ClientID %>">Project Category *</label>
                    <asp:DropDownList ID="ddlProjectType" runat="server" CssClass="ct-input">
                        <asp:ListItem Value="">Select Project Type</asp:ListItem>
                        <asp:ListItem Value="Commercial Development">Commercial Development</asp:ListItem>
                        <asp:ListItem Value="Residential Project">Residential Project</asp:ListItem>
                        <asp:ListItem Value="Industrial / Warehousing">Industrial / Warehousing</asp:ListItem>
                        <asp:ListItem Value="Infrastructure & Civil">Infrastructure &amp; Civil</asp:ListItem>
                        <asp:ListItem Value="Engineering & Design Consulting">Engineering &amp; Design Consulting</asp:ListItem>
                        <asp:ListItem Value="Renovation / Turnkey Fit-Out">Renovation / Turnkey Fit-Out</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="ct-field">
                    <label for="<%= txtLocation.ClientID %>">Project City / Region *</label>
                    <asp:TextBox ID="txtLocation" runat="server" CssClass="ct-input" MaxLength="120" placeholder="e.g., Chandigarh, Mohali, Gurugram" />
                </div>
                <div class="ct-field full">
                    <label for="<%= txtMessage.ClientID %>">Project Scope &amp; Timeline *</label>
                    <asp:TextBox ID="txtMessage" runat="server" CssClass="ct-input ct-textarea" TextMode="MultiLine" MaxLength="2000" placeholder="Describe approximate built-up area, target start date, or specific requirements..." />
                </div>
            </div>

            <asp:Button
                ID="btnSendInquiry"
                runat="server"
                Text="Submit Project Inquiry"
                CssClass="rp-btn rp-btn-primary"
                style="margin-top:16px;"
                ValidationGroup="ContactForm"
                OnClick="btnSendInquiry_Click" />
        </div>

        <aside class="ct-side">
            <div class="ct-info-card">
                <h3>Corporate Headquarters</h3>

                <div class="ct-info-row">
                    <div class="ct-info-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></div>
                    <div>
                        <strong>Head Office</strong>
                        <span>Plot 42, Sector 17-E, Chandigarh, Punjab 160017, India</span>
                    </div>
                </div>

                <div class="ct-info-row">
                    <div class="ct-info-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.12.96.36 1.9.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.91.34 1.85.58 2.81.7A2 2 0 0 1 22 16.92z"/></svg></div>
                    <div>
                        <strong>Direct Lines</strong>
                        <span>+91 172 460 8100 (Projects Desk)<br />+91 172 460 8200 (HR &amp; Vendors)</span>
                    </div>
                </div>

                <div class="ct-info-row">
                    <div class="ct-info-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect width="20" height="16" x="2" y="4" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg></div>
                    <div>
                        <strong>Department Emails</strong>
                        <span><a href="mailto:projects@rekonconstruction.in">projects@rekonconstruction.in</a><br /><a href="mailto:tenders@rekonconstruction.in">tenders@rekonconstruction.in</a></span>
                    </div>
                </div>

                <div class="ct-info-row">
                    <div class="ct-info-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></div>
                    <div>
                        <strong>Business Hours</strong>
                        <span>Monday &ndash; Saturday: 9:30 AM &ndash; 6:30 PM IST</span>
                    </div>
                </div>
            </div>

            <div class="ct-sla-card">
                <h4>Rapid Estimation Response</h4>
                <p>
                    Every tender and construction inquiry is assigned to a Senior Estimation
                    Engineer for a preliminary feasibility call within 24 business hours.
                </p>
            </div>
        </aside>
    </section>

    <!-- REGIONAL OFFICES -->
    <section class="rp-section">
        <div class="rp-grid-3">
            <div class="rp-card rp-card-pad">
                <span class="rp-tag">Headquarters</span>
                <h3>Chandigarh &amp; Mohali</h3>
                <p>Plot 42, Sector 17-E, Chandigarh 160017<br />Commercial, Residential &amp; Corporate Hub</p>
            </div>
            <div class="rp-card rp-card-pad">
                <span class="rp-tag">Regional Office</span>
                <h3>Delhi NCR &amp; Gurugram</h3>
                <p>Cyber Park Tower B, Sector 39, Gurugram 122003<br />Logistics, Retail &amp; Institutional Projects</p>
            </div>
            <div class="rp-card rp-card-pad">
                <span class="rp-tag">Operations Hub</span>
                <h3>Ludhiana &amp; Industrial Belt</h3>
                <p>Focal Point Phase IV, Ludhiana 141010<br />Industrial Construction &amp; Warehousing</p>
            </div>
        </div>
    </section>

    <script type="text/javascript">
        (function () {
            if (document.getElementById("<%= pnlContactAlert.ClientID %>")) {
                var el = document.getElementById("contactForm");
                if (el) el.scrollIntoView({ behavior: "smooth" });
            }
        })();
    </script>
</asp:Content>