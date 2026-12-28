<%@ Page Title="Services" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Services.aspx.cs" Inherits="MyApplication01.Services" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rp-hero">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> Services &amp; Expertise</span>
            <h1>From First Sketch<br /><span>To Final Handover.</span></h1>
            <p>One coordinated approach to civil construction, structural engineering, project governance, and long-term facility support across every sector we serve.</p>
            <div class="rp-btn-row">
                <a href="<%= ResolveUrl("~/Projects.aspx") %>" class="rp-btn rp-btn-primary">View Our Projects &rarr;</a>
                <a href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>" class="rp-btn rp-btn-ghost">Browse Blueprint Store</a>
            </div>
        </div>
    </section>

    <section class="rp-section">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">What We Do</span>
                <h2>Core Engineering &amp; Construction Capabilities</h2>
                <p>Explore our multidisciplinary service lines—structured from feasibility and design coordination through commissioning and upkeep.</p>
            </div>
        </div>

        <div class="rp-grid-3">
            <article class="rp-card rp-card-pad" id="civil">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><rect x="3" y="3" width="7" height="18" rx="1"/><rect x="14" y="8" width="7" height="13" rx="1"/></svg></div>
                <span class="rp-tag">01 &bull; Build</span>
                <h3>Civil Construction</h3>
                <p>Residential, commercial, and institutional building works delivered with disciplined site coordination and finishing standards.</p>
                <ul class="rp-checklist">
                    <li id="structural">Structural &amp; concrete works</li>
                    <li>Masonry and finishing packages</li>
                    <li>Site execution coordination</li>
                </ul>
            </article>

            <article class="rp-card rp-card-pad" id="infrastructure">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M4 19h16"/><path d="M4 15h16"/><path d="M6 15V9a6 6 0 0 1 12 0v6"/><path d="M12 3v12"/></svg></div>
                <span class="rp-tag">02 &bull; Connect</span>
                <h3>Infrastructure Development</h3>
                <p>Roads, utility corridors, and campus infrastructure planned and built for growing communities and business districts.</p>
                <ul class="rp-checklist">
                    <li>Roads and paved networks</li>
                    <li>Drainage and utility coordination</li>
                    <li>Public realm improvements</li>
                </ul>
            </article>

            <article class="rp-card rp-card-pad" id="design">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20h20"/><path d="M6 16 18 4l2 2L8 18l-4 1 1-4z"/></svg></div>
                <span class="rp-tag">03 &bull; Design</span>
                <h3>Engineering &amp; Design</h3>
                <p>Technical design coordination turning site briefs into buildable, code-aligned structural and architectural packages.</p>
                <ul class="rp-checklist">
                    <li id="planning">Project planning &amp; feasibility</li>
                    <li id="technical">Technical &amp; structural consulting</li>
                    <li>Permit-ready documentation</li>
                </ul>
            </article>

            <article class="rp-card rp-card-pad" id="industrial">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M2 20a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8l-7 5V8l-7 5V4a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"/></svg></div>
                <span class="rp-tag">04 &bull; Industry</span>
                <h3>Industrial Construction</h3>
                <p>High-load facilities engineered for manufacturing plants, warehousing campuses, and logistics operations.</p>
                <ul class="rp-checklist">
                    <li>Industrial sheds &amp; pre-engineered frames</li>
                    <li>Heavy-duty flooring &amp; loading bays</li>
                    <li>Facility expansion packages</li>
                </ul>
            </article>

            <article class="rp-card rp-card-pad" id="management">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/><path d="m9 14 2 2 4-4"/></svg></div>
                <span class="rp-tag">05 &bull; Deliver</span>
                <h3>Project Management</h3>
                <p>Practical oversight across scope, procurement, schedule milestones, cost controls, and client reporting.</p>
                <ul class="rp-checklist">
                    <li id="quality">Quality control &amp; batch audits</li>
                    <li id="safety">Site safety management</li>
                    <li>Commissioning &amp; handover packs</li>
                </ul>
            </article>

            <article class="rp-card rp-card-pad" id="commercial">
                <div class="rp-icon-box"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"><path d="M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18Z"/><path d="M10 6h4M10 10h4M10 14h4M10 18h4"/></svg></div>
                <span class="rp-tag">06 &bull; Develop</span>
                <h3>Commercial &amp; Aftercare</h3>
                <p>Corporate complexes, retail environments, and lifecycle upgrades built around durability and adaptability.</p>
                <ul class="rp-checklist">
                    <li>Office, retail &amp; mixed-use builds</li>
                    <li id="renovation">Renovation &amp; fit-out coordination</li>
                    <li id="maintenance">Preventive maintenance support</li>
                </ul>
            </article>
        </div>
    </section>

    <section class="rp-cta">
        <div>
            <h2>Let&rsquo;s Plan Your Next Build.</h2>
            <p>Review our completed portfolio or sign in to the REKON portal to browse architecture plans and book your consultation.</p>
        </div>
        <div class="rp-cta-actions">
            <a class="rp-btn rp-btn-white" href="<%= ResolveUrl("~/Projects.aspx") %>">View Projects &rarr;</a>
            <a class="rp-btn rp-btn-ghost" href="<%= ResolveUrl("~/Register.aspx") %>">Get Started</a>
        </div>
    </section>

</asp:Content>