<%@ Page Title="Projects" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Projects.aspx.cs" Inherits="MyApplication01.Projects" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .prj-toolbar {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 14px;
            margin-bottom: 24px;
            background: var(--rp-surface);
            border: 1px solid var(--rp-border);
            border-radius: 12px;
            padding: 14px 16px;
            box-shadow: var(--rp-shadow);
        }
        .prj-pills { display: flex; flex-wrap: wrap; gap: 8px; }
        .prj-filter-btn {
            height: 36px;
            padding: 0 15px;
            border-radius: 999px;
            border: 1px solid #cbd9d5;
            background: #ffffff;
            color: var(--rp-text);
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.16s ease;
        }
        .prj-filter-btn:hover { border-color: var(--rp-emerald); color: var(--rp-primary); }
        .prj-filter-btn.active { background: var(--rp-deep); border-color: var(--rp-deep); color: #ffffff; }
        .prj-search {
            height: 36px;
            min-width: 220px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rp-text);
            outline: none;
        }
        .prj-search:focus { border-color: var(--rp-emerald); }
        .prj-meta-row {
            display: flex;
            flex-wrap: wrap;
            gap: 8px 14px;
            color: var(--rp-muted);
            font-size: 12px;
            font-weight: 600;
            margin-top: 14px;
            padding-top: 12px;
            border-top: 1px solid #edf2ef;
        }
        @media (max-width: 680px) { .prj-search { width: 100%; min-width: 0; } }
    </style>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rp-hero" id="highlights">
        <div class="rp-hero-content">
            <span class="rp-pill"><span class="rp-pill-dot"></span> Our Portfolio &bull; Built to Last</span>
            <h1>Projects That Shape<br /><span>Tomorrow.</span></h1>
            <p>Explore active and completed REKON Construction developments across residential, commercial, industrial, and infrastructure sectors.</p>
            <div class="rp-btn-row">
                <a href="#gallery" class="rp-btn rp-btn-primary">Browse Gallery &darr;</a>
                <a href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>" class="rp-btn rp-btn-ghost">Open Architecture Store</a>
            </div>
        </div>
    </section>

    <section class="rp-stats-band">
        <div class="rp-stat"><strong>120+</strong><span>Projects Delivered</span></div>
        <div class="rp-stat"><strong>18+</strong><span>Years of Experience</span></div>
        <div class="rp-stat"><strong>12+</strong><span>Operational Regions</span></div>
        <div class="rp-stat"><strong>04</strong><span>Core Sectors</span></div>
    </section>

    <!-- Hidden anchor targets for mega-menu category links -->
    <span id="residential"></span>
    <span id="commercial"></span>
    <span id="industrial"></span>
    <span id="infrastructure"></span>
    <span id="institutional"></span>
    <span id="interior"></span>

    <section class="rp-section" id="gallery">
        <div class="rp-section-head">
            <div class="rp-section-head-copy">
                <span class="rp-kicker">Selected Work</span>
                <h2>Featured Projects</h2>
                <p>Filter live projects by sector or search by title and location.</p>
            </div>
        </div>

        <div class="prj-toolbar">
            <div class="prj-pills" id="prjFilterPills">
                <button type="button" class="prj-filter-btn active" data-filter="all">All Sectors</button>
                <button type="button" class="prj-filter-btn" data-filter="residential">Residential</button>
                <button type="button" class="prj-filter-btn" data-filter="commercial">Commercial</button>
                <button type="button" class="prj-filter-btn" data-filter="industrial">Industrial</button>
                <button type="button" class="prj-filter-btn" data-filter="infrastructure">Infrastructure</button>
                <button type="button" class="prj-filter-btn" data-filter="institutional">Institutional</button>
                <button type="button" class="prj-filter-btn" data-filter="interior">Interior</button>
            </div>
            <input type="text" id="prjSearchInput" class="prj-search" placeholder="Search project or city..." />
        </div>

        <asp:Panel ID="pnlNoProjects" runat="server" Visible="false" CssClass="rp-empty">
            No projects are published yet. Add projects in the Admin panel to display them here automatically.
        </asp:Panel>

        <div id="prjNoMatches" class="rp-empty" style="display:none;">
            No projects match the selected sector or search query.
        </div>

        <div class="rp-grid-3" id="prjGrid">
            <asp:Repeater ID="rptProjects" runat="server">
                <ItemTemplate>
                    <article class="rp-card prj-card"
                             data-category='<%# Server.HtmlEncode((Convert.ToString(Eval("Category")) ?? "").ToLowerInvariant()) %>'
                             data-search='<%# Server.HtmlEncode(((Convert.ToString(Eval("ProjectName")) ?? "") + " " + (Convert.ToString(Eval("Location")) ?? "") + " " + (Convert.ToString(Eval("Category")) ?? "")).ToLowerInvariant()) %>'>
                        <div class="rp-card-img-wrap">
                            <img src='<%# Server.HtmlEncode(ResolveProjectImage(Eval("ImageUrl"), Eval("FallbackImageUrl"))) %>'
                                 alt='<%# Server.HtmlEncode(Convert.ToString(Eval("ProjectName"))) %>'
                                 loading="lazy"
                                 data-fallback='<%# Server.HtmlEncode(Convert.ToString(Eval("FallbackImageUrl"))) %>'
                                 onerror="this.onerror=null;this.src=this.getAttribute('data-fallback');" />
                            <span class="rp-card-badge"><%# Server.HtmlEncode(Convert.ToString(Eval("Category"))) %></span>
                        </div>
                        <div class="rp-card-body">
                            <h3><%# Server.HtmlEncode(Convert.ToString(Eval("ProjectName"))) %></h3>
                            <p><%# Server.HtmlEncode(Convert.ToString(Eval("Description"))) %></p>
                            <div class="prj-meta-row">
                                <span>&#8982; <%# Server.HtmlEncode(Convert.ToString(Eval("Location"))) %></span>
                                <span>&#9719; <%# Server.HtmlEncode(Convert.ToString(Eval("Year"))) %></span>
                            </div>
                        </div>
                    </article>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </section>

    <section class="rp-cta">
        <div>
            <h2>Have a Project in Mind?</h2>
            <p>Explore our architecture store to book a blueprint, or connect with our team through your REKON portal.</p>
        </div>
        <div class="rp-cta-actions">
            <a class="rp-btn rp-btn-white" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">Browse Blueprints &rarr;</a>
            <a class="rp-btn rp-btn-ghost" href="<%= ResolveUrl("~/Careers.aspx") %>">Meet the Team</a>
        </div>
    </section>

    <script type="text/javascript">
(function() {
    var activeFilter = "all";
    var pills = document.querySelectorAll("#prjFilterPills .prj-filter-btn");
    var searchInput = document.getElementById("prjSearchInput");
    var cards = document.querySelectorAll("#prjGrid .prj-card");
    var noMatches = document.getElementById("prjNoMatches");

    function applyFilter() {
        var query = (searchInput && searchInput.value ? searchInput.value : "").toLowerCase().trim();
        var visible = 0;

        for (var i = 0; i < cards.length; i++) {
            var cat = cards[i].getAttribute("data-category") || "";
            var hay = cards[i].getAttribute("data-search") || "";
            var matchCat = (activeFilter === "all") || (cat.indexOf(activeFilter) > -1);
            var matchTxt = (!query) || (hay.indexOf(query) > -1);
            var show = matchCat && matchTxt;
            cards[i].style.display = show ? "" : "none";
            if (show) visible++;
        }

        if (noMatches) {
            noMatches.style.display = (cards.length > 0 && visible === 0) ? "block" : "none";
        }
    }

    function selectFilter(filterVal) {
        activeFilter = filterVal || "all";
        for (var i = 0; i < pills.length; i++) {
            pills[i].classList.toggle("active", pills[i].getAttribute("data-filter") === activeFilter);
        }
        applyFilter();
    }

    for (var i = 0; i < pills.length; i++) {
        pills[i].addEventListener("click", function() {
            selectFilter(this.getAttribute("data-filter"));
        });
    }

    if (searchInput) {
        searchInput.addEventListener("input", applyFilter);
        searchInput.addEventListener("keydown", function(e) {
            if (e.key === "Enter") e.preventDefault();
        });
    }

    // Honor mega-menu hash links like Projects.aspx#commercial
    function syncFromHash() {
        var hash = (window.location.hash || "").replace("#", "").toLowerCase();
        var known = ["residential", "commercial", "industrial", "infrastructure", "institutional", "interior"];
        if (known.indexOf(hash) > -1) {
            selectFilter(hash);
            var gallery = document.getElementById("gallery");
            if (gallery) gallery.scrollIntoView({ behavior: "smooth" });
        }
    }

    window.addEventListener("hashchange", syncFromHash);
    syncFromHash();
        })();
    </script>
</asp:Content>