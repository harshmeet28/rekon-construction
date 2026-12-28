<%@ Page Title="Careers" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Careers.aspx.cs" Inherits="MyApplication01.Careers" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .cr-hero-bg {
            background:
                linear-gradient(112deg, rgba(3, 47, 53, 0.96) 0%, rgba(7, 91, 85, 0.86) 100%),
                url('https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=1800&q=85') center/cover no-repeat;
        }
        .cr-filters { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 24px; }
        .cr-filter-btn {
            padding: 9px 18px;
            border-radius: 999px;
            border: 1px solid #cbd9d5;
            background: #ffffff;
            color: var(--rp-text);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.18s ease;
        }
        .cr-filter-btn:hover { border-color: var(--rp-emerald); color: var(--rp-primary); }
        .cr-filter-btn.active { background: var(--rp-deep); border-color: var(--rp-deep); color: #ffffff; }

        .cr-card-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 8px 16px;
            font-size: 12.5px;
            font-weight: 600;
            color: #0d9478;
            margin-bottom: 12px;
        }
        .cr-apply-btn {
            width: 100%;
            margin-top: 18px;
            padding: 11px 18px;
            border-radius: 8px;
            border: 0;
            background: var(--rp-deep);
            color: #ffffff;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.18s ease, transform 0.18s ease;
        }
        .cr-apply-btn:hover { background: var(--rp-emerald); transform: translateY(-2px); }

        .cr-early { display: grid; grid-template-columns: 1fr 1fr; gap: 22px; }
        .cr-early-card {
            background: #f0fdfa;
            border: 1px solid #99f6e4;
            border-radius: 14px;
            padding: 30px;
        }
        .cr-early-card h3 { font-size: 20px; font-weight: 800; color: var(--rp-deep); margin-bottom: 10px; }
        .cr-early-card p { font-size: 14px; color: #36524d; line-height: 1.75; margin-bottom: 16px; }
        .cr-early-card .cr-apply-btn { width: auto; margin-top: 0; }

        .cr-grid-4 { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 20px; }
        .cr-mini-card {
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 12px;
            padding: 24px;
            box-shadow: var(--rp-shadow);
        }
        .cr-mini-card h4 { font-size: 16px; font-weight: 700; color: var(--rp-deep); margin-bottom: 7px; }
        .cr-mini-card p { font-size: 13.5px; color: var(--rp-muted); line-height: 1.7; }
        .cr-step-num {
            display: inline-block;
            font-size: 11.5px;
            font-weight: 800;
            color: var(--rp-emerald-soft);
            background: var(--rp-deep);
            padding: 4px 10px;
            border-radius: 6px;
            margin-bottom: 12px;
        }

        .cr-form-wrap { display: grid; grid-template-columns: 1.35fr 0.85fr; gap: 26px; align-items: start; }
        .cr-form-card {
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 16px;
            padding: 34px;
            box-shadow: var(--rp-shadow);
        }
        .cr-form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; }
        .cr-field { display: flex; flex-direction: column; gap: 7px; }
        .cr-field.full { grid-column: 1 / -1; }
        .cr-field label { font-size: 13px; font-weight: 700; color: var(--rp-text); }
        .cr-input {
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
        .cr-input:focus { border-color: var(--rp-emerald); box-shadow: 0 0 0 3px rgba(16, 185, 149, 0.14); }
        .cr-textarea { min-height: 110px; resize: vertical; }
        .cr-alert {
            padding: 14px 18px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 600;
            margin-bottom: 20px;
            line-height: 1.6;
        }
        .cr-alert-success { background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .cr-alert-error { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .cr-side-card {
            background: var(--rp-deep);
            color: #ffffff;
            border-radius: 16px;
            padding: 32px;
            box-shadow: var(--rp-shadow);
        }
        .cr-side-card h3 { color: #ffffff; font-size: 21px; font-weight: 800; margin-bottom: 12px; }
        .cr-side-card p { color: var(--rp-mint); font-size: 14px; line-height: 1.75; margin-bottom: 20px; }
        .cr-contact-item { padding: 14px 0; border-top: 1px solid rgba(255, 255, 255, 0.14); }
        .cr-contact-item strong {
            display: block;
            color: var(--rp-emerald-soft);
            font-size: 11.5px;
            letter-spacing: 1px;
            text-transform: uppercase;
            margin-bottom: 4px;
        }
        .cr-contact-item span { font-size: 14px; color: #ffffff; }

        @media (max-width: 980px) {
            .cr-grid-4 { grid-template-columns: repeat(2, 1fr); }
            .cr-form-wrap, .cr-early { grid-template-columns: 1fr; }
        }
        @media (max-width: 680px) {
            .cr-grid-4, .cr-form-grid { grid-template-columns: 1fr; }
            .cr-form-card, .cr-side-card { padding: 24px; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO -->
    <section class="rp-hero cr-hero-bg">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> Careers at REKON</span>
            <h1>Build Your Career.<br /><span>Build What Lasts.</span></h1>
            <p>
                Join civil engineers, architects, project directors, and operations specialists shaping
                landmark commercial, residential, and industrial projects across North India.
            </p>
            <div class="rp-btn-row">
                <a href="#openings" class="rp-btn rp-btn-primary">View Open Roles &darr;</a>
                <a href="#apply" class="rp-btn rp-btn-ghost">Submit Resume</a>
            </div>
        </div>
    </section>

    <!-- STATS -->
    <section class="rp-stats-band">
        <div class="rp-stat"><strong>350+</strong><span>Team Members</span></div>
        <div class="rp-stat"><strong>06</strong><span>Open Positions</span></div>
        <div class="rp-stat"><strong>06</strong><span>Active States</span></div>
        <div class="rp-stat"><strong>94%</strong><span>Employee Retention</span></div>
    </section>

    <!-- OPENINGS -->
    <section class="rp-section" id="openings">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Current Openings</span>
                <h2>Find Your Next Role</h2>
                <p>Filter roles by department and apply directly online.</p>
            </div>
        </div>

        <div class="cr-filters" id="careerFilters">
            <button type="button" class="cr-filter-btn active" data-dept="all">All Departments</button>
            <button type="button" class="cr-filter-btn" data-dept="engineering" id="engineering">Engineering</button>
            <button type="button" class="cr-filter-btn" data-dept="management" id="management">Project Management</button>
            <button type="button" class="cr-filter-btn" data-dept="design">Design &amp; CAD</button>
            <button type="button" class="cr-filter-btn" data-dept="administration" id="administration">Safety &amp; Operations</button>
        </div>

        <div class="rp-grid-3" id="jobGrid">
            <article class="rp-card rp-card-pad" data-dept="engineering">
                <span class="rp-tag">Engineering &bull; Full Time</span>
                <h3>Site Civil Engineer</h3>
                <div class="cr-card-meta"><span>Chandigarh Tricity</span><span>2&ndash;5 Years Exp.</span></div>
                <p>Supervise daily structural execution, review GFC drawings, coordinate subcontractors, and enforce QA/QC benchmarks.</p>
                <ul class="rp-checklist">
                    <li>B.Tech / Diploma in Civil Engineering</li>
                    <li>Hands-on RCC &amp; finishing supervision</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="Site Civil Engineer">Apply for Role &rarr;</button>
            </article>

            <article class="rp-card rp-card-pad" data-dept="management">
                <span class="rp-tag">Management &bull; Full Time</span>
                <h3>Project Coordinator</h3>
                <div class="cr-card-meta"><span>Mohali, Punjab</span><span>1&ndash;3 Years Exp.</span></div>
                <p>Track construction milestones, manage BOQ updates, coordinate vendor deliveries, and prepare weekly progress dashboards.</p>
                <ul class="rp-checklist">
                    <li>MS Project / Primavera &amp; Excel proficiency</li>
                    <li>Strong cross-team communication</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="Project Coordinator">Apply for Role &rarr;</button>
            </article>

            <article class="rp-card rp-card-pad" data-dept="design">
                <span class="rp-tag">Design &bull; Full Time</span>
                <h3>CAD &amp; BIM Designer</h3>
                <div class="cr-card-meta"><span>Chandigarh (Hybrid)</span><span>1&ndash;4 Years Exp.</span></div>
                <p>Develop working architectural and structural drawing sets, track revision logs, and coordinate clash resolution.</p>
                <ul class="rp-checklist">
                    <li>Strong AutoCAD &amp; Revit proficiency</li>
                    <li>Knowledge of IS structural drafting standards</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="CAD & BIM Designer">Apply for Role &rarr;</button>
            </article>

            <article class="rp-card rp-card-pad" data-dept="administration">
                <span class="rp-tag">HSE Safety &bull; Full Time</span>
                <h3>Site Safety Officer</h3>
                <div class="cr-card-meta"><span>Regional Sites</span><span>2&ndash;5 Years Exp.</span></div>
                <p>Lead daily toolbox briefings, conduct hazard audits, oversee worker inductions, and uphold site safety standards.</p>
                <ul class="rp-checklist">
                    <li>Industrial Safety Diploma / NEBOSH</li>
                    <li>Commercial or industrial site experience</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="Site Safety Officer">Apply for Role &rarr;</button>
            </article>

            <article class="rp-card rp-card-pad" data-dept="administration">
                <span class="rp-tag">Supply Chain &bull; Full Time</span>
                <h3>Procurement Executive</h3>
                <div class="cr-card-meta"><span>Chandigarh HQ</span><span>1&ndash;3 Years Exp.</span></div>
                <p>Manage vendor empanelment, comparative rate analysis, purchase orders, and material dispatch tracking across sites.</p>
                <ul class="rp-checklist">
                    <li>Construction material sourcing experience</li>
                    <li>Strong negotiation &amp; inventory tracking</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="Procurement Executive">Apply for Role &rarr;</button>
            </article>

            <article class="rp-card rp-card-pad" data-dept="administration">
                <span class="rp-tag">Finance &bull; Full Time</span>
                <h3>Project Accounts Executive</h3>
                <div class="cr-card-meta"><span>Chandigarh HQ</span><span>2&ndash;4 Years Exp.</span></div>
                <p>Oversee contractor billing, GST reconciliations, vendor payouts, and monthly project cost-vs-budget statements.</p>
                <ul class="rp-checklist">
                    <li>B.Com / M.Com with Tally &amp; GST experience</li>
                    <li>Infrastructure or contracting finance background</li>
                </ul>
                <button type="button" class="cr-apply-btn" data-role="Project Accounts Executive">Apply for Role &rarr;</button>
            </article>
        </div>
    </section>

    <!-- INTERNSHIPS & GRADUATE PROGRAMS -->
    <section class="rp-section" id="internships">
        <div class="cr-early" id="graduate">
            <div class="cr-early-card">
                <span class="rp-kicker">Early Careers</span>
                <h3>Summer &amp; Semester Internships</h3>
                <p>Six-week to six-month field placements for final-year civil, structural, and architecture students alongside senior site engineers.</p>
                <button type="button" class="cr-apply-btn" data-role="Engineering Internship">Apply for Internship &rarr;</button>
            </div>
            <div class="cr-early-card">
                <span class="rp-kicker">Campus Hiring</span>
                <h3>Graduate Engineer Trainee (GET)</h3>
                <p>A 12-month rotational program covering site execution, estimation, quality testing, and project planning for recent graduates.</p>
                <button type="button" class="cr-apply-btn" data-role="Graduate Engineer Trainee (GET)">Apply for GET Program &rarr;</button>
            </div>
        </div>
    </section>

    <!-- CULTURE & BENEFITS -->
    <section class="rp-section" id="culture">
        <div class="rp-section-head" id="benefits">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Work With Us</span>
                <h2>Culture, Benefits &amp; Growth</h2>
                <p id="growth">We invest in people who take pride in precision, safety, and continuous learning.</p>
            </div>
        </div>

        <div class="cr-grid-4">
            <div class="cr-mini-card">
                <div class="rp-icon-box"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg></div>
                <h4>Safety-First Sites</h4>
                <p>Full PPE coverage, regular medical checkups, and disciplined field safety governance.</p>
            </div>
            <div class="cr-mini-card">
                <div class="rp-icon-box"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg></div>
                <h4>Health &amp; Insurance</h4>
                <p>Group health insurance and accidental coverage for employees and immediate family.</p>
            </div>
            <div class="cr-mini-card">
                <div class="rp-icon-box"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></div>
                <h4>Certification Support</h4>
                <p>Sponsored training in BIM, Primavera, PMP, and IGBC green building accreditations.</p>
            </div>
            <div class="cr-mini-card">
                <div class="rp-icon-box"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18"/><polyline points="17 6 23 6 23 12"/></svg></div>
                <h4>Clear Career Tracks</h4>
                <p>Annual performance reviews with transparent progression from Site Engineer to Project Director.</p>
            </div>
        </div>
    </section>

    <!-- HIRING PROCESS -->
    <section class="rp-section" id="process">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">How We Hire</span>
                <h2>A Transparent 4-Step Process</h2>
            </div>
        </div>

        <div class="cr-grid-4">
            <div class="cr-mini-card"><span class="cr-step-num">STEP 01</span><h4>Application Review</h4><p>Our recruitment team evaluates your profile and project history within 3 business days.</p></div>
            <div class="cr-mini-card"><span class="cr-step-num">STEP 02</span><h4>Technical Discussion</h4><p>A practical conversation with department leads covering engineering fundamentals and field scenarios.</p></div>
            <div class="cr-mini-card"><span class="cr-step-num">STEP 03</span><h4>Leadership Fit</h4><p>Meet our HR and Operations leadership to align on role scope, location, and growth goals.</p></div>
            <div class="cr-mini-card"><span class="cr-step-num">STEP 04</span><h4>Offer &amp; Onboarding</h4><p>Structured safety induction, site orientation, and mentorship from day one.</p></div>
        </div>
    </section>

    <!-- DIRECT APPLICATION FORM -->
    <section class="rp-section" id="apply">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Apply Online</span>
                <h2>Submit Your Application</h2>
                <p>Select a role or submit a general profile for upcoming project openings.</p>
            </div>
        </div>

        <div class="cr-form-wrap">
            <div class="cr-form-card">
                <asp:Panel ID="pnlCareerAlert" runat="server" Visible="false" CssClass="cr-alert">
                    <asp:Label ID="lblCareerAlert" runat="server" />
                </asp:Panel>

                <div class="cr-form-grid">
                    <div class="cr-field">
                        <label for="<%= txtFullName.ClientID %>">Full Name *</label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="cr-input" MaxLength="120" placeholder="e.g., Arjun Mehta" />
                    </div>
                    <div class="cr-field">
                        <label for="<%= txtEmail.ClientID %>">Email Address *</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="cr-input" TextMode="Email" MaxLength="150" placeholder="name@domain.com" />
                    </div>
                    <div class="cr-field">
                        <label for="<%= txtPhone.ClientID %>">Phone Number *</label>
                        <asp:TextBox ID="txtPhone" runat="server" CssClass="cr-input" MaxLength="10" placeholder="10-digit mobile number" />
                    </div>
                    <div class="cr-field">
                        <label for="<%= ddlPosition.ClientID %>">Position Applying For *</label>
                        <asp:DropDownList ID="ddlPosition" runat="server" CssClass="cr-input">
                            <asp:ListItem Value="">Select a Role</asp:ListItem>
                            <asp:ListItem Value="Site Civil Engineer">Site Civil Engineer</asp:ListItem>
                            <asp:ListItem Value="Project Coordinator">Project Coordinator</asp:ListItem>
                            <asp:ListItem Value="CAD & BIM Designer">CAD &amp; BIM Designer</asp:ListItem>
                            <asp:ListItem Value="Site Safety Officer">Site Safety Officer</asp:ListItem>
                            <asp:ListItem Value="Procurement Executive">Procurement Executive</asp:ListItem>
                            <asp:ListItem Value="Project Accounts Executive">Project Accounts Executive</asp:ListItem>
                            <asp:ListItem Value="Engineering Internship">Engineering Internship</asp:ListItem>
                            <asp:ListItem Value="Graduate Engineer Trainee (GET)">Graduate Engineer Trainee (GET)</asp:ListItem>
                            <asp:ListItem Value="General Application">General Application</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="cr-field">
                        <label for="<%= ddlExperience.ClientID %>">Years of Experience *</label>
                        <asp:DropDownList ID="ddlExperience" runat="server" CssClass="cr-input">
                            <asp:ListItem Value="">Select Experience</asp:ListItem>
                            <asp:ListItem Value="Fresher / Student">Fresher / Student</asp:ListItem>
                            <asp:ListItem Value="1-3 Years">1&ndash;3 Years</asp:ListItem>
                            <asp:ListItem Value="3-6 Years">3&ndash;6 Years</asp:ListItem>
                            <asp:ListItem Value="6+ Years">6+ Years</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="cr-field">
                        <label for="<%= fuResume.ClientID %>">Upload Resume (PDF / DOC / DOCX, max 5 MB) *</label>
                        <asp:FileUpload ID="fuResume" runat="server" CssClass="cr-input" accept=".pdf,.doc,.docx" />
                    </div>
                    <div class="cr-field full">
                        <label for="<%= txtNote.ClientID %>">Brief Summary / Key Projects</label>
                        <asp:TextBox ID="txtNote" runat="server" CssClass="cr-input cr-textarea" TextMode="MultiLine" MaxLength="1000" placeholder="Share relevant construction sites, tools, or certifications..." />
                    </div>
                </div>

                <asp:Button
                    ID="btnSubmitApplication"
                    runat="server"
                    Text="Submit Application"
                    CssClass="rp-btn rp-btn-primary"
                    style="margin-top:16px;"
                    ValidationGroup="CareerForm"
                    OnClick="btnSubmitApplication_Click" />
            </div>

            <aside class="cr-side-card" id="contact">
                <h3>Recruitment Desk</h3>
                <p>
                    Have questions about a specific vacancy, campus recruitment drive, or site relocation
                    benefits? Reach our People &amp; Culture team directly.
                </p>
                <div class="cr-contact-item">
                    <strong>HR Email</strong>
                    <span>careers@rekonconstruction.in</span>
                </div>
                <div class="cr-contact-item">
                    <strong>Recruitment Helpline</strong>
                    <span>+91 172 460 8200 (Mon&ndash;Sat, 9:30 AM &ndash; 6:00 PM)</span>
                </div>
                <div class="cr-contact-item">
                    <strong>Corporate Office</strong>
                    <span>Plot 42, Sector 17-E, Chandigarh 160017</span>
                </div>
            </aside>
        </div>
    </section>

    <script type="text/javascript">
        (function () {
            var filterBtns = document.querySelectorAll("#careerFilters .cr-filter-btn");
            var jobCards = document.querySelectorAll("#jobGrid [data-dept]");
            var applyBtns = document.querySelectorAll(".cr-apply-btn[data-role]");
            var roleSelect = document.getElementById("<%= ddlPosition.ClientID %>");

            function selectDept(dept) {
                var target = dept || "all";
                for (var i = 0; i < filterBtns.length; i++) {
                    filterBtns[i].classList.toggle("active", filterBtns[i].getAttribute("data-dept") === target);
                }
                for (var j = 0; j < jobCards.length; j++) {
                    jobCards[j].style.display = (target === "all" || jobCards[j].getAttribute("data-dept") === target) ? "" : "none";
                }
            }

            for (var i = 0; i < filterBtns.length; i++) {
                filterBtns[i].addEventListener("click", function () {
                    selectDept(this.getAttribute("data-dept"));
                });
            }

            for (var k = 0; k < applyBtns.length; k++) {
                applyBtns[k].addEventListener("click", function () {
                    var role = this.getAttribute("data-role");
                    if (roleSelect && role) {
                        roleSelect.value = role;
                    }
                    var formSection = document.getElementById("apply");
                    if (formSection) {
                        formSection.scrollIntoView({ behavior: "smooth" });
                    }
                });
            }

            function syncFromHash() {
                var hash = (window.location.hash || "").replace("#", "").toLowerCase();
                var depts = ["engineering", "management", "design", "administration"];
                if (depts.indexOf(hash) > -1) {
                    selectDept(hash);
                    var openings = document.getElementById("openings");
                    if (openings) openings.scrollIntoView({ behavior: "smooth" });
                }
            }

            window.addEventListener("hashchange", syncFromHash);
            syncFromHash();

            // After postback, keep the alert banner scrolled into view
            if (document.getElementById("<%= pnlCareerAlert.ClientID %>")) {
                var applyEl = document.getElementById("apply");
                if (applyEl) applyEl.scrollIntoView({ behavior: "smooth" });
            }
        })();
    </script>
</asp:Content>