<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MyApplication01.AdminDashboard" %>

<asp:Content ID="Head" ContentPlaceHolderID="HeadContent" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        /* ============ HERO BANNER (BLUEPRINT THEME) ============ */
        .ad-hero {
            position: relative;
            overflow: hidden;
            border-radius: 18px;
            padding: 30px 32px;
            margin-bottom: 22px;
            color: #ffffff;
            background:
                linear-gradient(120deg, rgba(3, 47, 53, 0.96) 0%, rgba(7, 91, 85, 0.92) 60%, rgba(16, 185, 149, 0.85) 100%);
            box-shadow: 0 12px 30px rgba(3, 47, 53, 0.14);
        }
        .ad-hero::before {
            content: "";
            position: absolute;
            inset: 0;
            background-image:
                linear-gradient(rgba(255, 255, 255, 0.06) 1px, transparent 1px),
                linear-gradient(90deg, rgba(255, 255, 255, 0.06) 1px, transparent 1px);
            background-size: 28px 28px;
            pointer-events: none;
        }
        .ad-hero-inner { position: relative; z-index: 1; max-width: 760px; }
        .ad-kicker {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            color: #a7f3d0;
            margin-bottom: 10px;
        }
        .ad-kicker-dot { width: 7px; height: 7px; border-radius: 50%; background: #34d399; }
        .ad-hero h1 { margin: 0 0 8px; font-size: clamp(24px, 3vw, 31px); font-weight: 800; line-height: 1.2; }
        .ad-hero p { margin: 0 0 20px; color: #d1fae5; font-size: 14px; line-height: 1.6; max-width: 620px; }
        .ad-quick-actions { display: flex; flex-wrap: wrap; gap: 10px; }
        .ad-qbtn {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 9px 15px;
            border-radius: 9px;
            font-size: 12.5px;
            font-weight: 600;
            color: #ecfdf5;
            text-decoration: none;
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(255, 255, 255, 0.22);
            backdrop-filter: blur(4px);
            transition: background 0.15s, transform 0.15s;
        }
        .ad-qbtn:hover { background: rgba(255, 255, 255, 0.22); color: #fff; transform: translateY(-1px); }

        /* ============ 4 KPI CARDS ============ */
        .ad-kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 22px;
        }
        .ad-kpi {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 20px;
            box-shadow: var(--rk-shadow);
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .ad-kpi-top { display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; }
        .ad-kpi-label { font-size: 12.5px; font-weight: 700; color: var(--rk-muted); }
        .ad-kpi-val { font-size: 28px; font-weight: 800; color: var(--rk-side-bg); line-height: 1.1; margin-top: 4px; }
        .ad-kpi-spark { width: 64px; height: 28px; flex-shrink: 0; }
        .ad-kpi-pill {
            display: inline-block;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            background: #ecfdf5;
            color: #065f46;
            white-space: nowrap;
        }
        .ad-kpi-sub { font-size: 11.5px; color: var(--rk-muted); line-height: 1.45; }
        .ad-progress-track { height: 6px; width: 100%; border-radius: 999px; background: #e6efec; overflow: hidden; }
        .ad-progress-fill { height: 100%; border-radius: 999px; background: linear-gradient(90deg, var(--rk-primary), var(--rk-emerald)); transition: width 0.35s ease; }

        /* ============ CHARTS & LIVE PROJECTS ROW ============ */
        .ad-mid-grid {
            display: grid;
            grid-template-columns: 1.25fr 1fr;
            gap: 18px;
            margin-bottom: 22px;
        }
        .ad-panel {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 22px;
            box-shadow: var(--rk-shadow);
            min-width: 0;
        }
        .ad-panel-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }
        .ad-panel-head h2 { margin: 0; font-size: 16.5px; font-weight: 800; color: var(--rk-side-bg); }
        .ad-panel-head p { margin: 3px 0 0; font-size: 12px; color: var(--rk-muted); }
        .ad-link-sm { font-size: 12px; font-weight: 700; color: var(--rk-primary); text-decoration: none; }
        .ad-link-sm:hover { text-decoration: underline; }

        .ad-analytics-wrap {
            display: grid;
            grid-template-columns: 1.45fr 0.85fr;
            gap: 18px;
            align-items: center;
        }
        .ad-chart-box { position: relative; height: 220px; width: 100%; }
        .ad-donut-wrap { display: flex; flex-direction: column; align-items: center; gap: 10px; }
        .ad-donut-box { position: relative; height: 145px; width: 145px; }
        .ad-legend { width: 100%; display: flex; flex-direction: column; gap: 6px; font-size: 12px; }
        .ad-legend-row { display: flex; justify-content: space-between; align-items: center; color: var(--rk-text); }
        .ad-legend-left { display: flex; align-items: center; gap: 7px; }
        .ad-legend-dot { width: 9px; height: 9px; border-radius: 50%; flex-shrink: 0; }

        /* Live Project Site Cards */
        .ad-proj-list { display: flex; flex-direction: column; gap: 13px; }
        .ad-proj-item {
            display: grid;
            grid-template-columns: 48px 1fr;
            gap: 12px;
            align-items: center;
            padding: 10px 12px;
            border: 1px solid #edf3f1;
            border-radius: 11px;
            background: #fbfdfd;
            text-decoration: none;
            color: inherit;
            transition: border-color 0.15s, background 0.15s;
        }
        .ad-proj-item:hover { border-color: var(--rk-emerald); background: #f4fbf9; }
        .ad-proj-thumb {
            width: 48px;
            height: 48px;
            border-radius: 9px;
            object-fit: cover;
            background: linear-gradient(135deg, #075b55, #10b995);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 13px;
            overflow: hidden;
        }
        .ad-proj-thumb img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .ad-proj-top { display: flex; justify-content: space-between; align-items: baseline; gap: 10px; margin-bottom: 5px; }
        .ad-proj-name { font-size: 13.5px; font-weight: 700; color: var(--rk-side-bg); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .ad-proj-pct { font-size: 11.5px; font-weight: 700; color: var(--rk-primary); white-space: nowrap; }
        .ad-proj-meta { font-size: 11.5px; color: var(--rk-muted); margin-top: 4px; display: flex; justify-content: space-between; }

        /* ============ USERS TABLE ============ */
        .ad-filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 14px; }
        .ad-input, .ad-select {
            height: 38px;
            padding: 0 12px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .ad-input { min-width: 230px; flex: 1; max-width: 310px; }
        .ad-input:focus, .ad-select:focus { border-color: var(--rk-emerald); }
        .ad-btn {
            height: 38px;
            padding: 0 16px;
            border: 0;
            border-radius: 8px;
            background: var(--rk-primary);
            color: #fff;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.15s;
        }
        .ad-btn:hover { background: var(--rk-side-active); }
        .ad-btn-outline {
            height: 38px;
            padding: 0 14px;
            border: 1px solid #cfe0db;
            border-radius: 8px;
            background: #fff;
            color: var(--rk-primary);
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
        }
        .ad-btn-outline:hover { background: #f2f9f6; }
        .ad-btn:disabled, .ad-btn-outline:disabled { opacity: 0.45; cursor: not-allowed; }

        .ad-notice { display: none; padding: 10px 14px; border-radius: 9px; font-size: 13px; font-weight: 600; margin-bottom: 12px; }
        .ad-notice.ok { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; }
        .ad-notice.err { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }
        .ad-notice.info { background: #f0f9ff; border: 1px solid #bae6fd; color: #075985; }

        .ad-table-wrap { overflow-x: auto; }
        .ad-table { width: 100%; border-collapse: collapse; min-width: 820px; }
        .ad-table th {
            text-align: left;
            padding: 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .ad-table td {
            padding: 12px;
            font-size: 13px;
            color: #34554c;
            border-bottom: 1px solid #edf2ef;
            vertical-align: middle;
        }
        .ad-table tbody tr:hover { background: #f9fcfb; }

        .ad-user-cell { display: flex; align-items: center; gap: 10px; }
        .ad-avatar {
            width: 34px;
            height: 34px;
            border-radius: 50%;
            background: #dff5ed;
            color: #075b55;
            font-weight: 800;
            font-size: 11.5px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .ad-user-name { font-weight: 700; color: var(--rk-side-bg); display: block; }
        .ad-user-id { font-size: 11px; color: var(--rk-muted); }

        .inline-role-wrap { display: flex; align-items: center; gap: 6px; white-space: nowrap; }
        .inline-role-select {
            height: 31px;
            padding: 0 8px;
            border: 1px solid #d5e3dd;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            outline: none;
            cursor: pointer;
            background: #fff;
            color: #34554c;
        }
        .inline-role-select.role-admin { background: #ffe5eb; color: #b81f4d; border-color: #f8bccb; }
        .inline-role-select.role-employee { background: #e1ecff; color: #1769d2; border-color: #bfd6ff; }
        .inline-role-select.role-agent { background: #fef3c7; color: #92400e; border-color: #fde68a; }
        .inline-role-select.role-customer { background: #e4f4ed; color: #087f68; border-color: #b7e4d3; }
        .inline-role-select:disabled { opacity: 0.7; cursor: not-allowed; }
        .role-save-btn {
            height: 31px;
            padding: 0 11px;
            border: 0;
            border-radius: 6px;
            background: var(--rk-primary);
            color: #fff;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
        }
        .role-save-btn:hover:not(:disabled) { background: var(--rk-side-active); }
        .role-save-btn:disabled { opacity: 0.4; cursor: not-allowed; }
        .self-role-tag { font-size: 11px; color: var(--rk-muted); font-style: italic; }

        .ad-status-pill {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
        }
        .ad-status-pill.active { background: #dcfce7; color: #166534; }
        .ad-status-pill.inactive { background: #fee2e2; color: #991b1b; }

        .ad-pagination {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 16px;
            font-size: 12.5px;
            color: var(--rk-muted);
        }
        .ad-pager-btns { display: flex; gap: 8px; }
        .ad-empty { text-align: center; padding: 24px; color: var(--rk-muted); font-size: 13px; }

        @media (max-width: 1180px) {
            .ad-kpi-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .ad-mid-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 720px) {
            .ad-kpi-grid { grid-template-columns: 1fr; }
            .ad-analytics-wrap { grid-template-columns: 1fr; }
            .ad-hero { padding: 22px 20px; }
            .ad-input { max-width: none; }
        }
    </style>
</asp:Content>

<asp:Content ID="DashboardContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO BANNER -->
    <section class="ad-hero">
        <div class="ad-hero-inner">
            <div class="ad-kicker"><span class="ad-kicker-dot"></span> Admin Portal &bull; Live Control Center</div>
            <h1>Welcome to REKON Construction Dashboard</h1>
            <p>Oversee platform user access, monitor active site milestones, and review registration trends from one unified workspace.</p>
            <div class="ad-quick-actions">
                <a class="ad-qbtn" href="<%= ResolveUrl("~/Admin/Users.aspx") %>">&#128101; Manage Users</a>
                <a class="ad-qbtn" href="<%= ResolveUrl("~/Admin/ProjectsList.aspx") %>">&#127959; Construction Projects</a>
                <a class="ad-qbtn" href="<%= ResolveUrl("~/ApiExplorer.aspx") %>">&lt;/&gt; API Explorer</a>
                <a class="ad-qbtn" href="<%= ResolveUrl("~/apiMap.aspx") %>">&#128205; Site Map API</a>
            </div>
        </div>
    </section>

    <!-- 2. FOUR LIVE KPI CARDS -->
    <section class="ad-kpi-grid">
        <article class="ad-kpi">
            <div class="ad-kpi-top">
                <div>
                    <div class="ad-kpi-label">Total Platform Users</div>
                    <div class="ad-kpi-val" id="kpiTotalUsers">--</div>
                </div>
                <svg class="ad-kpi-spark" viewBox="0 0 64 28" fill="none">
                    <path d="M2 24 L14 18 L24 20 L36 10 L48 13 L62 4" stroke="#10b995" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
            </div>
            <div class="ad-kpi-sub" id="kpiUserBreakdown">Loading role breakdown...</div>
        </article>

        <article class="ad-kpi">
            <div class="ad-kpi-top">
                <div>
                    <div class="ad-kpi-label">Construction Projects</div>
                    <div class="ad-kpi-val" id="kpiTotalProjects">--</div>
                </div>
                <span class="ad-kpi-pill" id="kpiCompletedPill">-- done</span>
            </div>
            <div class="ad-progress-track">
                <div class="ad-progress-fill" id="kpiProjBar" style="width: 0%;"></div>
            </div>
            <div class="ad-kpi-sub" id="kpiProjSub">Loading project metrics...</div>
        </article>

        <article class="ad-kpi">
            <div class="ad-kpi-top">
                <div>
                    <div class="ad-kpi-label">New Signups (30 Days)</div>
                    <div class="ad-kpi-val" id="kpiNew30Days">--</div>
                </div>
                <svg class="ad-kpi-spark" viewBox="0 0 64 28" fill="none">
                    <path d="M2 22 L16 14 L28 17 L40 8 L50 11 L62 3" stroke="#075b55" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
            </div>
            <div class="ad-kpi-sub">Rolling 30-day account growth</div>
        </article>

        <article class="ad-kpi">
            <div class="ad-kpi-top">
                <div>
                    <div class="ad-kpi-label">Active Accounts</div>
                    <div class="ad-kpi-val" id="kpiActiveAccounts">--</div>
                </div>
                <span class="ad-kpi-pill" id="kpiActivePct">--%</span>
            </div>
            <div class="ad-progress-track">
                <div class="ad-progress-fill" id="kpiActiveBar" style="width: 0%;"></div>
            </div>
            <div class="ad-kpi-sub">Accounts enabled for login</div>
        </article>
    </section>

    <!-- 3. CHARTS + LIVE PROJECT SITE STATUS -->
    <section class="ad-mid-grid">
        <div class="ad-panel">
            <div class="ad-panel-head">
                <div>
                    <h2>Platform Activity &amp; Role Distribution</h2>
                    <p>Daily registrations (last 30 days) and user share by role</p>
                </div>
            </div>

            <div class="ad-analytics-wrap">
                <div class="ad-chart-box">
                    <canvas id="trendChart"></canvas>
                    <div id="chartOfflineNote" class="ad-empty" style="display:none;">Chart library unavailable offline.</div>
                </div>
                <div class="ad-donut-wrap">
                    <div class="ad-donut-box">
                        <canvas id="roleDonutChart"></canvas>
                    </div>
                    <div class="ad-legend" id="roleLegend"></div>
                </div>
            </div>
        </div>

        <div class="ad-panel">
            <div class="ad-panel-head">
                <div>
                    <h2>Live Project Site Status</h2>
                    <p>Top projects from REKONDB (status-mapped progress)</p>
                </div>
                <a class="ad-link-sm" href="<%= ResolveUrl("~/Admin/ProjectsList.aspx") %>">View All &rarr;</a>
            </div>
            <div class="ad-proj-list" id="liveProjectsList">
                <div class="ad-empty">Loading projects...</div>
            </div>
        </div>
    </section>

    <!-- 4. RECENT USER REGISTRATIONS & INLINE ROLE EDITOR -->
    <section class="ad-panel">
        <div class="ad-panel-head">
            <div>
                <h2>Recent User Registrations &amp; Access Control</h2>
                <p>Filter by role or status, search accounts, and update roles inline</p>
            </div>
            <button type="button" class="ad-btn-outline" id="refreshBtn">Refresh Data</button>
        </div>

        <div class="ad-filters">
            <input type="text" id="searchInput" class="ad-input" placeholder="Search name, email or phone..." />

            <select id="roleFilter" class="ad-select">
                <option value="All">All Roles</option>
                <option value="Admin">Admin</option>
                <option value="Employee">Employee</option>
                <option value="Agent">Agent</option>
                <option value="Customer">Customer</option>
            </select>

            <select id="statusFilter" class="ad-select">
                <option value="2">All Statuses</option>
                <option value="1">Active Only</option>
                <option value="0">Inactive Only</option>
            </select>

            <button type="button" class="ad-btn" id="searchBtn">Search</button>
        </div>

        <div id="dashNotice" class="ad-notice"></div>

        <div class="ad-table-wrap">
            <table class="ad-table">
                <thead>
                    <tr>
                        <th>User ID</th>
                        <th>User</th>
                        <th>Email</th>
                        <th>Phone</th>
                        <th>Role (Edit Inline)</th>
                        <th>Status</th>
                        <th>Registered</th>
                    </tr>
                </thead>
                <tbody id="usersTableBody">
                    <tr><td colspan="7" class="ad-empty">Loading users...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="ad-pagination">
            <span id="pageInfo">Page 1</span>
            <div class="ad-pager-btns">
                <button type="button" class="ad-btn-outline" id="prevBtn" disabled>Previous</button>
                <button type="button" class="ad-btn-outline" id="nextBtn" disabled>Next</button>
            </div>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            const availableRoles = ["Admin", "Employee", "Agent", "Customer"];
            const roleColors = {
                Customer: "#10b995",
                Employee: "#2563eb",
                Agent: "#d97706",
                Admin: "#e11d48",
                Unknown: "#94a3b8"
            };

            let currentPage = 1;
            let trendChartInstance = null;
            let donutChartInstance = null;

            function showNotice(msg, kind) {
                const $n = $("#dashNotice");
                $n.attr("class", "ad-notice " + (kind || "info")).text(msg).show();
            }

            function hideNotice() {
                $("#dashNotice").hide();
            }

            function formatINR(amount) {
                const num = Number(amount) || 0;
                if (num >= 10000000) return "₹" + (num / 10000000).toFixed(2) + " Cr";
                if (num >= 100000) return "₹" + (num / 100000).toFixed(1) + " L";
                return "₹" + num.toLocaleString("en-IN", { maximumFractionDigits: 0 });
            }

            function applyRoleColor($select, roleValue) {
                $select.attr("class", "inline-role-select role-" + (roleValue || "").trim().toLowerCase());
            }

            function renderCharts(trend, slices) {
                const $legend = $("#roleLegend").empty();
                (slices || []).forEach(function (s) {
                    const color = roleColors[s.RoleName] || "#64748b";
                    const $row = $("<div class='ad-legend-row'></div>");
                    const $left = $("<span class='ad-legend-left'></span>")
                        .append($("<span class='ad-legend-dot'></span>").css("background", color))
                        .append($("<span></span>").text(s.RoleName));
                    const $right = $("<strong></strong>").text(s.Percent + "% (" + s.Count + ")");
                    $row.append($left, $right);
                    $legend.append($row);
                });

                if (typeof window.Chart === "undefined") {
                    $("#trendChart, #roleDonutChart").hide();
                    $("#chartOfflineNote").show();
                    return;
                }

                // Line Chart (30-Day Trend)
                const labels = (trend || []).map(function (t) { return t.Label; });
                const values = (trend || []).map(function (t) { return t.NewUsers; });

                if (trendChartInstance) trendChartInstance.destroy();
                const trendCtx = document.getElementById("trendChart").getContext("2d");
                trendChartInstance = new Chart(trendCtx, {
                    type: "line",
                    data: {
                        labels: labels,
                        datasets: [{
                            label: "New Registrations",
                            data: values,
                            borderColor: "#10b995",
                            backgroundColor: "rgba(16, 185, 149, 0.14)",
                            borderWidth: 2.5,
                            fill: true,
                            tension: 0.35,
                            pointRadius: 2.5,
                            pointHoverRadius: 5,
                            pointBackgroundColor: "#075b55"
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { display: false } },
                        scales: {
                            x: { grid: { display: false }, ticks: { maxTicksLimit: 7, font: { size: 11 } } },
                            y: { beginAtZero: true, ticks: { precision: 0, font: { size: 11 } }, grid: { color: "#edf2ef" } }
                        }
                    }
                });

                // Donut Chart (Role Distribution)
                const donutLabels = (slices || []).map(function (s) { return s.RoleName; });
                const donutValues = (slices || []).map(function (s) { return s.Count; });
                const donutColors = donutLabels.map(function (name) { return roleColors[name] || "#64748b"; });

                if (donutChartInstance) donutChartInstance.destroy();
                const donutCtx = document.getElementById("roleDonutChart").getContext("2d");
                donutChartInstance = new Chart(donutCtx, {
                    type: "doughnut",
                    data: {
                        labels: donutLabels,
                        datasets: [{
                            data: donutValues,
                            backgroundColor: donutColors,
                            borderWidth: 2,
                            borderColor: "#ffffff"
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        cutout: "68%",
                        plugins: { legend: { display: false } }
                    }
                });
            }

            function renderProjects(projects) {
                const $list = $("#liveProjectsList").empty();
                if (!projects || projects.length === 0) {
                    $list.html('<div class="ad-empty">No projects found yet. Add your first project from Construction Projects.</div>');
                    return;
                }

                projects.forEach(function (p) {
                    const href = '<%= ResolveUrl("~/Admin/AddProjects.aspx") %>?Id=' + encodeURIComponent(p.Id);
                    const $card = $("<a class='ad-proj-item'></a>").attr("href", href);

                    const $thumb = $("<div class='ad-proj-thumb'></div>");
                    if (p.ImagePath && (p.ImagePath.indexOf("http://") === 0 || p.ImagePath.indexOf("https://") === 0 || p.ImagePath.indexOf("/") === 0)) {
                        const $img = $("<img>").attr("src", p.ImagePath).attr("alt", p.ProjectName);
                        $img.on("error", function () {
                            $thumb.empty().text((p.ProjectName || "P").substring(0, 2).toUpperCase());
                        });
                        $thumb.append($img);
                    } else {
                        $thumb.text((p.ProjectName || "P").substring(0, 2).toUpperCase());
                    }

                    const $info = $("<div></div>");
                    const $top = $("<div class='ad-proj-top'></div>")
                        .append($("<span class='ad-proj-name'></span>").text(p.ProjectName))
                        .append($("<span class='ad-proj-pct'></span>").text(p.ProgressPercent + "% \u2022 " + p.StatusText));

                    const $bar = $("<div class='ad-progress-track'></div>")
                        .append($("<div class='ad-progress-fill'></div>").css("width", p.ProgressPercent + "%"));

                    const $meta = $("<div class='ad-proj-meta'></div>")
                        .append($("<span></span>").text(p.Location || "Location not set"))
                        .append($("<span></span>").text(formatINR(p.EstimatedBudget)));

                    $info.append($top, $bar, $meta);
                    $card.append($thumb, $info);
                    $list.append($card);
                });
            }

            function buildRoleCell(user, currentUserId) {
                const $td = $("<td></td>");
                const $wrap = $("<div class='inline-role-wrap'></div>");
                const $select = $("<select class='inline-role-select'></select>");
                const originalRole = (user.Role || "").trim();

                let matchedRole = originalRole;
                const exists = availableRoles.some(function (r) {
                    if (r.toLowerCase() === originalRole.toLowerCase()) {
                        matchedRole = r;
                        return true;
                    }
                    return false;
                });

                availableRoles.forEach(function (r) {
                    $select.append($("<option></option>").val(r).text(r));
                });

                if (!exists && originalRole) {
                    $select.append($("<option></option>").val(originalRole).text(originalRole));
                }

                $select.val(matchedRole).attr("data-original-role", matchedRole);
                applyRoleColor($select, matchedRole);
                $wrap.append($select);

                if (Number(user.UserId) === Number(currentUserId)) {
                    $select.prop("disabled", true).attr("title", "You cannot change your own role");
                    $wrap.append($("<span class='self-role-tag'>(You)</span>"));
                } else {
                    const $saveBtn = $("<button type='button' class='role-save-btn' disabled>Save</button>");
                    $select.on("change", function () {
                        const chosen = $(this).val();
                        applyRoleColor($(this), chosen);
                        $saveBtn.prop("disabled", chosen === $(this).attr("data-original-role"));
                    });
                    $saveBtn.on("click", function () {
                        updateUserRole(user.UserId, user.FullName, $select.val(), $select, $saveBtn);
                    });
                    $wrap.append($saveBtn);
                }

                $td.append($wrap);
                return $td;
            }

            function updateUserRole(userId, fullName, newRole, $select, $saveBtn) {
                const originalRole = $select.attr("data-original-role");
                if (newRole === originalRole) return;

                if (!confirm("Change role for " + fullName + " from " + originalRole + " to " + newRole + "?")) {
                    $select.val(originalRole);
                    applyRoleColor($select, originalRole);
                    $saveBtn.prop("disabled", true);
                    return;
                }

                $select.prop("disabled", true);
                $saveBtn.prop("disabled", true).text("Saving...");

                $.ajax({
                    url: '<%= ResolveUrl("~/Admin/Dashboard.aspx/UpdateUserRole") %>',
                    type: "POST",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ userId: userId, newRole: newRole }),
                    success: function (response) {
                        const res = response && response.d;
                        if (res && res.Status === "success") {
                            showNotice(res.Message, "ok");
                            loadDashboard(true);
                        } else {
                            $select.val(originalRole);
                            applyRoleColor($select, originalRole);
                            $select.prop("disabled", false);
                            $saveBtn.text("Save").prop("disabled", true);
                            showNotice((res && res.Message) || "Could not update role.", "err");
                        }
                    },
                    error: function (xhr) {
                        $select.val(originalRole);
                        applyRoleColor($select, originalRole);
                        $select.prop("disabled", false);
                        $saveBtn.text("Save").prop("disabled", true);
                        showNotice("HTTP " + xhr.status + ": Could not update role.", "err");
                    }
                });
            }

            function loadDashboard(keepNotice) {
                if (!keepNotice) hideNotice();

                $.ajax({
                    url: '<%= ResolveUrl("~/Admin/Dashboard.aspx/GetDashboardData") %>',
                    type: "POST",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: JSON.stringify({
                        search: $("#searchInput").val(),
                        role: $("#roleFilter").val(),
                        status: parseInt($("#statusFilter").val(), 10),
                        page: currentPage
                    }),
                    success: function (response) {
                        const data = response.d;
                        currentPage = data.CurrentPage;

                        // KPIs
                        $("#kpiTotalUsers").text(data.TotalUsers.toLocaleString("en-IN"));
                        $("#kpiUserBreakdown").text(
                            data.TotalCustomers + " Customers \u2022 " +
                            data.TotalEmployees + " Employees \u2022 " +
                            data.TotalAgents + " Agents \u2022 " +
                            data.TotalAdmins + " Admins"
                        );

                        $("#kpiTotalProjects").text(data.TotalProjects);
                        $("#kpiCompletedPill").text(data.CompletedProjects + " done");
                        const projPct = data.TotalProjects > 0 ? Math.round((data.ActiveProjects * 100) / data.TotalProjects) : 0;
                        $("#kpiProjBar").css("width", projPct + "%");
                        $("#kpiProjSub").text(data.ActiveProjects + " active \u2022 " + formatINR(data.TotalProjectBudget) + " budget");

                        $("#kpiNew30Days").text(data.NewUsersLast30Days);

                        $("#kpiActiveAccounts").text(data.TotalActive.toLocaleString("en-IN"));
                        const activePct = data.TotalUsers > 0 ? Math.round((data.TotalActive * 100) / data.TotalUsers) : 0;
                        $("#kpiActivePct").text(activePct + "%");
                        $("#kpiActiveBar").css("width", activePct + "%");

                        // Charts & Projects
                        renderCharts(data.RegistrationTrend, data.RoleDistribution);
                        renderProjects(data.LiveProjects);

                        // Users Table
                        const $tbody = $("#usersTableBody").empty();
                        if (!data.Users || data.Users.length === 0) {
                            $tbody.html('<tr><td colspan="7" class="ad-empty">No users match your filters.</td></tr>');
                        } else {
                            data.Users.forEach(function (user) {
                                const $tr = $("<tr></tr>");
                                $tr.append($("<td></td>").text(user.UserId));

                                const $userCell = $("<div class='ad-user-cell'></div>")
                                    .append($("<div class='ad-avatar'></div>").text(user.Initials || "U"))
                                    .append($("<div></div>")
                                        .append($("<span class='ad-user-name'></span>").text(user.FullName))
                                        .append($("<span class='ad-user-id'></span>").text("ID #" + user.UserId)));
                                $tr.append($("<td></td>").append($userCell));

                                $tr.append($("<td></td>").text(user.Email));
                                $tr.append($("<td></td>").text(user.PhoneNumber));
                                $tr.append(buildRoleCell(user, data.CurrentUserId));

                                const $pill = $("<span class='ad-status-pill'></span>")
                                    .addClass(user.IsActive ? "active" : "inactive")
                                    .text(user.IsActive ? "Active" : "Inactive");
                                $tr.append($("<td></td>").append($pill));

                                $tr.append($("<td></td>").text(user.CreatedAt));
                                $tbody.append($tr);
                            });
                        }

                        $("#pageInfo").text("Page " + data.CurrentPage + " of " + data.TotalPages + " (" + data.TotalRecords + " total)");
                        $("#prevBtn").prop("disabled", data.CurrentPage <= 1);
                        $("#nextBtn").prop("disabled", data.CurrentPage >= data.TotalPages);
                    },
                    error: function (xhr) {
                        showNotice("HTTP " + xhr.status + ": Failed to load dashboard data.", "err");
                    }
                });
            }

            $("#searchBtn").on("click", function () { currentPage = 1; loadDashboard(false); });
            $("#searchInput").on("keypress", function (e) {
                if (e.which === 13) { e.preventDefault(); currentPage = 1; loadDashboard(false); }
            });
            $("#roleFilter, #statusFilter").on("change", function () { currentPage = 1; loadDashboard(false); });
            $("#refreshBtn").on("click", function () { loadDashboard(false); });
            $("#prevBtn").on("click", function () { if (currentPage > 1) { currentPage--; loadDashboard(false); } });
            $("#nextBtn").on("click", function () { currentPage++; loadDashboard(false); });

            loadDashboard(false);
        });
    </script>
</asp:Content>