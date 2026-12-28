<%@ Page Title="Agent Dashboard" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MyApplication01.Agent.Dashboard" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .agt-sub-banner {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-left: 5px solid var(--rk-emerald);
            border-radius: var(--rk-radius);
            padding: 18px 22px;
            margin-bottom: 20px;
            box-shadow: var(--rk-shadow);
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
        }
        .agt-sub-banner.no-plan {
            border-left-color: #d97706;
            background: #fffbeb;
            border-color: #fde68a;
        }
        .agt-sub-meta h3 { margin: 0 0 5px; font-size: 16.5px; color: var(--rk-side-bg); display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .agt-sub-meta p { margin: 0; font-size: 12.5px; color: var(--rk-muted); }
        .agt-sub-meter { min-width: 220px; flex: 0 1 270px; }
        .agt-sub-meter-top { display: flex; justify-content: space-between; font-size: 12px; font-weight: 700; color: var(--rk-side-bg); margin-bottom: 6px; }

        .agt-pipe-list { display: flex; flex-direction: column; gap: 13px; }
        .agt-pipe-row { display: flex; flex-direction: column; gap: 5px; }
        .agt-pipe-top { display: flex; justify-content: space-between; align-items: center; font-size: 12.5px; }
        .agt-pipe-count { font-weight: 700; color: var(--rk-side-bg); }

        .agt-open-list { display: flex; flex-direction: column; gap: 11px; }
        .agt-open-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            padding: 12px 14px;
            border: 1px solid #e6efec;
            border-radius: 10px;
            background: #fbfdfd;
            text-decoration: none;
            color: inherit;
            transition: border-color 0.15s, background 0.15s;
        }
        .agt-open-item:hover { border-color: var(--rk-emerald); background: #f2fbf8; }
        .agt-open-title { font-size: 13.5px; font-weight: 700; color: var(--rk-side-bg); margin-bottom: 2px; }
        .agt-open-meta { font-size: 11.5px; color: var(--rk-muted); }
        .agt-open-right { text-align: right; flex-shrink: 0; }
        .agt-open-val { font-size: 13px; font-weight: 800; color: #057a55; display: block; }
        .agt-open-cta { font-size: 11px; font-weight: 700; color: var(--rk-primary); }

        .agt-table-wrap { width: 100%; overflow-x: auto; }
        .agt-table { width: 100%; border-collapse: collapse; min-width: 680px; font-size: 13px; }
        .agt-table th {
            text-align: left;
            padding: 11px 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .agt-table td {
            padding: 12px;
            border-bottom: 1px solid #edf2ef;
            color: #34554c;
            vertical-align: middle;
        }
        .agt-table tbody tr:hover { background: #f9fcfb; }
        .agt-sub { display: block; font-size: 11.5px; color: var(--rk-muted); margin-top: 2px; }
        .agt-inv-link { font-size: 12px; font-weight: 700; color: var(--rk-primary); text-decoration: none; }
        .agt-inv-link:hover { text-decoration: underline; }
        .agt-notice {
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
        .agt-kpi-row { display: flex; justify-content: space-between; align-items: baseline; gap: 8px; }
        #btnAgtRefresh:disabled { opacity: 0.6; cursor: not-allowed; }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO BANNER -->
    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Agent / Broker Portal &bull; Live Partner Hub</div>
            <h1>Welcome back, <asp:Label ID="lblAgentName" runat="server" Text="Partner" /></h1>
            <p>Track your SaaS lead quota, follow up on claimed customer inquiries, and manage architecture bookings from one unified workspace.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>">Claim Open Leads &rarr;</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/MyLeads.aspx") %>">My Claimed Leads</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>">Memberships (SaaS)</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Profile.aspx") %>">Broker Profile</a>
            </div>
        </div>
    </section>

    <div id="agtNotice" class="agt-notice"></div>

    <!-- 2. ACTIVE MEMBERSHIP & QUOTA STRIP -->
    <section id="agtSubBanner" class="agt-sub-banner">
        <div class="agt-sub-meta">
            <h3>
                <span id="agtSubTitle">Checking membership plan...</span>
                <span id="agtAutoPayPill" class="rk-pill rk-pill-slate" style="display:none;">Auto-Pay</span>
            </h3>
            <p id="agtSubDetails">Loading subscription status and monthly renewal details...</p>
        </div>
        <div class="agt-sub-meter">
            <div class="agt-sub-meter-top">
                <span>Monthly Lead Quota</span>
                <span id="agtQuotaText">0 / 0</span>
            </div>
            <div class="rk-progress-track">
                <div class="rk-progress-fill" id="agtQuotaBar" style="width: 0%;"></div>
            </div>
        </div>
        <a id="agtSubAction" class="rk-portal-btn" href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>">Manage Plan</a>
    </section>

    <!-- 3. FOUR LIVE KPI CARDS -->
    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Remaining Lead Clicks</div>
            <div class="agt-kpi-row">
                <div class="rk-kpi-val" id="agtRemainingLeads">--</div>
                <span class="rk-pill rk-pill-green" id="agtQuotaPctPill">--%</span>
            </div>
            <div class="rk-kpi-sub" id="agtRemainingSub">Available this billing month</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Open Marketplace Leads</div>
            <div class="rk-kpi-val" id="agtOpenLeads">--</div>
            <div class="rk-kpi-sub">Unassigned customer inquiries ready to claim</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Claimed Leads</div>
            <div class="agt-kpi-row">
                <div class="rk-kpi-val" id="agtClaimedLeads">--</div>
                <span class="rk-pill rk-pill-blue" id="agtConvPill">--% conv</span>
            </div>
            <div class="rk-kpi-sub" id="agtConvertedSub">Total assigned to your account</div>
        </article>

        <article class="rk-kpi">
            <div class="rk-kpi-label">Bookings &amp; Cart</div>
            <div class="rk-kpi-val" id="agtActiveBookings">--</div>
            <div class="rk-kpi-sub" id="agtBookingCartSub">Loading booking &amp; cart totals...</div>
        </article>
    </section>

    <!-- 4. LEAD PIPELINE BREAKDOWN + OPEN MARKETPLACE PREVIEW -->
    <section class="rk-split-grid">
        <div class="rk-panel" style="margin-bottom:0;">
            <div class="rk-panel-head">
                <div>
                    <h2>Lead Pipeline Breakdown</h2>
                    <p>Distribution of your claimed leads across follow-up stages</p>
                </div>
                <a class="agt-inv-link" href="<%= ResolveUrl("~/Agent/MyLeads.aspx") %>">Update Leads &rarr;</a>
            </div>
            <div class="agt-pipe-list" id="agtPipelineList">
                <div class="rk-empty">Loading pipeline...</div>
            </div>
        </div>

        <div class="rk-panel" style="margin-bottom:0;">
            <div class="rk-panel-head">
                <div>
                    <h2>Open Marketplace Preview</h2>
                    <p>Latest unassigned customer project leads</p>
                </div>
                <a class="agt-inv-link" href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>">View All &rarr;</a>
            </div>
            <div class="agt-open-list" id="agtOpenPreviewList">
                <div class="rk-empty">Loading open leads...</div>
            </div>
        </div>
    </section>

    <!-- 5. RECENT CLAIMED LEADS TABLE -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Recent Claimed Leads</h2>
                <p>Latest unlocked customer contacts assigned to your account</p>
            </div>
            <div style="display:flex;gap:8px;flex-wrap:wrap;">
                <button type="button" class="rk-portal-btn-outline" id="btnAgtRefresh">Refresh</button>
                <a class="rk-portal-btn" href="<%= ResolveUrl("~/Agent/MyLeads.aspx") %>">Manage All Leads &rarr;</a>
            </div>
        </div>

        <div class="agt-table-wrap">
            <table class="agt-table">
                <thead>
                    <tr>
                        <th>Lead</th>
                        <th>Project</th>
                        <th>Customer (Unlocked)</th>
                        <th>Location</th>
                        <th>Est. Value</th>
                        <th>Status</th>
                        <th>Claimed On</th>
                    </tr>
                </thead>
                <tbody id="agtClaimedBody">
                    <tr><td colspan="7" class="rk-empty">Loading claimed leads...</td></tr>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 6. RECENT PROJECT BOOKINGS TABLE -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Recent Project Bookings</h2>
                <p id="agtBookingTotalsLine">Architecture bookings linked to this partner account</p>
            </div>
            <a class="rk-portal-btn-outline" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">+ Book Project</a>
        </div>

        <div class="agt-table-wrap">
            <table class="agt-table">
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
                <tbody id="agtBookingsBody">
                    <tr><td colspan="7" class="rk-empty">Loading bookings...</td></tr>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 7. BROKER OPERATIONS SHORTCUTS -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Broker Operations</h2>
                <p>Quick shortcuts across SaaS plans, leads, and shared project tools</p>
            </div>
        </div>
        <div class="rk-tile-grid">
            <a class="rk-tile" href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>">
                <h3>Memberships (SaaS)</h3>
                <p>Upgrade between Basic, Gold, and Elite plans or toggle Auto-Pay renewal.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>">
                <h3>Lead Marketplace</h3>
                <p>Browse unassigned verified inquiries and claim leads with 1 click.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">
                <h3>Architecture Store</h3>
                <p>Browse blueprints and add project bookings directly to your cart.</p>
            </a>
            <a class="rk-tile" href="<%= ResolveUrl("~/Cart.aspx") %>">
                <h3>Cart &amp; Checkout</h3>
                <p>Apply agent coupons (e.g., <code>AGENT15</code>) and download GST invoices.</p>
            </a>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var agentUrl = "<%= ResolveUrl("~/Agent/Dashboard.aspx/GetAgentPortalData") %>";
            var invoiceBaseUrl = "<%= ResolveUrl("~/Invoice.aspx?id=") %>";
            var marketplaceUrl = "<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>";
            var membershipsUrl = "<%= ResolveUrl("~/Agent/Memberships.aspx") %>";
            var hasLoadedOnce = false;

            function renderMembership(mem) {
                var $banner = $("#agtSubBanner");
                var $pill = $("#agtAutoPayPill");
                var $btn = $("#agtSubAction");

                if (!mem || !mem.HasActivePlan) {
                    $banner.addClass("no-plan");
                    $("#agtSubTitle").text("No Active Membership Plan");
                    $("#agtSubDetails").text("Subscribe to Basic, Gold, or Elite to unlock monthly lead claims.");
                    $pill.hide();
                    $btn.attr("href", membershipsUrl).text("View Plans \u2192");
                    $("#agtQuotaText").text("0 / 0");
                    $("#agtQuotaBar").css("width", "0%");
                    return;
                }

                $banner.removeClass("no-plan");
                var planLabel = mem.PlanName + (mem.BillingMonths > 0 ? " (" + mem.BillingMonths + " Months)" : "");
                $("#agtSubTitle").text("Active Plan: " + planLabel);
                $("#agtSubDetails").text(
                    "Valid until: " + mem.ValidUntilDisplay +
                    " \u2022 " + mem.RemainingLeads + " lead claim(s) remaining this month"
                );
                $pill.attr("class", "rk-pill " + (mem.AutoRenew ? "rk-pill-green" : "rk-pill-slate"))
                    .text(mem.AutoRenew ? "Auto-Pay ON" : "Auto-Pay OFF")
                    .show();
                $btn.attr("href", membershipsUrl).text("Manage Plan");
                $("#agtQuotaText").text(mem.UsedThisMonth + " / " + mem.MonthlyLeadLimit);
                $("#agtQuotaBar").css("width", mem.UsagePercent + "%");
            }

            function renderPipeline(stages) {
                var $wrap = $("#agtPipelineList").empty();
                if (!stages || stages.length === 0) {
                    $wrap.html('<div class="rk-empty">No pipeline stages available.</div>');
                    return;
                }

                stages.forEach(function (st) {
                    var $row = $("<div class='agt-pipe-row'></div>");
                    var $top = $("<div class='agt-pipe-top'></div>")
                        .append($("<span class='rk-pill'></span>").addClass(st.PillClass || "rk-pill-slate").text(st.Label))
                        .append($("<span class='agt-pipe-count'></span>").text(st.Count + " (" + st.Percent + "%)"));
                    var $track = $("<div class='rk-progress-track'></div>")
                        .append($("<div class='rk-progress-fill'></div>").css("width", st.Percent + "%"));
                    $row.append($top, $track);
                    $wrap.append($row);
                });
            }

            function renderOpenPreview(leads) {
                var $wrap = $("#agtOpenPreviewList").empty();
                if (!leads || leads.length === 0) {
                    $wrap.html('<div class="rk-empty">No unassigned leads waiting right now.</div>');
                    return;
                }

                leads.forEach(function (l) {
                    var $item = $("<a class='agt-open-item'></a>").attr("href", marketplaceUrl);
                    var $left = $("<div></div>")
                        .append($("<div class='agt-open-title'></div>").text(l.ProjectTitle))
                        .append($("<div class='agt-open-meta'></div>").text(
                            l.CategoryName + " \u2022 " + l.Location + " \u2022 " + l.PostedAt
                        ));
                    var $right = $("<div class='agt-open-right'></div>")
                        .append($("<span class='agt-open-val'></span>").text(l.EstimatedValueShort))
                        .append($("<span class='agt-open-cta'></span>").text("Review & Claim \u2192"));
                    $item.append($left, $right);
                    $wrap.append($item);
                });
            }

            function renderClaimedLeads(rows) {
                var $body = $("#agtClaimedBody").empty();
                if (!rows || rows.length === 0) {
                    $body.html('<tr><td colspan="7" class="rk-empty">You haven\u2019t claimed any leads yet. Open the Lead Marketplace to unlock verified contacts.</td></tr>');
                    return;
                }

                rows.forEach(function (l) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>").text("#" + l.LeadId));
                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(l.ProjectTitle))
                        .append($("<span class='agt-sub'></span>").text(l.CategoryName)));
                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(l.CustomerName))
                        .append($("<span class='agt-sub'></span>").text(l.CustomerPhone)));
                    $tr.append($("<td></td>").text(l.Location));
                    $tr.append($("<td></td>").text(l.EstimatedValueShort));
                    $tr.append($("<td></td>").append(
                        $("<span class='rk-pill'></span>")
                            .addClass(l.StatusPillClass || "rk-pill-slate")
                            .text(l.LeadStatus)
                    ));
                    $tr.append($("<td></td>").text(l.AssignedAt));
                    $body.append($tr);
                });
            }

            function renderBookings(rows) {
                var $body = $("#agtBookingsBody").empty();
                if (!rows || rows.length === 0) {
                    $body.html('<tr><td colspan="7" class="rk-empty">No project bookings on this account yet. Visit the Architecture Store to book a project.</td></tr>');
                    return;
                }

                rows.forEach(function (b) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>").text("#" + b.BookingId));
                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(b.ProjectTitle))
                        .append($("<span class='agt-sub'></span>").text(b.CategoryName || "-")));
                    $tr.append($("<td></td>").text(b.EstimatedCostShort));
                    $tr.append($("<td></td>").append($("<strong></strong>").text(b.BookingFeeFormatted)));
                    $tr.append($("<td></td>").append(
                        $("<span class='rk-pill'></span>")
                            .addClass(b.StatusClass || "rk-pill-slate")
                            .text(b.StatusLabel || b.Status)
                    ));
                    $tr.append($("<td></td>").text(b.CreatedAt));

                    var $invCell = $("<td></td>");
                    if (b.InvoiceId > 0) {
                        $invCell.append(
                            $("<a class='agt-inv-link'></a>")
                                .attr("href", invoiceBaseUrl + encodeURIComponent(b.InvoiceId))
                                .text("View Invoice")
                        );
                    } else {
                        $invCell.text("-");
                    }
                    $tr.append($invCell);
                    $body.append($tr);
                });
            }

            function handleLoadFailure(message) {
                $("#agtNotice").text(message).show();
                if (!hasLoadedOnce) {
                    $("#agtPipelineList").html('<div class="rk-empty">Unable to load pipeline.</div>');
                    $("#agtOpenPreviewList").html('<div class="rk-empty">Unable to load open leads.</div>');
                    $("#agtClaimedBody").html('<tr><td colspan="7" class="rk-empty">Unable to load claimed leads.</td></tr>');
                    $("#agtBookingsBody").html('<tr><td colspan="7" class="rk-empty">Unable to load bookings.</td></tr>');
                }
            }

            function loadAgentPortal() {
                var $btn = $("#btnAgtRefresh");
                $("#agtNotice").hide();
                $btn.prop("disabled", true).text("Refreshing...");

                $.ajax({
                    type: "POST",
                    url: agentUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: "{}",
                    success: function (res) {
                        var payload = res && res.d;
                        if (!payload || !payload.Success) {
                            handleLoadFailure((payload && payload.Message) || "Could not load agent portal data.");
                            return;
                        }

                        var d = payload.Data;
                        var m = d.Membership;
                        var b = d.Bookings;
                        hasLoadedOnce = true;

                        renderMembership(m);

                        $("#agtRemainingLeads").text(m.RemainingLeads);
                        $("#agtQuotaPctPill").text(m.UsagePercent + "% used");
                        $("#agtRemainingSub").text(
                            m.HasActivePlan
                                ? m.UsedThisMonth + " of " + m.MonthlyLeadLimit + " used this month"
                                : "Subscribe to unlock lead claims"
                        );

                        $("#agtOpenLeads").text(d.OpenLeadsCount);
                        $("#agtClaimedLeads").text(d.TotalClaimedLeads);
                        $("#agtConvPill").text(d.ConversionPercent + "% conv");
                        $("#agtConvertedSub").text(d.ConvertedLeadsCount + " converted to client");

                        $("#agtActiveBookings").text(b.ActiveBookings);
                        $("#agtBookingCartSub").text(
                            b.TotalBookings + " total booking(s) \u2022 " +
                            b.CartItemCount + " in cart (" + b.CartSubtotalFormatted + ")"
                        );
                        $("#agtBookingTotalsLine").text(
                            b.ConfirmedProjects + " in construction \u2022 " +
                            b.TotalBookingFeesFormatted + " paid \u2022 " +
                            b.CancelledBookings + " cancelled / refunded"
                        );

                        renderPipeline(d.LeadPipeline);
                        renderOpenPreview(d.OpenLeadPreview);
                        renderClaimedLeads(d.RecentClaimedLeads);
                        renderBookings(b.RecentBookings);
                    },
                    error: function (xhr) {
                        handleLoadFailure("HTTP " + xhr.status + ": Failed to load agent dashboard.");
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Refresh");
                    }
                });
            }

            $("#btnAgtRefresh").on("click", loadAgentPortal);
            loadAgentPortal();
        });
    </script>
</asp:Content>