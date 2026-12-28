<%@ Page Title="About" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs" Inherits="MyApplication01.About" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ab-hero-bg {
            background:
                linear-gradient(112deg, rgba(3, 47, 53, 0.96) 0%, rgba(7, 91, 85, 0.86) 100%),
                url('https://images.unsplash.com/photo-1504307651254-35680f356dfd?auto=format&fit=crop&w=1800&q=85') center/cover no-repeat;
        }

        .ab-timeline {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
        }
        .ab-milestone {
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 12px;
            padding: 24px;
            box-shadow: var(--rp-shadow);
        }
        .ab-year {
            display: inline-block;
            background: var(--rp-deep);
            color: var(--rp-emerald-soft);
            font-size: 12.5px;
            font-weight: 800;
            padding: 5px 12px;
            border-radius: 6px;
            margin-bottom: 14px;
        }
        .ab-milestone h3 { font-size: 16.5px; font-weight: 700; color: var(--rp-deep); margin-bottom: 8px; }
        .ab-milestone p { font-size: 13.5px; color: var(--rp-muted); line-height: 1.7; }

        .ab-filter-row {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 24px;
        }
        .ab-filter-btn {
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
        .ab-filter-btn:hover { border-color: var(--rp-emerald); color: var(--rp-primary); }
        .ab-filter-btn.active { background: var(--rp-deep); border-color: var(--rp-deep); color: #ffffff; }

        .ab-project-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 16px;
        }
        .ab-project-top .rp-icon-box { margin-bottom: 0; }
        .ab-project-top .rp-tag { margin-bottom: 0; }
        .ab-hidden { display: none !important; }
        .ab-load-wrap { display: flex; justify-content: center; margin-top: 28px; }

        .ab-vm-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 72px;
        }
        .ab-vm-card { border-radius: 16px; padding: 36px; box-shadow: var(--rp-shadow); }
        .ab-vm-vision { background: var(--rp-deep); color: #ffffff; }
        .ab-vm-vision .rp-kicker { color: var(--rp-emerald-soft); }
        .ab-vm-vision h2 { color: #ffffff; font-size: 25px; margin-bottom: 14px; line-height: 1.25; }
        .ab-vm-vision p { color: var(--rp-mint); font-size: 14.5px; line-height: 1.82; }
        .ab-vm-mission { background: #f0fdfa; border: 1px solid #99f6e4; }
        .ab-vm-mission h2 { color: var(--rp-deep); font-size: 25px; margin-bottom: 14px; line-height: 1.25; }
        .ab-vm-mission p { color: #36524d; font-size: 14.5px; line-height: 1.82; }

        .ab-presence-box {
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 16px;
            padding: 34px;
            display: grid;
            grid-template-columns: 1.1fr 1fr;
            gap: 32px;
            align-items: center;
            box-shadow: var(--rp-shadow);
        }
        .ab-region-pills { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 14px; }
        .ab-region-pill {
            background: #eef6f4;
            color: var(--rp-deep);
            border: 1px solid #d5e5e0;
            padding: 8px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
        }

        @media (max-width: 960px) {
            .ab-timeline { grid-template-columns: repeat(2, 1fr); }
            .ab-vm-grid, .ab-presence-box { grid-template-columns: 1fr; }
        }
        @media (max-width: 680px) {
            .ab-timeline { grid-template-columns: 1fr; }
            .ab-presence-box, .ab-vm-card { padding: 24px; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO -->
    <section class="rp-hero ab-hero-bg">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> About REKON Construction</span>
            <h1>Engineering Tomorrow.<br /><span>Building for Generations.</span></h1>
            <p>
                Founded in 2008 and headquartered in Chandigarh, REKON Construction is a multidisciplinary
                civil, commercial, and industrial construction company delivering high-performance built
                environments across North India with integrity and engineering rigor.
            </p>
            <div class="rp-btn-row">
                <a href="<%= ResolveUrl("~/Projects.aspx") %>" class="rp-btn rp-btn-primary">Explore Portfolio &rarr;</a>
                <a href="<%= ResolveUrl("~/Contact.aspx") %>" class="rp-btn rp-btn-ghost">Contact Leadership</a>
            </div>
        </div>
    </section>

    <!-- METRICS -->
    <section class="rp-stats-band">
        <div class="rp-stat"><strong>18+</strong><span>Years of Experience</span></div>
        <div class="rp-stat"><strong>120+</strong><span>Projects Delivered</span></div>
        <div class="rp-stat"><strong>12+</strong><span>Operational Regions</span></div>
        <div class="rp-stat"><strong>350+</strong><span>Engineers &amp; Specialists</span></div>
    </section>

    <!-- JOURNEY TIMELINE -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Our Journey</span>
                <h2>Milestones of Growth</h2>
                <p>Nearly two decades of expanding technical capabilities, geographic reach, and institutional trust.</p>
            </div>
        </div>

        <div class="ab-timeline">
            <div class="ab-milestone">
                <span class="ab-year">2008</span>
                <h3>Foundation in Chandigarh</h3>
                <p>Established as a civil engineering and residential construction firm focused on structural excellence.</p>
            </div>
            <div class="ab-milestone">
                <span class="ab-year">2013</span>
                <h3>Commercial Expansion</h3>
                <p>Expanded into Grade-A commercial complexes, institutional campuses, and turnkey project management.</p>
            </div>
            <div class="ab-milestone">
                <span class="ab-year">2018</span>
                <h3>Multi-State Industrial Scale</h3>
                <p>Scaled industrial warehousing and logistics execution across Punjab, Haryana, Delhi NCR, and Rajasthan.</p>
            </div>
            <div class="ab-milestone">
                <span class="ab-year">2024+</span>
                <h3>Sustainable Infrastructure</h3>
                <p>Integrating digital BIM workflows, green building materials, and zero-incident safety frameworks.</p>
            </div>
        </div>
    </section>

    <!-- SIGNATURE PROJECTS WITH FILTER + LOAD MORE -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Track Record</span>
                <h2>Our Signature Projects</h2>
                <p>Filter our signature developments by sector or load the full list below.</p>
            </div>
            <a href="<%= ResolveUrl("~/Projects.aspx") %>" class="rp-text-link">View Live Project Gallery &rarr;</a>
        </div>

        <div class="ab-filter-row" id="aboutFilterBar">
            <button type="button" class="ab-filter-btn active" data-sector="all">All Sectors</button>
            <button type="button" class="ab-filter-btn" data-sector="commercial">Commercial &amp; Retail</button>
            <button type="button" class="ab-filter-btn" data-sector="residential">Residential</button>
            <button type="button" class="ab-filter-btn" data-sector="industrial">Industrial &amp; Logistics</button>
            <button type="button" class="ab-filter-btn" data-sector="institutional">Institutional &amp; Civil</button>
        </div>

        <div class="rp-grid-3" id="projectContainer">
            <article class="rp-card rp-card-pad ab-project" data-sector="commercial">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><rect x="4" y="2" width="16" height="20" rx="2"/><path d="M9 22v-4h6v4M8 6h.01M16 6h.01M12 6h.01M12 10h.01M12 14h.01M16 10h.01M16 14h.01M8 10h.01M8 14h.01"/></svg></div>
                    <span class="rp-tag">Commercial</span>
                </div>
                <h3>Meridian Business Towers</h3>
                <div class="rp-card-meta">Chandigarh, Punjab &bull; 2024</div>
                <p>Corporate development featuring flexible office plates, integrated business lounges, and contemporary architectural glazing.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project" data-sector="residential">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg></div>
                    <span class="rp-tag">Residential</span>
                </div>
                <h3>Emerald Heights Residences</h3>
                <div class="rp-card-meta">Mohali, Punjab &bull; 2023</div>
                <p>Gated residential community featuring thoughtfully planned apartments, landscaped green zones, and modern lifestyle amenities.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project" data-sector="industrial">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8l-7 5V8l-7 5V4a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/></svg></div>
                    <span class="rp-tag">Industrial</span>
                </div>
                <h3>Vertex Industrial Park</h3>
                <div class="rp-card-meta">Ludhiana, Punjab &bull; 2022</div>
                <p>Industrial campus incorporating high-load manufacturing floors, logistics infrastructure, and large-span warehousing bays.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="institutional">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M22 10v6M2 10l10-5 10 5-10 5z"/><path d="M6 12v5c3 3 9 3 12 0v-5"/></svg></div>
                    <span class="rp-tag">Institutional</span>
                </div>
                <h3>Northfield International Campus</h3>
                <div class="rp-card-meta">Dehradun, Uttarakhand &bull; 2021</div>
                <p>Academic campus combining smart lecture halls, administrative blocks, student housing, and recreational complexes.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="commercial">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M3 21h18"/><path d="M5 21V7l8-4v18"/><path d="M19 21V11l-6-4"/></svg></div>
                    <span class="rp-tag">Hospitality</span>
                </div>
                <h3>The Grand Crest Convention Centre</h3>
                <div class="rp-card-meta">Jaipur, Rajasthan &bull; 2020</div>
                <p>Hospitality and convention destination incorporating column-free event halls, guest suites, and modern MEP infrastructure.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="industrial">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><rect x="1" y="3" width="15" height="13"/><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg></div>
                    <span class="rp-tag">Logistics</span>
                </div>
                <h3>Eastern Gateway Logistics Hub</h3>
                <div class="rp-card-meta">Gurugram, Haryana &bull; 2025</div>
                <p>Distribution facility engineered around rapid highway connectivity, automated dock leveling, and high-clearance storage.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="commercial">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/></svg></div>
                    <span class="rp-tag">Retail</span>
                </div>
                <h3>Grand Avenue Shopping Plaza</h3>
                <div class="rp-card-meta">New Delhi &bull; 2024</div>
                <p>Urban retail destination featuring sunlit atriums, anchor showrooms, dining plazas, and multi-tier underground parking.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="institutional">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M12 6v12M6 12h12"/><rect x="3" y="3" width="18" height="18" rx="3"/></svg></div>
                    <span class="rp-tag">Healthcare</span>
                </div>
                <h3>LifeSpring Medical Centre</h3>
                <div class="rp-card-meta">Panchkula, Haryana &bull; 2023</div>
                <p>Multi-specialty healthcare building built to stringent clinical airflow, acoustic, and emergency power specifications.</p>
            </article>

            <article class="rp-card rp-card-pad ab-project ab-hidden" data-sector="institutional">
                <div class="ab-project-top">
                    <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M4 18h16"/><path d="M6 18V9a6 6 0 0 1 12 0v9"/><path d="M2 14h20"/></svg></div>
                    <span class="rp-tag">Civil Infra</span>
                </div>
                <h3>Silverline Connectivity Project</h3>
                <div class="rp-card-meta">Himachal Pradesh &bull; 2025</div>
                <p>Regional civil connectivity corridor featuring slope stabilization, culvert structures, and all-weather highway upgrades.</p>
            </article>
        </div>

        <div class="ab-load-wrap" id="loadMoreContainer">
            <button type="button" class="rp-btn rp-btn-primary" id="loadMoreBtn">Load More Projects</button>
        </div>
    </section>

    <!-- VISION & MISSION -->
    <section class="ab-vm-grid">
        <div class="ab-vm-card ab-vm-vision">
            <span class="rp-kicker">Our Vision</span>
            <h2>Setting the Benchmark for Built Environments</h2>
            <p>
                To be North India&rsquo;s most trusted construction and infrastructure partner—recognized
                for engineering rigor, sustainable design, and landmark developments that strengthen
                communities and stand the test of time.
            </p>
        </div>
        <div class="ab-vm-card ab-vm-mission">
            <span class="rp-kicker">Our Mission</span>
            <h2>Delivering Clarity, Safety &amp; Value</h2>
            <p>
                To execute every project with disciplined cost control, rigorous workplace safety,
                and transparent communication—turning complex architectural requirements into
                dependable, on-schedule realities.
            </p>
        </div>
    </section>

    <!-- CORE VALUES -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">How We Work</span>
                <h2>Our Core Values</h2>
            </div>
        </div>

        <div class="rp-grid-3">
            <div class="rp-card rp-card-pad">
                <h3>Quality Without Compromise</h3>
                <p>Every material batch, structural weld, and architectural finish is verified against documented engineering standards.</p>
            </div>
            <div class="rp-card rp-card-pad">
                <h3>Integrity &amp; Transparency</h3>
                <p>Open-book estimation, clear milestone tracking, and ethical procurement form the foundation of every client relationship.</p>
            </div>
            <div class="rp-card rp-card-pad">
                <h3>Innovation &amp; Sustainability</h3>
                <p>We adopt energy-efficient envelopes, responsible resource sourcing, and digital engineering workflows to reduce environmental impact.</p>
            </div>
        </div>
    </section>

    <!-- PRESENCE -->
    <section class="rp-section">
        <div class="ab-presence-box">
            <div>
                <span class="rp-kicker">Geographic Footprint</span>
                <h2 style="font-size:26px;font-weight:800;color:var(--rp-deep);margin-bottom:12px;">Corporate Headquarters &amp; Regional Network</h2>
                <p style="color:var(--rp-muted);font-size:14.5px;line-height:1.8;">
                    <strong style="color:var(--rp-deep);">REKON Construction Pvt. Ltd.</strong><br />
                    Plot 42, Sector 17-E, Chandigarh, Punjab 160017, India<br />
                    Supported by dedicated site offices and material logistics hubs across northern states.
                </p>
            </div>
            <div>
                <strong style="font-size:12px;color:var(--rp-deep);text-transform:uppercase;letter-spacing:1px;">Active Operational Regions</strong>
                <div class="ab-region-pills">
                    <span class="ab-region-pill">Chandigarh Tricity</span>
                    <span class="ab-region-pill">Punjab</span>
                    <span class="ab-region-pill">Haryana</span>
                    <span class="ab-region-pill">Delhi NCR</span>
                    <span class="ab-region-pill">Himachal Pradesh</span>
                    <span class="ab-region-pill">Uttarakhand</span>
                    <span class="ab-region-pill">Rajasthan</span>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA -->
    <section class="rp-cta">
        <div>
            <h2>Building Partnerships. Creating Possibilities.</h2>
            <p>Planning a commercial tower, industrial facility, or residential community? Connect with our engineering leadership.</p>
        </div>
        <div class="rp-cta-actions">
            <a href="<%= ResolveUrl("~/Contact.aspx") %>" class="rp-btn rp-btn-primary">Start a Conversation &rarr;</a>
            <a href="<%= ResolveUrl("~/Careers.aspx") %>" class="rp-btn rp-btn-ghost">Join Our Team</a>
        </div>
    </section>

    <script type="text/javascript">
        (function () {
            var batchSize = 3;
            var container = document.getElementById("projectContainer");
            var cards = Array.prototype.slice.call(container.querySelectorAll(".ab-project"));
            var loadMoreWrap = document.getElementById("loadMoreContainer");
            var loadMoreBtn = document.getElementById("loadMoreBtn");
            var filterBtns = document.querySelectorAll("#aboutFilterBar .ab-filter-btn");
            var activeSector = "all";

            function refreshLoadMore() {
                if (activeSector !== "all") {
                    loadMoreWrap.style.display = "none";
                    return;
                }
                var hiddenCount = container.querySelectorAll(".ab-project.ab-hidden").length;
                loadMoreWrap.style.display = hiddenCount > 0 ? "flex" : "none";
            }

            loadMoreBtn.addEventListener("click", function () {
                var hidden = container.querySelectorAll(".ab-project.ab-hidden");
                for (var i = 0; i < Math.min(batchSize, hidden.length); i++) {
                    hidden[i].classList.remove("ab-hidden");
                }
                refreshLoadMore();
            });

            for (var j = 0; j < filterBtns.length; j++) {
                filterBtns[j].addEventListener("click", function () {
                    for (var k = 0; k < filterBtns.length; k++) {
                        filterBtns[k].classList.remove("active");
                    }
                    this.classList.add("active");
                    activeSector = this.getAttribute("data-sector");

                    cards.forEach(function (card, idx) {
                        if (activeSector === "all") {
                            card.style.display = "";
                            if (idx >= 3) card.classList.add("ab-hidden");
                            else card.classList.remove("ab-hidden");
                        } else {
                            card.classList.remove("ab-hidden");
                            card.style.display = card.getAttribute("data-sector") === activeSector ? "" : "none";
                        }
                    });
                    refreshLoadMore();
                });
            }

            refreshLoadMore();
        })();
    </script>
</asp:Content>