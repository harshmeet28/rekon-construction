<%@ Page Title="Audit Logs" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="AuditLogs.aspx.cs" Inherits="MyApplication01.Admin.AuditLogs" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .au-tabs { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 16px; }
        .au-tab {
            height: 36px;
            padding: 0 16px;
            border-radius: 999px;
            border: 1px solid #cfe0db;
            background: #fff;
            color: var(--rk-text);
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }
        .au-tab.active {
            background: var(--rk-side-bg);
            border-color: var(--rk-side-bg);
            color: #fff;
        }
        .au-pane { display: none; }
        .au-pane.active { display: block; }

        .au-filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 14px; }
        .au-input, .au-select {
            height: 38px;
            padding: 0 12px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .au-input { min-width: 240px; flex: 1; max-width: 340px; }
        .au-input:focus, .au-select:focus { border-color: var(--rk-emerald); }

        .au-table-wrap { overflow-x: auto; }
        .au-table { width: 100%; border-collapse: collapse; min-width: 860px; font-size: 13px; }
        .au-table th {
            text-align: left;
            padding: 11px 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .au-table td {
            padding: 11px 12px;
            border-bottom: 1px solid #edf2ef;
            color: #34554c;
            vertical-align: top;
        }
        .au-table tbody tr:hover { background: #f9fcfb; }
        .au-sub { display: block; font-size: 11.5px; color: var(--rk-muted); margin-top: 2px; }
        .au-mono { font-family: Consolas, Monaco, monospace; font-size: 12px; }
        .au-notice {
            display: none;
            padding: 11px 14px;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 14px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #991b1b;
        }
        .au-pagination {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 16px;
            font-size: 12.5px;
            color: var(--rk-muted);
        }
        .au-pager-btns { display: flex; gap: 8px; }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Developer &amp; System &bull; Security Audit</div>
            <h1>Audit Logs &amp; Webhook Monitor</h1>
            <p>Review role changes, contractor CRUD history, IP metadata, and incoming Razorpay webhook signature checks from one screen.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/Dashboard.aspx") %>">Admin Dashboard</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/Users.aspx") %>">User Directory</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/ContractorsList.aspx") %>">Contractors &amp; Vendors</a>
            </div>
        </div>
    </section>

    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Total Audit Events</div>
            <div class="rk-kpi-val" id="kpiAuTotal">--</div>
            <div class="rk-kpi-sub">All recorded system events</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Events Today (UTC)</div>
            <div class="rk-kpi-val" id="kpiAuToday">--</div>
            <div class="rk-kpi-sub">Logged since midnight UTC</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Role Changes</div>
            <div class="rk-kpi-val" id="kpiAuRoles">--</div>
            <div class="rk-kpi-sub">Admin permission updates</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Rejected Webhooks</div>
            <div class="rk-kpi-val" id="kpiAuBadHooks">--</div>
            <div class="rk-kpi-sub">Invalid HMAC signature attempts</div>
        </article>
    </section>

    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Activity Explorer</h2>
                <p>Switch between internal platform events and durable webhook deliveries</p>
            </div>
            <button type="button" id="btnAuRefresh" class="rk-portal-btn-outline">Refresh</button>
        </div>

        <div id="auNotice" class="au-notice"></div>

        <div class="au-tabs">
            <button type="button" class="au-tab active" data-pane="#paneAudit">System Audit Trail</button>
            <button type="button" class="au-tab" data-pane="#paneWebhooks">Payment Webhooks (Last 50)</button>
        </div>

        <!-- TAB 1: AUDIT TRAIL -->
        <div id="paneAudit" class="au-pane active">
            <div class="au-filters">
                <input type="text" id="auSearch" class="au-input" placeholder="Search action, description, entity ID, IP..." />
                <select id="auModule" class="au-select">
                    <option value="All">All Modules</option>
                    <option value="Users">Users</option>
                    <option value="Contractors">Contractors</option>
                    <option value="Projects">Projects</option>
                    <option value="Payments">Payments</option>
                    <option value="Leads">Leads</option>
                    <option value="Recipients">Recipients</option>
                    <option value="Auth">Auth</option>
                    <option value="System">System</option>
                </select>
                <button type="button" id="btnAuSearch" class="rk-portal-btn">Search</button>
            </div>

            <div class="au-table-wrap">
                <table class="au-table">
                    <thead>
                        <tr>
                            <th>Timestamp (UTC)</th>
                            <th>Actor</th>
                            <th>Module</th>
                            <th>Action</th>
                            <th>Description &amp; Change</th>
                            <th>Entity</th>
                            <th>IP</th>
                        </tr>
                    </thead>
                    <tbody id="auTableBody">
                        <tr><td colspan="7" class="rk-empty">Loading audit events...</td></tr>
                    </tbody>
                </table>
            </div>

            <div class="au-pagination">
                <span id="auPageInfo">Page 1</span>
                <div class="au-pager-btns">
                    <button type="button" id="auPrevBtn" class="rk-portal-btn-outline" disabled="disabled">Previous</button>
                    <button type="button" id="auNextBtn" class="rk-portal-btn-outline" disabled="disabled">Next</button>
                </div>
            </div>
        </div>

        <!-- TAB 2: WEBHOOK INBOX -->
        <div id="paneWebhooks" class="au-pane">
            <div class="au-table-wrap">
                <table class="au-table">
                    <thead>
                        <tr>
                            <th>Received (UTC)</th>
                            <th>Event ID</th>
                            <th>Type</th>
                            <th>Order / Payment</th>
                            <th>Amount</th>
                            <th>Signature</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody id="whTableBody">
                        <tr><td colspan="7" class="rk-empty">Loading webhook logs...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var dataUrl = "<%= ResolveUrl("~/Admin/AuditLogs.aspx/GetAuditLogs") %>";
            var currentPage = 1;

            $(".au-tab").on("click", function() {
                $(".au-tab").removeClass("active");
                $(this).addClass("active");
                $(".au-pane").removeClass("active");
                $($(this).data("pane")).addClass("active");
            });

            function renderAuditRows(rows) {
                var $tbody = $("#auTableBody").empty();
                if (!rows || rows.length === 0) {
                    $tbody.html('<tr><td colspan="7" class="rk-empty">No audit events recorded yet. Wire RepAudit.Log(...) into RepUsers and RepContractor to populate live history.</td></tr>');
                    return;
                }

                rows.forEach(function(r) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>").text(r.CreatedAt));
                    $tr.append($("<td></td>").text(r.UserDisplay));
                    $tr.append($("<td></td>").append($("<span class='rk-pill rk-pill-blue'></span>").text(r.Module)));
                    $tr.append($("<td></td>").append($("<span class='rk-pill rk-pill-slate au-mono'></span>").text(r.ActionType)));

                    var $desc = $("<td></td>").text(r.Description);
                    if (r.DiffText && r.DiffText !== "-") {
                        $desc.append($("<span class='au-sub au-mono'></span>").text(r.DiffText));
                    }
                    $tr.append($desc);

                    $tr.append($("<td class='au-mono'></td>").text(r.EntityId));
                    $tr.append($("<td class='au-mono'></td>").text(r.IpAddress));
                    $tbody.append($tr);
                });
            }

            function renderWebhookRows(rows) {
                var $tbody = $("#whTableBody").empty();
                if (!rows || rows.length === 0) {
                    $tbody.html('<tr><td colspan="7" class="rk-empty">No webhook events received yet.</td></tr>');
                    return;
                }

                rows.forEach(function(w) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>").text(w.ReceivedAt));
                    $tr.append($("<td class='au-mono'></td>").text(w.EventId));
                    $tr.append($("<td></td>").append($("<span class='rk-pill rk-pill-blue'></span>").text(w.EventType)));
                    $tr.append($("<td class='au-mono'></td>")
                        .append($("<div></div>").text(w.OrderId))
                        .append($("<span class='au-sub'></span>").text(w.PaymentId)));
                    $tr.append($("<td></td>").text(w.AmountFormatted));

                    $tr.append($("<td></td>").append(
                        $("<span class='rk-pill'></span>")
                            .addClass(w.SignatureValid ? "rk-pill-green" : "rk-pill-red")
                            .text(w.SignatureValid ? "Valid" : "Invalid")
                    ));
                    $tr.append($("<td></td>").append($("<span class='rk-pill rk-pill-slate'></span>").text(w.ProcessStatus)));
                    $tbody.append($tr);
                });
            }

            function loadAudit() {
                $("#auNotice").hide();
                $.ajax({
                    type: "POST",
                    url: dataUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: JSON.stringify({
                        module: $("#auModule").val(),
                        search: $("#auSearch").val(),
                        page: currentPage
                    }),
                    success: function(res) {
                        var data = res && res.d;
                        if (!data || !data.Success) {
                            $("#auNotice").text((data && data.Message) || "Could not load audit logs.").show();
                            return;
                        }

                        var s = data.Stats;
                        $("#kpiAuTotal").text(s.TotalEvents);
                        $("#kpiAuToday").text(s.TodayEvents);
                        $("#kpiAuRoles").text(s.RoleChanges);
                        $("#kpiAuBadHooks").text(s.RejectedWebhooks);

                        currentPage = data.CurrentPage;
                        renderAuditRows(data.Logs);
                        renderWebhookRows(data.Webhooks);

                        $("#auPageInfo").text("Page " + data.CurrentPage + " of " + data.TotalPages + " (" + data.TotalRecords + " events)");
                        $("#auPrevBtn").prop("disabled", data.CurrentPage <= 1);
                        $("#auNextBtn").prop("disabled", data.CurrentPage >= data.TotalPages);
                    },
                    error: function(xhr) {
                        $("#auNotice").text("HTTP " + xhr.status + ": Failed to load audit logs.").show();
                    }
                });
            }

            $("#btnAuSearch").on("click", function() { currentPage = 1; loadAudit(); });
            $("#auSearch").on("keydown", function(e) {
                if (e.key === "Enter") { e.preventDefault(); currentPage = 1; loadAudit(); }
            });
            $("#auModule").on("change", function() { currentPage = 1; loadAudit(); });
            $("#btnAuRefresh").on("click", loadAudit);
            $("#auPrevBtn").on("click", function() { if (currentPage > 1) { currentPage--; loadAudit(); } });
            $("#auNextBtn").on("click", function() { currentPage++; loadAudit(); });

            loadAudit();
        });
    </script>
</asp:Content>