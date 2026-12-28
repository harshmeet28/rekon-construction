<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="MyApplication01._Default" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .rph-trust {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 64px;
        }
        .rph-trust-item {
            display: flex;
            align-items: center;
            gap: 14px;
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 12px;
            padding: 18px;
            box-shadow: var(--rp-shadow);
        }
        .rph-trust-icon {
            width: 42px;
            height: 42px;
            border-radius: 10px;
            background: #ecfdf5;
            color: var(--rp-primary);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .rph-trust-item strong { display: block; font-size: 13.5px; color: var(--rp-deep); margin-bottom: 2px; }
        .rph-trust-item span { font-size: 12px; color: var(--rp-muted); }

        .rph-about-grid {
            display: grid;
            grid-template-columns: 1.05fr 1fr;
            gap: 48px;
            align-items: center;
        }
        .rph-about-visual { position: relative; min-height: 400px; }
        .rph-about-photo {
            width: 100%;
            height: 400px;
            object-fit: cover;
            border-radius: 16px;
            display: block;
            box-shadow: 0 20px 40px rgba(3, 47, 53, 0.12);
        }
        .rph-exp-badge {
            position: absolute;
            bottom: 22px;
            right: -14px;
            background: var(--rp-deep);
            color: #ffffff;
            padding: 20px 24px;
            border-radius: 12px;
            border-left: 4px solid var(--rp-emerald-soft);
            box-shadow: 0 18px 36px rgba(3, 47, 53, 0.24);
        }
        .rph-exp-badge strong { display: block; font-size: 32px; color: var(--rp-emerald-soft); line-height: 1; margin-bottom: 5px; }
        .rph-exp-badge span { font-size: 12px; color: var(--rp-mint); font-weight: 600; }

        .rph-about-copy h2 { font-size: clamp(26px, 3vw, 36px); font-weight: 800; color: var(--rp-deep); line-height: 1.2; margin-bottom: 14px; }
        .rph-about-copy p { color: var(--rp-muted); font-size: 14.5px; line-height: 1.78; margin-bottom: 12px; }
        .rph-check-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 22px 0 26px; }
        .rph-check-item { display: flex; align-items: center; gap: 9px; font-size: 13.5px; font-weight: 600; color: var(--rp-text); }
        .rph-check-dot {
            width: 21px;
            height: 21px;
            border-radius: 50%;
            background: #d1fae5;
            color: #047857;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 800;
            flex-shrink: 0;
        }

        .rph-why {
            background: #f0fdfa;
            border: 1px solid #ccfbf1;
            border-radius: 16px;
            padding: 46px 40px;
        }
        .rph-why-item {
            background: #ffffff;
            border: 1px solid #d1fae5;
            border-radius: 12px;
            padding: 22px;
        }
        .rph-why-num {
            display: inline-block;
            font-size: 12px;
            font-weight: 800;
            color: #0d9478;
            background: #ecfdf5;
            padding: 4px 10px;
            border-radius: 6px;
            margin-bottom: 12px;
        }
        .rph-why-item h3 { font-size: 16.5px; color: var(--rp-deep); margin-bottom: 8px; }
        .rph-why-item p { font-size: 13.5px; color: var(--rp-muted); line-height: 1.7; }

        @media (max-width: 1024px) {
            .rph-trust { grid-template-columns: repeat(2, 1fr); }
            .rph-about-grid { grid-template-columns: 1fr; gap: 28px; }
            .rph-exp-badge { right: 14px; }
        }
        @media (max-width: 680px) {
            .rph-trust, .rph-check-grid { grid-template-columns: 1fr; }
            .rph-about-photo, .rph-about-visual { min-height: 290px; height: 290px; }
            .rph-why { padding: 30px 20px; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO -->
    <section class="rp-hero rp-hero-home">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> Building Excellence Since 2008</span>
            <h1>Engineering Tomorrow.<br /><span>Building for Generations.</span></h1>
            <p>
                REKON Construction delivers commercial landmarks, residential communities, and
                industrial infrastructure across North India—backed by disciplined engineering,
                transparent execution, and lasting structural quality.
            </p>
            <div class="rp-btn-row">
                <a href="<%= ResolveUrl("~/Projects.aspx") %>" class="rp-btn rp-btn-primary">Explore Our Projects &rarr;</a>
                <a href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>" class="rp-btn rp-btn-ghost">Browse Blueprint Store</a>
            </div>
        </div>
    </section>

    <!-- TRUST BAR -->
    <section class="rph-trust" aria-label="Company Standards">
        <div class="rph-trust-item">
            <div class="rph-trust-icon">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>
            </div>
            <div><strong>ISO 9001:2015 Aligned</strong><span>Rigorous QA/QC audits</span></div>
        </div>
        <div class="rph-trust-item">
            <div class="rph-trust-icon">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            </div>
            <div><strong>96% On-Time Delivery</strong><span>Milestone-tracked schedules</span></div>
        </div>
        <div class="rph-trust-item">
            <div class="rph-trust-icon">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 20h20"/><path d="M5 20V8l7-5 7 5v12"/><path d="M9 20v-6h6v6"/></svg>
            </div>
            <div><strong>Turnkey Execution</strong><span>Design to final handover</span></div>
        </div>
        <div class="rph-trust-item">
            <div class="rph-trust-icon">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z"/><path d="M2 21c0-3 1.85-5.36 5.08-6C9.5 14.52 12 13 13 12"/></svg>
            </div>
            <div><strong>Sustainable Builds</strong><span>Low-waste green practices</span></div>
        </div>
    </section>

    <!-- ABOUT SPLIT -->
    <section class="rp-section rph-about-grid">
        <div class="rph-about-visual">
            <img
                src="https://images.unsplash.com/photo-1541888946425-d81bb19240f5?auto=format&fit=crop&w=1100&q=85"
                alt="REKON Construction site engineering"
                class="rph-about-photo" />
            <div class="rph-exp-badge">
                <strong>18+</strong>
                <span>Years of Proven Delivery</span>
            </div>
        </div>

        <div class="rph-about-copy">
            <span class="rp-kicker">Who We Are</span>
            <h2>Creating Landmarks.<br />Building a Stronger Future.</h2>
            <p>
                REKON Construction is a multidisciplinary construction and infrastructure partner
                headquartered in Chandigarh. We unite structural engineers, project managers, and
                field specialists to deliver developments that perform for decades.
            </p>
            <p>
                From Grade-A corporate towers to industrial logistics parks, our process prioritizes
                cost clarity, workplace safety, and modern engineering standards at every phase.
            </p>
            <div class="rph-check-grid">
                <div class="rph-check-item"><span class="rph-check-dot">&#10003;</span> Certified Structural Quality</div>
                <div class="rph-check-item"><span class="rph-check-dot">&#10003;</span> 350+ Skilled Professionals</div>
                <div class="rph-check-item"><span class="rph-check-dot">&#10003;</span> Modern BIM &amp; Engineering</div>
                <div class="rph-check-item"><span class="rph-check-dot">&#10003;</span> Zero-Harm Site Safety</div>
            </div>
            <a href="<%= ResolveUrl("~/About.aspx") %>" class="rp-text-link">Discover Our Story &amp; Leadership &rarr;</a>
        </div>
    </section>

    <!-- METRICS -->
    <section class="rp-stats-band">
        <div class="rp-stat"><strong>18+</strong><span>Years of Experience</span></div>
        <div class="rp-stat"><strong>120+</strong><span>Projects Delivered</span></div>
        <div class="rp-stat"><strong>12+</strong><span>Operational Regions</span></div>
        <div class="rp-stat"><strong>350+</strong><span>Industry Professionals</span></div>
    </section>

    <!-- SERVICES OVERVIEW -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Our Expertise</span>
                <h2>Services &amp; Engineering Solutions</h2>
                <p>End-to-end civil, commercial, and industrial capabilities built around technical precision and accountable project management.</p>
            </div>
            <a href="<%= ResolveUrl("~/Services.aspx") %>" class="rp-text-link">View All Services &rarr;</a>
        </div>

        <div class="rp-grid-3">
            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><rect x="3" y="3" width="7" height="18" rx="1"/><rect x="14" y="8" width="7" height="13" rx="1"/></svg></div>
                <h3>Civil Construction</h3>
                <p>Comprehensive execution for residential, commercial, and institutional builds with strict structural quality assurance.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#civil") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>

            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M4 19h16"/><path d="M4 15h16"/><path d="M6 15V9a6 6 0 0 1 12 0v6"/><path d="M12 3v12"/></svg></div>
                <h3>Infrastructure Development</h3>
                <p>Roads, drainage corridors, institutional campuses, and public utilities engineered for long-term regional growth.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#infrastructure") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>

            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20h20"/><path d="M6 16 18 4l2 2L8 18l-4 1 1-4z"/></svg></div>
                <h3>Engineering &amp; Design</h3>
                <p>Structural analysis, architectural coordination, feasibility planning, and technical consulting for complex sites.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#design") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>

            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8l-7 5V8l-7 5V4a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/></svg></div>
                <h3>Industrial Construction</h3>
                <p>High-load manufacturing plants, pre-engineered warehouses, cold storage units, and logistics hubs.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#industrial") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>

            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/><path d="m9 14 2 2 4-4"/></svg></div>
                <h3>Project Management</h3>
                <p>End-to-end cost control, vendor procurement, schedule tracking, and safety governance from groundbreaking to handover.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#management") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>

            <article class="rp-card rp-card-pad">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18Z"/><path d="M10 6h4M10 10h4M10 14h4M10 18h4"/></svg></div>
                <h3>Commercial Development</h3>
                <p>Corporate office towers, retail plazas, and mixed-use complexes crafted for operational efficiency and lasting asset value.</p>
                <a href="<%= ResolveUrl("~/Services.aspx#commercial") %>" class="rp-text-link" style="margin-top:14px;">Explore Service &rarr;</a>
            </article>
        </div>
    </section>

    <!-- FEATURED PROJECTS (LIVE FROM REKONDB WITH FALLBACK) -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Featured Portfolio</span>
                <h2>Projects That Define Excellence</h2>
                <p>Selected commercial, residential, and industrial developments from our active REKON portfolio.</p>
            </div>
            <a href="<%= ResolveUrl("~/Projects.aspx") %>" class="rp-btn rp-btn-primary">View All Projects &rarr;</a>
        </div>

        <div class="rp-grid-3">
            <% foreach (var proj in FeaturedProjects) { %>
                <article class="rp-card">
                    <div class="rp-card-img-wrap">
                        <img src="<%: proj.ImageUrl %>" alt="<%: proj.Title %>" loading="lazy"
                             onerror="this.onerror=null;this.src='<%: FallbackProjectImage %>';" />
                        <span class="rp-card-badge"><%: proj.Category %></span>
                    </div>
                    <div class="rp-card-body">
                        <div class="rp-card-meta"><%: proj.Meta %></div>
                        <h3><%: proj.Title %></h3>
                        <p><%: proj.Description %></p>
                    </div>
                </article>
            <% } %>
        </div>
    </section>

    <!-- WHY REKON -->
    <section class="rp-section rph-why">
        <div class="rp-section-head" style="margin-bottom:26px;">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">The REKON Advantage</span>
                <h2>Why Organizations Partner With Us</h2>
                <p>Engineering discipline, cost transparency, and field accountability at every project milestone.</p>
            </div>
        </div>
        <div class="rp-grid-3">
            <div class="rph-why-item"><span class="rph-why-num">01</span><h3>Consistent Quality</h3><p>Material batch testing, structural audits, and standardized checklists govern every pour and finish.</p></div>
            <div class="rph-why-item"><span class="rph-why-num">02</span><h3>Modern Construction Tech</h3><p>Digital progress tracking, CAD/BIM coordination, and mechanized site operations reduce rework.</p></div>
            <div class="rph-why-item"><span class="rph-why-num">03</span><h3>Predictable Schedules</h3><p>Buffer-aware procurement and weekly milestone reviews keep handovers aligned with business timelines.</p></div>
            <div class="rph-why-item"><span class="rph-why-num">04</span><h3>Seasoned Leadership</h3><p>Dedicated project directors and civil engineers oversee execution from feasibility to commissioning.</p></div>
            <div class="rph-why-item"><span class="rph-why-num">05</span><h3>Sustainable Engineering</h3><p>Rainwater harvesting, efficient concrete mixes, and thermal-efficient envelopes built into every design.</p></div>
            <div class="rph-why-item"><span class="rph-why-num">06</span><h3>Transparent Reporting</h3><p>Clear visibility into budgets, bills of quantities, and site progress from groundbreaking through handover.</p></div>
        </div>
    </section>

    <!-- CTA -->
    <section class="rp-cta">
        <div>
            <h2>Ready to Start Your Next Build?</h2>
            <p>Browse our architecture blueprints, register for a customer or partner portal account, or explore open roles on our team.</p>
        </div>
        <div class="rp-cta-actions">
            <a href="<%= ResolveUrl("~/Register.aspx") %>" class="rp-btn rp-btn-primary">Create Portal Account &rarr;</a>
            <a href="<%= ResolveUrl("~/Careers.aspx") %>" class="rp-btn rp-btn-ghost">Careers at REKON</a>
        </div>
    </section>

</asp:Content>