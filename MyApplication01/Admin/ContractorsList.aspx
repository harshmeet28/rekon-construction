<%@ Page Title="Contractors & Vendors" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="ContractorsList.aspx.cs" Inherits="MyApplication01.Admin.ContractorsList" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .cv-filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 14px; }
        .cv-input, .cv-select {
            height: 38px;
            padding: 0 12px;
            border: 1px solid #d5e3dd;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .cv-input { min-width: 240px; flex: 1; max-width: 340px; }
        .cv-input:focus, .cv-select:focus { border-color: var(--rk-emerald); }

        .cv-notice { display: none; padding: 11px 14px; border-radius: 9px; font-size: 13px; font-weight: 600; margin-bottom: 14px; }
        .cv-notice.ok { display: block; background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; }
        .cv-notice.err { display: block; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .cv-table-wrap { overflow-x: auto; }
        .cv-table { width: 100%; border-collapse: collapse; min-width: 880px; font-size: 13px; }
        .cv-table th {
            text-align: left;
            padding: 12px;
            background: #f5f9f8;
            color: #527068;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 1px solid var(--rk-border);
            white-space: nowrap;
        }
        .cv-table td {
            padding: 12px;
            border-bottom: 1px solid #edf2ef;
            color: #34554c;
            vertical-align: middle;
        }
        .cv-table tbody tr:hover { background: #f9fcfb; }

        .cv-company { display: flex; align-items: center; gap: 11px; }
        .cv-logo {
            width: 38px;
            height: 38px;
            border-radius: 9px;
            background: #dff5ed;
            color: #075b55;
            font-weight: 800;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            flex-shrink: 0;
        }
        .cv-logo img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .cv-name { font-weight: 700; color: var(--rk-side-bg); display: block; }
        .cv-sub { display: block; font-size: 11.5px; color: var(--rk-muted); margin-top: 2px; }

        .cv-actions { display: flex; gap: 6px; flex-wrap: nowrap; }
        .cv-btn-xs {
            height: 30px;
            padding: 0 10px;
            border-radius: 6px;
            border: 1px solid #cfe0db;
            background: #fff;
            color: var(--rk-primary);
            font-size: 12px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
        }
        .cv-btn-xs:hover { background: #f0f9f5; }
        .cv-btn-del { border-color: #fecaca; color: #b91c1c; background: #fef2f2; }
        .cv-btn-del:hover { background: #fee2e2; }

        .cv-rating { font-weight: 700; color: #b45309; white-space: nowrap; }
        .cv-pagination {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 16px;
            font-size: 12.5px;
            color: var(--rk-muted);
        }
        .cv-pager-btns { display: flex; gap: 8px; }
        .cv-pager-btns button:disabled { opacity: 0.45; cursor: not-allowed; }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <!-- 1. HERO BANNER -->
    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Operations &bull; Partner Directory</div>
            <h1>Contractors &amp; Vendors</h1>
            <p>Maintain verified civil contractors, electricians, architects, and material suppliers with GST/PAN records and trade licenses.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/AddContractor.aspx") %>">+ Add New Contractor</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/ProjectsList.aspx") %>">Construction Projects</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/Dashboard.aspx") %>">Admin Dashboard</a>
            </div>
        </div>
    </section>

    <!-- 2. LIVE KPI CARDS -->
    <section class="rk-kpi-grid">
        <article class="rk-kpi">
            <div class="rk-kpi-label">Total Vendors</div>
            <div class="rk-kpi-val" id="kpiCvTotal">--</div>
            <div class="rk-kpi-sub" id="kpiCvCats">Across trade categories</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Active Partners</div>
            <div class="rk-kpi-val" id="kpiCvActive">--</div>
            <div class="rk-kpi-sub">Eligible for site assignment</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">GSTIN On File</div>
            <div class="rk-kpi-val" id="kpiCvGst">--</div>
            <div class="rk-kpi-sub">Registered tax billing records</div>
        </article>
        <article class="rk-kpi">
            <div class="rk-kpi-label">Average Rating</div>
            <div class="rk-kpi-val" id="kpiCvRating">--</div>
            <div class="rk-kpi-sub">Out of 5.00 vendor score</div>
        </article>
    </section>

    <!-- 3. DIRECTORY TABLE -->
    <section class="rk-panel">
        <div class="rk-panel-head">
            <div>
                <h2>Partner Directory</h2>
                <p>Server-side search, filtering, status toggles, and soft deletion</p>
            </div>
            <div style="display:flex;gap:8px;flex-wrap:wrap;">
                <button type="button" id="btnCvRefresh" class="rk-portal-btn-outline">Refresh</button>
                <a class="rk-portal-btn" href="<%= ResolveUrl("~/Admin/AddContractor.aspx") %>">+ Add Contractor</a>
            </div>
        </div>

        <div class="cv-filters">
            <input type="text" id="cvSearch" class="cv-input" placeholder="Search company, contact, city, GSTIN..." />
            <select id="cvCategory" class="cv-select">
                <option value="All">All Categories</option>
                <option value="Civil Construction">Civil Construction</option>
                <option value="Electrical">Electrical</option>
                <option value="Plumbing &amp; Sanitary">Plumbing &amp; Sanitary</option>
                <option value="Interior &amp; Finishing">Interior &amp; Finishing</option>
                <option value="Structural Engineering">Structural Engineering</option>
                <option value="HVAC">HVAC</option>
                <option value="Architecture">Architecture</option>
                <option value="Material Supplier">Material Supplier</option>
                <option value="Other">Other</option>
            </select>
            <select id="cvStatus" class="cv-select">
                <option value="2">All Statuses</option>
                <option value="1">Active Only</option>
                <option value="0">Inactive Only</option>
            </select>
            <button type="button" id="btnCvSearch" class="rk-portal-btn">Search</button>
        </div>

        <div id="cvNotice" class="cv-notice"></div>

        <div class="cv-table-wrap">
            <table class="cv-table">
                <thead>
                    <tr>
                        <th>Company</th>
                        <th>Category</th>
                        <th>Contact</th>
                        <th>Location &amp; GSTIN</th>
                        <th>Rating</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="cvTableBody">
                    <tr><td colspan="7" class="rk-empty">Loading contractors...</td></tr>
                </tbody>
            </table>
        </div>

        <div class="cv-pagination">
            <span id="cvPageInfo">Page 1</span>
            <div class="cv-pager-btns">
                <button type="button" id="cvPrevBtn" class="rk-portal-btn-outline" disabled>Previous</button>
                <button type="button" id="cvNextBtn" class="rk-portal-btn-outline" disabled>Next</button>
            </div>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var listUrl = "<%= ResolveUrl("~/Admin/ContractorsList.aspx/GetContractors") %>";
            var toggleUrl = "<%= ResolveUrl("~/Admin/ContractorsList.aspx/ToggleContractorStatus") %>";
            var deleteUrl = "<%= ResolveUrl("~/Admin/ContractorsList.aspx/DeleteContractor") %>";
            var editBaseUrl = "<%= ResolveUrl("~/Admin/AddContractor.aspx?id=") %>";
            var appRoot = "<%= ResolveUrl("~/") %>";

            var currentPage = 1;

            function resolveAsset(raw) {
                if (!raw) return "";
                if (raw.indexOf("~/") === 0) return appRoot + raw.substring(2);
                return raw;
            }

            function showNotice(msg, isError) {
                $("#cvNotice").attr("class", "cv-notice " + (isError ? "err" : "ok")).text(msg);
            }

            function hideNotice() {
                $("#cvNotice").attr("class", "cv-notice").text("");
            }

            function renderRows(items) {
                var $tbody = $("#cvTableBody").empty();
                if (!items || items.length === 0) {
                    $tbody.html('<tr><td colspan="7" class="rk-empty">No contractors found. Click <strong>+ Add Contractor</strong> to create your first partner record.</td></tr>');
                    return;
                }

                items.forEach(function(c) {
                    var $tr = $("<tr></tr>");

                    var $logo = $("<div class='cv-logo'></div>");
                    var imgUrl = resolveAsset(c.LogoPath);
                    if (imgUrl) {
                        var $img = $("<img>").attr("src", imgUrl).attr("alt", c.CompanyName);
                        $img.on("error", function() { $logo.empty().text(c.Initials || "CV"); });
                        $logo.append($img);
                    } else {
                        $logo.text(c.Initials || "CV");
                    }

                    var $companyMeta = $("<div></div>")
                        .append($("<span class='cv-name'></span>").text(c.CompanyName))
                        .append($("<span class='cv-sub'></span>").text("ID #" + c.ContractorId + " \u2022 Added " + c.CreatedAt));
                    $tr.append($("<td></td>").append($("<div class='cv-company'></div>").append($logo, $companyMeta)));

                    $tr.append($("<td></td>").append($("<span class='rk-pill rk-pill-blue'></span>").text(c.Category)));

                    $tr.append($("<td></td>")
                        .append($("<div></div>").text(c.ContactPerson))
                        .append($("<span class='cv-sub'></span>").text(c.Phone + " \u2022 " + c.Email)));

                    $tr.append($("<td></td>")
                        .append($("<div></div>").text(c.City + ", " + c.State))
                        .append($("<span class='cv-sub'></span>").text(c.GSTIN ? "GSTIN: " + c.GSTIN : "GSTIN not provided")));

                    $tr.append($("<td></td>").append($("<span class='cv-rating'></span>").text("\u2605 " + Number(c.Rating || 0).toFixed(2))));

                    var $pill = $("<span class='rk-pill'></span>")
                        .addClass(c.IsActive ? "rk-pill-green" : "rk-pill-red")
                        .text(c.IsActive ? "Active" : "Inactive");
                    $tr.append($("<td></td>").append($pill));

                    var $actions = $("<div class='cv-actions'></div>");
                    $actions.append($("<a class='cv-btn-xs'></a>").attr("href", editBaseUrl + encodeURIComponent(c.ContractorId)).text("Edit"));

                    var docUrl = resolveAsset(c.LicenseDocPath);
                    if (docUrl) {
                        $actions.append($("<a class='cv-btn-xs' target='_blank' rel='noopener'></a>").attr("href", docUrl).text("License"));
                    }

                    var $toggle = $("<button type='button' class='cv-btn-xs'></button>").text(c.IsActive ? "Disable" : "Enable");
                    $toggle.on("click", function() { toggleStatus(c.ContractorId, c.CompanyName, c.IsActive); });
                    $actions.append($toggle);

                    var $del = $("<button type='button' class='cv-btn-xs cv-btn-del'></button>").text("Delete");
                    $del.on("click", function() { deleteContractor(c.ContractorId, c.CompanyName); });
                    $actions.append($del);

                    $tr.append($("<td></td>").append($actions));
                    $tbody.append($tr);
                });
            }

            function loadList(keepNotice) {
                if (!keepNotice) hideNotice();

                $.ajax({
                    type: "POST",
                    url: listUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    skipLoader: true,
                    data: JSON.stringify({
                        search: $("#cvSearch").val(),
                        category: $("#cvCategory").val(),
                        status: parseInt($("#cvStatus").val(), 10),
                        page: currentPage
                    }),
                    success: function(res) {
                        var data = res && res.d;
                        if (!data || !data.Success) {
                            showNotice((data && data.Message) || "Failed to load contractors.", true);
                            return;
                        }

                        var s = data.Stats;
                        $("#kpiCvTotal").text(s.TotalContractors);
                        $("#kpiCvCats").text(s.UniqueCategories + " active trade categories");
                        $("#kpiCvActive").text(s.ActiveContractors);
                        $("#kpiCvGst").text(s.GstVerifiedCount);
                        $("#kpiCvRating").text(Number(s.AvgRating || 0).toFixed(2));

                        currentPage = data.CurrentPage;
                        renderRows(data.Items);

                        $("#cvPageInfo").text("Page " + data.CurrentPage + " of " + data.TotalPages + " (" + data.TotalRecords + " total)");
                        $("#cvPrevBtn").prop("disabled", data.CurrentPage <= 1);
                        $("#cvNextBtn").prop("disabled", data.CurrentPage >= data.TotalPages);
                    },
                    error: function(xhr) {
                        showNotice("HTTP " + xhr.status + ": Could not load contractors.", true);
                    }
                });
            }

            function toggleStatus(id, name, currentlyActive) {
                $.ajax({
                    type: "POST",
                    url: toggleUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ contractorId: id }),
                    success: function(res) {
                        var d = res && res.d;
                        if (d && d.Success) {
                            showNotice(name + " marked " + (currentlyActive ? "Inactive" : "Active") + ".", false);
                            loadList(true);
                        } else {
                            showNotice((d && d.Message) || "Could not update status.", true);
                        }
                    },
                    error: function(xhr) {
                        showNotice("HTTP " + xhr.status + ": Failed to update status.", true);
                    }
                });
            }

            function deleteContractor(id, name) {
                if (!confirm("Remove contractor \"" + name + "\" from the directory? (Soft delete — can be restored in SQL)")) return;

                $.ajax({
                    type: "POST",
                    url: deleteUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ contractorId: id }),
                    success: function(res) {
                        var d = res && res.d;
                        if (d && d.Success) {
                            showNotice(name + " removed successfully.", false);
                            loadList(true);
                        } else {
                            showNotice((d && d.Message) || "Could not remove contractor.", true);
                        }
                    },
                    error: function(xhr) {
                        showNotice("HTTP " + xhr.status + ": Failed to remove contractor.", true);
                    }
                });
            }

            $("#btnCvSearch").on("click", function() { currentPage = 1; loadList(false); });
            $("#cvSearch").on("keydown", function(e) {
                if (e.key === "Enter") { e.preventDefault(); currentPage = 1; loadList(false); }
            });
            $("#cvCategory, #cvStatus").on("change", function() { currentPage = 1; loadList(false); });
            $("#btnCvRefresh").on("click", function() { loadList(false); });
            $("#cvPrevBtn").on("click", function() { if (currentPage > 1) { currentPage--; loadList(false); } });
            $("#cvNextBtn").on("click", function() { currentPage++; loadList(false); });

            loadList(false);
        });
    </script>
</asp:Content>