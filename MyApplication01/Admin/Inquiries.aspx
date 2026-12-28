<%@ Page Title="Inquiries & Careers" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Inquiries.aspx.cs" Inherits="MyApplication01.Admin.Inquiries" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .iq-tabs { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 16px; }
        .iq-tab {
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
        .iq-tab.active {
            background: var(--rk-side-bg);
            border-color: var(--rk-side-bg);
            color: #fff;
        }
        .iq-pane { display: none; }
        .iq-pane.active { display: block; }

        .iq-filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 14px; }
        .iq-input, .iq-select {
            height: 38px;
            padding: 0 12px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .iq-input { min-width: 240px; flex: 1; max-width: 340px; }
        .iq-input:focus, .iq-select:focus { border-color: var(--rk-emerald); }

        .iq-notice {
            display: none;
            padding: 11px 14px;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 14px;
        }
        .iq-notice.ok { background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .iq-notice.err { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .iq-table-wrap { overflow-x: auto; }
        .iq-table { width: 100%; border-collapse: collapse; min-width: 960px; font-size: 13px; }
        .iq-table th {
            text-align: left;
            padding: 11px 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .iq-table td {
            padding: 12px;
            border-bottom: 1px solid #edf2ef;
            color: #34554c;
            vertical-align: top;
        }
        .iq-table tbody tr:hover { background: #f9fcfb; }
        .iq-sub { display: block; font-size: 11.5px; color: var(--rk-muted); margin-top: 3px; line-height: 1.45; }
        .iq-mono { font-family: Consolas, Monaco, monospace; font-size: 12px; }
        .iq-edit-stack { display: flex; flex-direction: column; gap: 6px; min-width: 195px; }
        .iq-row-input, .iq-row-select {
            height: 33px;
            padding: 0 9px;
            border: 1px solid #cfe0db;
            border-radius: 7px;
            font-size: 12.5px;
            color: var(--rk-text);
            background: #fff;
        }
        .iq-row-actions { display: flex; gap: 6px; align-items: center; flex-wrap: wrap; }
        .iq-btn-sm {
            height: 31px;
            padding: 0 12px;
            border-radius: 7px;
            border: 0;
            background: var(--rk-primary);
            color: #fff;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
        }
        .iq-btn-sm:hover { background: var(--rk-emerald); color: #fff; }
        .iq-btn-outline-sm {
            height: 31px;
            padding: 0 11px;
            border-radius: 7px;
            border: 1px solid #cfe0db;
            background: #fff;
            color: var(--rk-primary);
            font-size: 12px;
            font-weight: 700;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }
        .iq-btn-outline-sm:hover { background: #f2f9f6; }
        .iq-msg { max-width: 240px; white-space: pre-wrap; word-break: break-word; line-height: 1.45; font-size: 12.5px; }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Operations &bull; Public Submissions</div>
            <h1>Inquiries &amp; Career Applications</h1>
            <p>Track consultation requests submitted via Contact, review job applicants, update follow-up statuses, and securely download uploaded resumes.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/Dashboard.aspx") %>">Admin Dashboard</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/AuditLogs.aspx") %>">Audit Logs</a>
            </div>
        </div>
    </section>

    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Total Inquiries</div>
            <div class="rk-kpi-val" id="kpiTotalInq">--</div>
            <div class="rk-kpi-sub">Project consultation requests</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">New Inquiries</div>
            <div class="rk-kpi-val" id="kpiNewInq">--</div>
            <div class="rk-kpi-sub">Awaiting first response</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Total Applications</div>
            <div class="rk-kpi-val" id="kpiTotalApps">--</div>
            <div class="rk-kpi-sub">Career submissions received</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">New Applications</div>
            <div class="rk-kpi-val" id="kpiNewApps">--</div>
            <div class="rk-kpi-sub">Pending HR review</div>
        </article>
    </section>

    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Submission Inbox</h2>
                <p>Latest 100 records per tab with inline status tracking and notes</p>
            </div>
            <button type="button" id="btnIqRefresh" class="rk-portal-btn-outline">Refresh</button>
        </div>

        <div id="iqNotice" class="iq-notice" role="status" aria-live="polite"></div>

        <div class="iq-tabs">
            <button type="button" class="iq-tab active" data-pane="#paneInquiries" data-tab="inquiries">Project Inquiries</button>
            <button type="button" class="iq-tab" data-pane="#paneApplications" data-tab="applications">Career Applications</button>
        </div>

        <div class="iq-filters">
            <input type="text" id="iqSearch" class="iq-input" placeholder="Search ref, name, email, phone, role/city..." />
            <select id="iqInqStatus" class="iq-select">
                <option value="All">All Inquiry Statuses</option>
                <option value="New">New</option>
                <option value="Contacted">Contacted</option>
                <option value="Quoted">Quoted</option>
                <option value="Closed">Closed</option>
            </select>
            <select id="iqAppStatus" class="iq-select" style="display:none;">
                <option value="All">All Application Statuses</option>
                <option value="New">New</option>
                <option value="Reviewed">Reviewed</option>
                <option value="Shortlisted">Shortlisted</option>
                <option value="Rejected">Rejected</option>
                <option value="Hired">Hired</option>
            </select>
            <button type="button" id="btnIqSearch" class="rk-portal-btn">Search</button>
        </div>

        <!-- TAB 1: PROJECT INQUIRIES -->
        <div id="paneInquiries" class="iq-pane active">
            <div class="iq-table-wrap">
                <table class="iq-table">
                    <thead>
                        <tr>
                            <th>Ref &amp; Date (UTC)</th>
                            <th>Client &amp; Contact</th>
                            <th>Project &amp; Location</th>
                            <th>Scope / Message</th>
                            <th>Status &amp; Notes</th>
                        </tr>
                    </thead>
                    <tbody id="inqTableBody">
                        <tr><td colspan="5" class="rk-empty">Loading project inquiries...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- TAB 2: CAREER APPLICATIONS -->
        <div id="paneApplications" class="iq-pane">
            <div class="iq-table-wrap">
                <table class="iq-table">
                    <thead>
                        <tr>
                            <th>Ref &amp; Date (UTC)</th>
                            <th>Applicant</th>
                            <th>Role &amp; Experience</th>
                            <th>Summary &amp; Resume</th>
                            <th>Status &amp; Notes</th>
                        </tr>
                    </thead>
                    <tbody id="appTableBody">
                        <tr><td colspan="5" class="rk-empty">Loading career applications...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var getUrl = "<%= ResolveUrl("~/Admin/Inquiries.aspx/GetInboxData") %>";
            var updInqUrl = "<%= ResolveUrl("~/Admin/Inquiries.aspx/UpdateInquiry") %>";
            var updAppUrl = "<%= ResolveUrl("~/Admin/Inquiries.aspx/UpdateApplication") %>";
            var downloadBase = "<%= ResolveUrl("~/Admin/Inquiries.aspx?downloadAppId=") %>";

            var inquiryStatuses = ["New", "Contacted", "Quoted", "Closed"];
            var appStatuses = ["New", "Reviewed", "Shortlisted", "Rejected", "Hired"];

            function showNotice(msg, isOk) {
                $("#iqNotice").removeClass("ok err").addClass(isOk ? "ok" : "err").text(msg).show();
            }

            function pillClass(status) {
                var s = (status || "").toLowerCase();
                if (s === "quoted" || s === "shortlisted" || s === "hired") return "rk-pill-green";
                if (s === "contacted" || s === "reviewed") return "rk-pill-amber";
                if (s === "rejected") return "rk-pill-red";
                if (s === "new") return "rk-pill-blue";
                return "rk-pill-slate";
            }

            function buildSelect(options, selected) {
                var $sel = $("<select class='iq-row-select'></select>");
                options.forEach(function(opt) {
                    var $o = $("<option></option>").val(opt).text(opt);
                    if (opt.toLowerCase() === (selected || "").toLowerCase()) $o.prop("selected", true);
                    $sel.append($o);
                });
                return $sel;
            }

            $(".iq-tab").on("click", function() {
                var tab = $(this).data("tab");
                $(".iq-tab").removeClass("active");
                $(this).addClass("active");
                $(".iq-pane").removeClass("active");
                $($(this).data("pane")).addClass("active");
                $("#iqInqStatus").toggle(tab === "inquiries");
                $("#iqAppStatus").toggle(tab === "applications");
            });

            function renderInquiries(rows) {
                var $body = $("#inqTableBody").empty();
                if (!rows || rows.length === 0) {
                    $body.html('<tr><td colspan="5" class="rk-empty">No project inquiries found.</td></tr>');
                    return;
                }

                rows.forEach(function(r) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>")
                        .append($("<div class='iq-mono'></div>").text(r.ReferenceCode))
                        .append($("<span class='iq-sub'></span>").text(r.CreatedAt))
                        .append($("<span class='rk-pill' style='margin-top:6px;'></span>").addClass(pillClass(r.InquiryStatus)).text(r.InquiryStatus)));

                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(r.FullName))
                        .append(r.Company ? $("<span class='iq-sub'></span>").text(r.Company) : null)
                        .append($("<span class='iq-sub'></span>").text(r.Email))
                        .append($("<span class='iq-sub'></span>").text(r.Phone)));

                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(r.ProjectType))
                        .append($("<span class='iq-sub'></span>").text(r.ProjectLocation)));

                    $tr.append($("<td class='iq-msg'></td>").text(r.Message));

                    var $sel = buildSelect(inquiryStatuses, r.InquiryStatus);
                    var $note = $("<input type='text' class='iq-row-input' maxlength='500' placeholder='Admin notes...' />").val(r.AdminNotes || "");
                    var $btn = $("<button type='button' class='iq-btn-sm'>Save</button>").on("click", function() {
                        saveUpdate(updInqUrl, { inquiryId: r.InquiryId, status: $sel.val(), notes: $note.val() }, $btn);
                    });
                    $tr.append($("<td></td>").append(
                        $("<div class='iq-edit-stack'></div>").append($sel, $note, $("<div class='iq-row-actions'></div>").append($btn))
                    ));
                    $body.append($tr);
                });
            }

            function renderApplications(rows) {
                var $body = $("#appTableBody").empty();
                if (!rows || rows.length === 0) {
                    $body.html('<tr><td colspan="5" class="rk-empty">No career applications found.</td></tr>');
                    return;
                }

                rows.forEach(function(r) {
                    var $tr = $("<tr></tr>");
                    $tr.append($("<td></td>")
                        .append($("<div class='iq-mono'></div>").text(r.ReferenceCode))
                        .append($("<span class='iq-sub'></span>").text(r.CreatedAt))
                        .append($("<span class='rk-pill' style='margin-top:6px;'></span>").addClass(pillClass(r.ApplicationStatus)).text(r.ApplicationStatus)));

                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(r.FullName))
                        .append($("<span class='iq-sub'></span>").text(r.Email))
                        .append($("<span class='iq-sub'></span>").text(r.Phone)));

                    $tr.append($("<td></td>")
                        .append($("<strong></strong>").text(r.Position))
                        .append($("<span class='iq-sub'></span>").text(r.Experience)));

                    var $dl = $("<a class='iq-btn-outline-sm no-loader'></a>")
                        .attr("href", downloadBase + encodeURIComponent(r.ApplicationId))
                        .text("Download Resume");
                    $tr.append($("<td></td>")
                        .append($("<div class='iq-msg' style='margin-bottom:8px;'></div>").text(r.SummaryNote || "No summary provided."))
                        .append($dl)
                        .append(r.OriginalFileName ? $("<span class='iq-sub'></span>").text(r.OriginalFileName) : null));

                    var $sel = buildSelect(appStatuses, r.ApplicationStatus);
                    var $note = $("<input type='text' class='iq-row-input' maxlength='500' placeholder='HR notes...' />").val(r.AdminNotes || "");
                    var $btn = $("<button type='button' class='iq-btn-sm'>Save</button>").on("click", function() {
                        saveUpdate(updAppUrl, { applicationId: r.ApplicationId, status: $sel.val(), notes: $note.val() }, $btn);
                    });
                    $tr.append($("<td></td>").append(
                        $("<div class='iq-edit-stack'></div>").append($sel, $note, $("<div class='iq-row-actions'></div>").append($btn))
                    ));
                    $body.append($tr);
                });
            }

            function saveUpdate(url, payload, $btn) {
                $btn.prop("disabled", true).text("Saving...");
                $.ajax({
                    type: "POST",
                    url: url,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: JSON.stringify(payload),
                    success: function(res) {
                        var d = res && res.d;
                        if (d && d.Success) {
                            showNotice(d.Message, true);
                            loadInbox(true);
                        } else {
                            showNotice((d && d.Message) || "Update failed.", false);
                        }
                    },
                    error: function(xhr) {
                        showNotice("HTTP " + xhr.status + ": Failed to save update.", false);
                    },
                    complete: function() {
                        $btn.prop("disabled", false).text("Save");
                    }
                });
            }

            function loadInbox(keepNotice) {
                if (!keepNotice) $("#iqNotice").hide();
                $.ajax({
                    type: "POST",
                    url: getUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: JSON.stringify({
                        inquiryStatus: $("#iqInqStatus").val(),
                        applicationStatus: $("#iqAppStatus").val(),
                        search: $("#iqSearch").val()
                    }),
                    success: function(res) {
                        var data = res && res.d;
                        if (!data || !data.Success) {
                            showNotice((data && data.Message) || "Could not load inbox.", false);
                            return;
                        }

                        var s = data.Stats;
                        $("#kpiTotalInq").text(s.TotalInquiries);
                        $("#kpiNewInq").text(s.NewInquiries);
                        $("#kpiTotalApps").text(s.TotalApplications);
                        $("#kpiNewApps").text(s.NewApplications);

                        renderInquiries(data.Inquiries);
                        renderApplications(data.Applications);
                    },
                    error: function(xhr) {
                        showNotice("HTTP " + xhr.status + ": Failed to load inbox.", false);
                    }
                });
            }

            $("#btnIqSearch, #btnIqRefresh").on("click", function() { loadInbox(false); });
            $("#iqInqStatus, #iqAppStatus").on("change", function() { loadInbox(false); });
            $("#iqSearch").on("keydown", function(e) {
                if (e.key === "Enter") { e.preventDefault(); loadInbox(false); }
            });

            loadInbox(false);
        });
    </script>
</asp:Content>