<%@ Page Title="Customer Dashboard" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MyApplication01.CustomerDashboard" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .cust-table-wrap { width: 100%; overflow-x: auto; }
        .cust-table { width: 100%; border-collapse: collapse; min-width: 660px; font-size: 13px; }
        .cust-table th {
            text-align: left;
            padding: 11px 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .cust-table td {
            padding: 12px;
            border-bottom: 1px solid #edf2ef;
            color: #34554c;
            vertical-align: middle;
        }
        .cust-table tbody tr:hover { background: #f9fcfb; }
        .cust-sub { display: block; font-size: 11.5px; color: var(--rk-muted); margin-top: 2px; }
        .cust-inv-link { font-size: 12px; font-weight: 700; color: var(--rk-primary); text-decoration: none; }
        .cust-inv-link:hover { text-decoration: underline; }

        .cust-feat-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; }
        .cust-proj-card {
            border: 1px solid #e2ece9;
            border-radius: 12px;
            overflow: hidden;
            background: #fbfdfd;
            display: flex;
            flex-direction: column;
            transition: border-color 0.15s, transform 0.15s;
        }
        .cust-proj-card:hover { border-color: var(--rk-emerald); transform: translateY(-2px); }
        .cust-proj-img { position: relative; height: 145px; background: #e8f0ee; overflow: hidden; }
        .cust-proj-img img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .cust-proj-cat {
            position: absolute;
            top: 10px;
            left: 10px;
            padding: 3px 9px;
            border-radius: 6px;
            font-size: 10.5px;
            font-weight: 800;
            text-transform: uppercase;
            background: rgba(3, 47, 53, 0.88);
            color: #6ee7b7;
        }
        .cust-proj-body { padding: 14px; display: flex; flex-direction: column; gap: 6px; flex: 1; }
        .cust-proj-body h3 { margin: 0; font-size: 15px; color: var(--rk-side-bg); }
        .cust-proj-specs { font-size: 11.5px; color: var(--rk-muted); }
        .cust-proj-foot {
            margin-top: auto;
            padding-top: 10px;
            border-top: 1px solid #e8f0ed;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12.5px;
        }
        .cust-proj-fee { font-weight: 800; color: #057a55; }
        .cust-notice {
            display: none;
            padding: 10px 14px;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 14px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #991b1b;
        }
        @media (max-width: 980px) { .cust-feat-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @media (max-width: 640px) { .cust-feat-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="DashboardContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO BANNER -->
    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Customer Portal &bull; REKON Construction</div>
            <h1>Welcome back, <%: CustomerDisplayName %></h1>
            <p>Browse architectural blueprints, track your project bookings and GST invoices, and manage your construction cart from one place.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">Browse Architecture Store</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Customer/MyBookings.aspx") %>">My Bookings &amp; Refunds</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Cart.aspx") %>">Cart &amp; Checkout</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Profile.aspx") %>">My Profile</a>
            </div>
        </div>
    </section>

    <div id="custNotice" class="cust-notice"></div>

    <!-- 2. LIVE KPI CARDS -->
    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Active Bookings</div>
            <div class="rk-kpi-val" id="kpiActiveBookings">--</div>
            <div class="rk-kpi-sub" id="kpiTotalBookingsSub">Pending construction confirmation</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">In Construction</div>
            <div class="rk-kpi-val" id="kpiConfirmed">--</div>
            <div class="rk-kpi-sub">Proceeded with fee adjusted</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Booking Fees Paid</div>
            <div class="rk-kpi-val" id="kpiFeesPaid">--</div>
            <div class="rk-kpi-sub" id="kpiCancelledSub">Across all recorded bookings</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Cart Summary</div>
            <div class="rk-kpi-val" id="kpiCartCount">--</div>
            <div class="rk-kpi-sub" id="kpiCartSub">Items ready for checkout</div>
        </article>
    </section>

    <!-- 3. RECENT BOOKINGS -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Recent Project Bookings</h2>
                <p>Latest bookings linked to your account with direct GST invoice access</p>
            </div>
            <div style="display:flex;gap:8px;flex-wrap:wrap;">
                <button type="button" class="rk-portal-btn-outline" id="btnCustRefresh">Refresh</button>
                <a class="rk-portal-btn" href="<%= ResolveUrl("~/Customer/MyBookings.aspx") %>">Manage All &rarr;</a>
            </div>
        </div>

        <div class="cust-table-wrap">
            <table class="cust-table">
                <thead>
                    <tr>
                        <th>Booking</th>
                        <th>Project</th>
                        <th>Est. Cost</th>
                        <th>Fee Paid</th>
                        <th>Status</th>
                        <th>Booked On</th>
                        <th>Invoice</th>
                    </tr>
                </thead>
                <tbody id="custBookingsBody">
                    <tr><td colspan="7" class="rk-empty">Loading your bookings...</td></tr>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 4. FEATURED ARCHITECTURE PROJECTS -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Featured Architecture Blueprints</h2>
                <p>Popular ready-to-book designs from the REKON catalog</p>
            </div>
            <a class="rk-portal-btn-outline" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">Open Full Store &rarr;</a>
        </div>
        <div class="cust-feat-grid" id="custFeaturedGrid">
            <div class="rk-empty">Loading featured projects...</div>
        </div>
    </section>

    <!-- 5. ACCOUNT SHORTCUT TILES -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Account Shortcuts</h2>
                <p>Manage billing details, pending orders, and project bookings</p>
            </div>
        </div>
        <div class="rk-tile-grid">
            <a class="rk-tile" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">
                <h3>Architecture Store</h3>
                <p>Filter blueprints across sectors, estimate EMIs, and add bookings to your cart.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Customer/MyBookings.aspx") %>">
                <h3>Bookings &amp; Refunds</h3>
                <p>Proceed to construction with fee adjustment or cancel for a partial refund.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Cart.aspx") %>">
                <h3>Cart &amp; Checkout</h3>
                <p>Apply coupon codes, preview GST (CGST/SGST or IGST), and generate tax invoices.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Profile.aspx") %>">
                <h3>My Profile</h3>
                <p>Keep your contact information and billing state up to date for accurate GST calculation.</p>
            </a>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var portalUrl = "<%= ResolveUrl("~/Customer/Dashboard.aspx/GetPortalData") %>";
            var invoiceBaseUrl = "<%= ResolveUrl("~/Invoice.aspx?id=") %>";
            var storeUrl = "<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>";
            var appRoot = "<%= ResolveUrl("~/") %>";
            var fallbackImg = "https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=900&q=80";

            function resolveImg(raw) {
                if (!raw) return fallbackImg;
                if (raw.indexOf("~/") === 0) return appRoot + raw.substring(2);
                return raw;
            }

            function renderBookings(rows) {
                var $body = $("#custBookingsBody").empty();
                if (!rows || rows.length === 0) {
                    $body.html('<tr><td colspan="7" class="rk-empty">No bookings yet. Browse the Architecture Store to book your first design.</td></tr>');
                    return;
                }

                rows.forEach(function (b) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>").text("#" + b.BookingId));

                    var $proj = $("<td></td>")
                        .append($("<strong></strong>").text(b.ProjectTitle))
                        .append($("<span class='cust-sub'></span>").text(b.CategoryName || "-"));
                    $tr.append($proj);

                    $tr.append($("<td></td>").text(b.EstimatedCostShort));
                    $tr.append($("<td></td>").append($("<strong></strong>").text(b.BookingFeeFormatted)));

                    var $pill = $("<span class='rk-pill'></span>")
                        .addClass(b.StatusClass || "rk-pill-slate")
                        .text(b.StatusLabel || b.Status);
                    $tr.append($("<td></td>").append($pill));

                    $tr.append($("<td></td>").text(b.CreatedAt));

                    var $invCell = $("<td></td>");
                    if (b.InvoiceId > 0) {
                        $invCell.append($("<a class='cust-inv-link'></a>").attr("href", invoiceBaseUrl + encodeURIComponent(b.InvoiceId)).text("View Invoice"));
                    } else {
                        $invCell.text("-");
                    }
                    $tr.append($invCell);
                    $body.append($tr);
                });
            }

            function renderFeatured(projects) {
                var $grid = $("#custFeaturedGrid").empty();
                if (!projects || projects.length === 0) {
                    $grid.html('<div class="rk-empty">No projects currently listed in the store.</div>');
                    return;
                }

                projects.forEach(function (p) {
                    var $card = $("<article class='cust-proj-card'></article>");
                    var $imgWrap = $("<div class='cust-proj-img'></div>");
                    var $img = $("<img>").attr("src", resolveImg(p.ImageUrl)).attr("alt", p.Title);
                    $img.on("error", function () { this.onerror = null; this.src = fallbackImg; });
                    $imgWrap.append($img, $("<span class='cust-proj-cat'></span>").text(p.CategoryName));

                    var $body = $("<div class='cust-proj-body'></div>")
                        .append($("<h3></h3>").text(p.Title))
                        .append($("<div class='cust-proj-specs'></div>").text(
                            (p.AreaSpec ? p.AreaSpec + " \u2022 " : "") +
                            (p.DurationMonths > 0 ? p.DurationMonths + " mo \u2022 " : "") +
                            (p.LocationScope || "")
                        ));

                    var $foot = $("<div class='cust-proj-foot'></div>")
                        .append($("<span class='cust-proj-fee'></span>").text(p.BookingFeeFormatted + " fee"))
                        .append($("<a class='cust-inv-link'></a>").attr("href", storeUrl).text("Explore \u2192"));

                    $body.append($foot);
                    $card.append($imgWrap, $body);
                    $grid.append($card);
                });
            }

            function loadPortal() {
                $("#custNotice").hide();
                $.ajax({
                    type: "POST",
                    url: portalUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: "{}",
                    success: function (res) {
                        var payload = res && res.d;
                        if (!payload || !payload.Success) {
                            $("#custNotice").text((payload && payload.Message) || "Could not load portal data.").show();
                            return;
                        }

                        var d = payload.Data;
                        $("#kpiActiveBookings").text(d.ActiveBookings);
                        $("#kpiTotalBookingsSub").text(d.TotalBookings + " total bookings on record");
                        $("#kpiConfirmed").text(d.ConfirmedProjects);
                        $("#kpiFeesPaid").text(d.TotalBookingFeesFormatted);
                        $("#kpiCancelledSub").text(d.CancelledBookings + " cancelled / refunded");
                        $("#kpiCartCount").text(d.CartItemCount);
                        $("#kpiCartSub").text(d.CartItemCount > 0 ? "Subtotal: " + d.CartSubtotalFormatted : "Your cart is empty");

                        renderBookings(d.RecentBookings);
                        renderFeatured(d.FeaturedProjects);
                    },
                    error: function (xhr) {
                        $("#custNotice").text("HTTP " + xhr.status + ": Failed to load customer dashboard.").show();
                    }
                });
            }

            $("#btnCustRefresh").on("click", loadPortal);
            loadPortal();
        });
    </script>
</asp:Content>