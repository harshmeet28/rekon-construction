<%@ Page Title="Market Reach" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MarketReach.aspx.cs" Inherits="MyApplication01.MarketReach" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .mr-hero-bg {
            background:
                radial-gradient(circle at 85% 20%, rgba(52, 211, 153, 0.25), transparent 36%),
                linear-gradient(110deg, rgba(3, 47, 53, 0.96) 0%, rgba(7, 91, 85, 0.9) 100%),
                url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=1800&q=85') center/cover no-repeat;
        }
        .mr-tags { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 22px; }
        .mr-tag {
            background: rgba(255, 255, 255, 0.13);
            border: 1px solid rgba(167, 243, 208, 0.35);
            color: #ecfdf5;
            padding: 8px 14px;
            border-radius: 999px;
            font-size: 12.5px;
            font-weight: 600;
        }

        .mr-regions-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
        }
        .mr-region {
            display: flex;
            gap: 15px;
            align-items: flex-start;
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 14px;
            padding: 22px;
            box-shadow: var(--rp-shadow);
            transition: border-color 0.2s ease, transform 0.2s ease;
        }
        .mr-region:hover { border-color: var(--rp-emerald); transform: translateY(-3px); }
        .mr-pin {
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
        .mr-region h3 { font-size: 17px; font-weight: 700; color: var(--rp-deep); margin-bottom: 5px; }
        .mr-region p { font-size: 13.5px; color: var(--rp-muted); line-height: 1.65; margin: 0; }

        .mr-insights {
            background: #f0fdfa;
            border: 1px solid #ccfbf1;
            border-radius: 16px;
            padding: 44px 38px;
        }
        .mr-insight-card {
            background: #ffffff;
            border: 1px solid #d1fae5;
            border-radius: 12px;
            padding: 24px;
        }
        .mr-insight-num {
            display: inline-block;
            font-size: 11.5px;
            font-weight: 800;
            color: #0d9478;
            background: #ecfdf5;
            padding: 4px 10px;
            border-radius: 6px;
            margin-bottom: 12px;
        }
        .mr-insight-card h3 { font-size: 17px; color: var(--rp-deep); margin-bottom: 8px; }
        .mr-insight-card p { font-size: 13.5px; color: var(--rp-muted); line-height: 1.72; }

        @media (max-width: 768px) {
            .mr-regions-grid { grid-template-columns: 1fr; }
            .mr-insights { padding: 30px 20px; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO -->
    <section class="rp-hero mr-hero-bg" id="global">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> REKON Construction &bull; Market Reach</span>
            <h1>Building Connections.<br /><span>Creating Opportunities.</span></h1>
            <p>
                Explore the regions, sectors, and partner networks where REKON Construction delivers
                civil, commercial, and industrial infrastructure—combining local site execution
                with disciplined engineering standards.
            </p>
            <div class="mr-tags">
                <span class="mr-tag">Residential Development</span>
                <span class="mr-tag">Commercial Spaces</span>
                <span class="mr-tag">Industrial Hubs</span>
                <span class="mr-tag">Civil Infrastructure</span>
            </div>
        </div>
    </section>

    <!-- METRICS -->
    <section class="rp-stats-band">
        <div class="rp-stat"><strong>12+</strong><span>Operational Regions</span></div>
        <div class="rp-stat"><strong>06</strong><span>North Indian States</span></div>
        <div class="rp-stat"><strong>06</strong><span>Core Market Segments</span></div>
        <div class="rp-stat"><strong>350+</strong><span>Field &amp; Engineering Staff</span></div>
    </section>

    <!-- MARKET SEGMENTS -->
    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Market Segments</span>
                <h2>Sectors We Serve</h2>
                <p>Focused construction and project-management delivery across residential, commercial, industrial, and public-utility assets.</p>
            </div>
        </div>

        <div class="rp-grid-3">
            <article class="rp-card rp-card-pad" id="residential">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg></div>
                <h3>Residential</h3>
                <p>Independent homes, gated communities, multi-story apartments, renovations, and residential infrastructure packages.</p>
            </article>

            <article class="rp-card rp-card-pad" id="commercial">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><rect x="3" y="3" width="7" height="18" rx="1"/><rect x="14" y="8" width="7" height="13" rx="1"/></svg></div>
                <h3>Commercial</h3>
                <p>Corporate office towers, retail plazas, convention venues, and mixed-use centers built for lasting asset value.</p>
            </article>

            <article class="rp-card rp-card-pad" id="industrial">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8l-7 5V8l-7 5V4a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/></svg></div>
                <h3>Industrial</h3>
                <p>Manufacturing plants, pre-engineered warehouses, cold storage hubs, and heavy-duty site-development packages.</p>
            </article>

            <article class="rp-card rp-card-pad" id="clients">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg></div>
                <h3>Client Network</h3>
                <p>Developers, private homeowners, institutional trusts, and industrial enterprises partnering for turnkey execution.</p>
            </article>

            <article class="rp-card rp-card-pad" id="partners">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="m11 17 2 2a1 1 0 1 0 3-3"/><path d="m14 14 2.5 2.5a1 1 0 1 0 3-3l-3.88-3.88a3 3 0 0 0-4.24 0l-.88.88a1 1 0 1 1-3-3l2.81-2.81a5.79 5.79 0 0 1 7.06-.87l.47.28a2 2 0 0 0 1.42.25L21 4"/><path d="m21 3 1 11h-2"/><path d="M3 3 2 14l6.5 6.5a1 1 0 1 0 3-3"/><path d="M3 4h8"/></svg></div>
                <h3>Business Partners</h3>
                <p>Verified civil contractors, structural consultants, material vendors, and registered SaaS broker partners across regions.</p>
            </article>

            <article class="rp-card rp-card-pad" id="industries">
                <div class="rp-icon-box"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M4 19h16"/><path d="M4 15h16"/><path d="M6 15V9a6 6 0 0 1 12 0v6"/><path d="M12 3v12"/></svg></div>
                <h3>Industries Served</h3>
                <p>Healthcare, education, logistics, hospitality, retail, and urban utility corridors requiring code-compliant engineering.</p>
            </article>
        </div>
    </section>

    <!-- REGIONAL COVERAGE & LOCATIONS -->
    <section class="rp-section" id="regions">
        <div class="rp-section-head" id="locations">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Regional Coverage</span>
                <h2>Active Geographic Footprint</h2>
                <p>Regional delivery hubs anchored from Chandigarh across key residential and industrial corridors in North India.</p>
            </div>
        </div>

        <div class="mr-regions-grid">
            <div class="mr-region">
                <div class="mr-pin"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></div>
                <div>
                    <h3>Chandigarh &amp; Tricity</h3>
                    <p>Chandigarh, Mohali, and Panchkula — headquarters hub supporting residential, commercial, and institutional builds.</p>
                </div>
            </div>
            <div class="mr-region">
                <div class="mr-pin"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></div>
                <div>
                    <h3>Central Punjab</h3>
                    <p>Ludhiana, Jalandhar, and surrounding industrial belts — manufacturing plants, warehousing, and commercial developments.</p>
                </div>
            </div>
            <div class="mr-region">
                <div class="mr-pin"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></div>
                <div>
                    <h3>Doaba &amp; Malwa Corridors</h3>
                    <p>Phagwara, Kapurthala, Moga, and Sangrur — regional construction, road upgrades, and building renovations.</p>
                </div>
            </div>
            <div class="mr-region">
                <div class="mr-pin"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></div>
                <div>
                    <h3>Wider North India</h3>
                    <p>Delhi NCR, Gurugram, Himachal Pradesh, Uttarakhand, and Rajasthan — logistics, hospitality, and slope-infra projects.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- MARKET INSIGHTS -->
    <section class="rp-section mr-insights">
        <div class="rp-section-head" style="margin-bottom:26px;">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Market Insights</span>
                <h2>Growth, Opportunities &amp; Strategy</h2>
                <p>How REKON aligns technical capacity and partner collaboration with regional infrastructure demand.</p>
            </div>
        </div>

        <div class="rp-grid-3">
            <div class="mr-insight-card" id="growth">
                <span class="mr-insight-num">01 &bull; GROWTH</span>
                <h3>Market Growth</h3>
                <p>Steady urbanization around Chandigarh Tricity, highway corridors, and logistics belts drives sustained demand for turnkey builds.</p>
            </div>
            <div class="mr-insight-card" id="opportunities">
                <span class="mr-insight-num">02 &bull; OPPORTUNITIES</span>
                <h3>Opportunities</h3>
                <p>Expanding industrial warehousing, institutional upgrades, and pre-engineered blueprint adoption open scalable project pipelines.</p>
            </div>
            <div class="mr-insight-card" id="strategy">
                <span class="mr-insight-num">03 &bull; STRATEGY</span>
                <h3>Our Strategy</h3>
                <p>Centralized estimation, vetted local vendor networks, and transparent digital tracking keep delivery predictable across states.</p>
            </div>
        </div>
    </section>

    <!-- CTA -->
    <section class="rp-cta">
        <div>
            <h2>Have a Project in Mind?</h2>
            <p>Share your requirements with our team and start a conversation about your next construction build or partner collaboration.</p>
        </div>
        <div class="rp-cta-actions">
            <a href="<%= ResolveUrl("~/Contact.aspx") %>" class="rp-btn rp-btn-white">Discuss Your Project &rarr;</a>
            <a href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>" class="rp-btn rp-btn-ghost">Broker Partnerships</a>
        </div>
    </section>
</asp:Content>