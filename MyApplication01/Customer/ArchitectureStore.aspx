<%@ Page Title="Architecture Store" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="ArchitectureStore.aspx.cs" Inherits="MyApplication01.Customer.ArchitectureStore" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .st-bar {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: 12px;
            padding: 15px 18px;
            margin-bottom: 20px;
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
            justify-content: space-between;
            box-shadow: var(--rk-shadow);
        }
        .st-cats { display: flex; flex-wrap: wrap; gap: 7px; }
        .st-cat-btn {
            padding: 7px 14px;
            border-radius: 999px;
            border: 1px solid #cbd9d5;
            background: #fff;
            color: var(--rk-text);
            font-size: 12.5px;
            font-weight: 700;
            text-decoration: none;
            transition: all 0.15s ease;
        }
        .st-cat-btn.active, .st-cat-btn:hover {
            background: var(--rk-side-bg);
            border-color: var(--rk-side-bg);
            color: #fff;
        }
        .st-search { display: flex; gap: 8px; }
        .st-search input[type="text"] {
            height: 38px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            min-width: 210px;
            outline: none;
        }
        .st-search input[type="text"]:focus { border-color: var(--rk-emerald); }
        .st-toast {
            display: none;
            padding: 13px 18px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 13.5px;
            font-weight: 700;
        }
        .st-toast.ok { display: block; background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .st-toast.err { display: block; background: #fef2f2; border: 1px solid #fca5a5; color: #991b1b; }
        .st-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 22px;
        }
        .st-card {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            overflow: hidden;
            display: flex;
            flex-direction: column;
            box-shadow: var(--rk-shadow);
            transition: transform 0.2s ease, border-color 0.2s ease;
        }
        .st-card:hover { transform: translateY(-4px); border-color: var(--rk-emerald); }
        .st-img-wrap { position: relative; height: 195px; overflow: hidden; background: #e8f0ee; }
        .st-img-wrap img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .st-badge {
            position: absolute;
            top: 12px;
            left: 12px;
            background: rgba(3, 47, 53, 0.9);
            color: #6ee7b7;
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
        }
        .st-body { padding: 18px; display: flex; flex-direction: column; flex: 1; }
        .st-body h3 { margin: 0 0 6px; font-size: 17px; color: var(--rk-side-bg); }
        .st-specs { font-size: 12px; color: #5b7672; margin-bottom: 10px; font-weight: 600; }
        .st-desc { font-size: 13px; color: #475569; line-height: 1.6; margin: 0 0 14px; flex: 1; }
        .st-price-box {
            background: #f4faf8;
            border: 1px solid #d5ebe4;
            border-radius: 10px;
            padding: 12px;
            margin-bottom: 14px;
        }
        .st-price-row {
            display: flex;
            justify-content: space-between;
            align-items: baseline;
            margin-bottom: 5px;
            font-size: 12.5px;
        }
        .st-price-row strong { color: var(--rk-side-bg); font-size: 15px; }
        .st-fee strong { color: #057a55; font-size: 16px; }
        .st-policy { font-size: 11px; color: var(--rk-muted); margin-top: 6px; line-height: 1.45; }
        .st-actions { display: grid; grid-template-columns: 1fr auto; gap: 8px; }
        .st-btn-cart {
            padding: 10px 14px;
            border: none;
            border-radius: 8px;
            background: var(--rk-primary);
            color: #fff;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }
        .st-btn-cart:hover:not(:disabled) { background: var(--rk-emerald); }
        .st-btn-cart:disabled { opacity: 0.65; cursor: not-allowed; }
        .st-btn-emi {
            padding: 10px 12px;
            border: 1px solid var(--rk-primary);
            border-radius: 8px;
            background: #fff;
            color: var(--rk-primary);
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
        }
        .st-btn-emi:hover { background: #ecfdf5; }

        .emi-bg {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(3, 47, 53, 0.6);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 18px;
        }
        .emi-bg.open { display: flex; }
        .emi-box { width: 100%; max-width: 480px; background: #fff; border-radius: 14px; padding: 24px; }
        .emi-box h3 { margin: 0 0 6px; color: var(--rk-side-bg); }
        .emi-row { margin: 14px 0; }
        .emi-row label { display: flex; justify-content: space-between; font-size: 12.5px; font-weight: 700; margin-bottom: 6px; }
        .emi-row input[type="range"] { width: 100%; accent-color: var(--rk-primary); }
        .emi-result { background: var(--rk-side-bg); color: #fff; border-radius: 10px; padding: 16px; margin: 16px 0; }
        .emi-result strong { font-size: 24px; color: #34d399; display: block; margin: 4px 0; }
        .st-empty-box {
            background: var(--rk-surface);
            border: 1px dashed #b9d4cc;
            border-radius: var(--rk-radius);
            padding: 36px 24px;
            text-align: center;
            color: var(--rk-muted);
            font-size: 14px;
        }
        @media (max-width: 1020px) { .st-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @media (max-width: 660px) {
            .st-grid { grid-template-columns: 1fr; }
            .st-search { width: 100%; }
            .st-search input[type="text"] { flex: 1; min-width: 0; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Architecture Store &bull; Blueprint Catalog</div>
            <h1>Architecture &amp; Construction Projects</h1>
            <p>
                Select a blueprint across sectors. Pay only the architectural booking fee today—adjustable against the final
                construction value if you proceed, or refundable after the listed processing deduction if cancelled.
            </p>
            <div class="rk-hero-actions">
                <a href="<%= ResolveUrl("~/Cart.aspx") %>" class="rk-hero-btn">Go to Cart &amp; Checkout &rarr;</a>
                <a href="<%= ResolveUrl("~/Customer/MyBookings.aspx") %>" class="rk-hero-btn">My Bookings &amp; Refunds</a>
            </div>
        </div>
    </section>

    <div class="st-bar">
        <div class="st-cats">
            <a class='st-cat-btn <%= SelectedCategoryId == 0 ? "active" : "" %>'
               href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>">All</a>
            <asp:Repeater ID="rptCategories" runat="server">
                <ItemTemplate>
                    <a class='st-cat-btn <%# Convert.ToInt32(Eval("CategoryId")) == SelectedCategoryId ? "active" : "" %>'
                       href='<%# ResolveUrl("~/Customer/ArchitectureStore.aspx?cat=" + Eval("CategoryId")) %>'>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("CategoryName"))) %>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <div class="st-search">
            <asp:TextBox ID="txtSearch" runat="server" MaxLength="120" placeholder="Search villa, bridge, hospital..." />
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="rk-portal-btn" OnClick="btnSearch_Click" />
        </div>
    </div>

    <div id="storeToast" class="st-toast" role="status" aria-live="polite"></div>

    <% if (!HasProjects) { %>
        <div class="st-empty-box">
            No matching architecture projects were found. Clear your search filter or choose <strong>All</strong> categories.
        </div>
    <% } %>

    <div class="st-grid">
        <asp:Repeater ID="rptStoreProjects" runat="server">
            <ItemTemplate>
                <article class="st-card">
                    <div class="st-img-wrap">
                        <img src='<%# Server.HtmlEncode(ResolveImage(Eval("ImageUrl"))) %>'
                             alt='<%# Server.HtmlEncode(Convert.ToString(Eval("Title"))) %>'
                             loading="lazy"
                             onerror="this.onerror=null;this.src='<%: FallbackProjectImage %>';" />
                        <span class="st-badge"><%# Server.HtmlEncode(Convert.ToString(Eval("CategoryName"))) %></span>
                    </div>
                    <div class="st-body">
                        <h3><%# Server.HtmlEncode(Convert.ToString(Eval("Title"))) %></h3>
                        <div class="st-specs">
                            <%# Server.HtmlEncode(Convert.ToString(Eval("AreaSpec"))) %> &bull; Est. <%# Eval("EstimatedDurationMonths") %> Months &bull; <%# Server.HtmlEncode(Convert.ToString(Eval("LocationScope"))) %>
                        </div>
                        <p class="st-desc"><%# Server.HtmlEncode(Convert.ToString(Eval("Description"))) %></p>

                        <div class="st-price-box">
                            <div class="st-price-row">
                                <span>Est. Construction Cost:</span>
                                <strong><%# FormatInrShort(Eval("EstimatedConstructionCostINR")) %></strong>
                            </div>
                            <div class="st-price-row st-fee">
                                <span>Architectural Booking Fee:</span>
                                <strong><%# FormatInrExact(Eval("BookingFeeINR")) %></strong>
                            </div>
                            <div class="st-policy">
                                Adjustable if constructed &bull; <%# Eval("CancellationDeductionPct", "{0:0.##}") %>% deduction if cancelled &bull; +18% GST at checkout
                            </div>
                        </div>

                        <div class="st-actions">
                            <button type="button"
                                    class="st-btn-cart js-add-cart"
                                    data-project-id='<%# Eval("ProjectId") %>'>
                                Add Booking to Cart
                            </button>
                            <button type="button"
                                    class="st-btn-emi"
                                    data-title='<%# Server.HtmlEncode(Convert.ToString(Eval("Title"))) %>'
                                    data-cost='<%# Eval("EstimatedConstructionCostINR") %>'
                                    data-fee='<%# Eval("BookingFeeINR") %>'>
                                EMI Plan
                            </button>
                        </div>
                    </div>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <!-- MORTGAGE / EMI ESTIMATOR MODAL -->
    <div id="emiModal" class="emi-bg">
        <div class="emi-box">
            <h3 id="emiTitle">Mortgage / EMI Estimator</h3>
            <small id="emiCostSubtitle" style="color:#5b7672;"></small>

            <div class="emi-row">
                <label><span>Down Payment (of net cost)</span><span id="emiDownLbl">20%</span></label>
                <input type="range" id="emiDownRange" min="10" max="60" step="5" value="20" />
            </div>

            <div class="emi-row">
                <label><span>Loan Tenure</span><span id="emiTenureLbl">15 Years</span></label>
                <input type="range" id="emiTenureRange" min="3" max="25" step="1" value="15" />
            </div>

            <div class="emi-row">
                <label><span>Interest Rate (p.a.)</span><span id="emiRateLbl">8.75%</span></label>
                <input type="range" id="emiRateRange" min="7" max="14" step="0.25" value="8.75" />
            </div>

            <div class="emi-result">
                <small style="color:#a7f3d0;">Estimated Monthly Construction EMI</small>
                <strong id="emiMonthlyVal">&#8377;0 / mo</strong>
                <small id="emiSummaryLine" style="color:#d1fae5;"></small>
            </div>

            <div style="text-align:right;">
                <button type="button" id="btnCloseEmi" class="rk-portal-btn">Close</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        (function () {
            var addCartUrl = "<%= ResolveUrl("~/Customer/ArchitectureStore.aspx/AddProjectToCart") %>";
            var cartUrl = "<%= ResolveUrl("~/Cart.aspx") %>";
            var activeEstCost = 0;
            var activeBookingFee = 0;

            function formatINR(n) {
                return "\u20B9" + Math.round(n || 0).toLocaleString("en-IN");
            }

            function recalcEmi() {
                var downPct = parseFloat($("#emiDownRange").val()) || 0;
                var years = parseInt($("#emiTenureRange").val(), 10) || 1;
                var annualRate = parseFloat($("#emiRateRange").val()) || 0;

                var netProjectCost = Math.max(0, activeEstCost - activeBookingFee);
                var downAmount = netProjectCost * (downPct / 100);
                var principal = Math.max(0, netProjectCost - downAmount);
                var months = years * 12;

                $("#emiDownLbl").text(downPct + "% (" + formatINR(downAmount) + ")");
                $("#emiTenureLbl").text(years + " Years (" + months + " months)");
                $("#emiRateLbl").text(annualRate.toFixed(2) + "%");

                var emi;
                if (annualRate <= 0) {
                    emi = principal / months;
                } else {
                    var r = (annualRate / 12) / 100;
                    var factor = Math.pow(1 + r, months);
                    emi = (principal * r * factor) / (factor - 1);
                }

                $("#emiMonthlyVal").text(formatINR(emi) + " / mo");
                $("#emiSummaryLine").text(
                    "Financed Principal: " + formatINR(principal) +
                    " (after adjusting " + formatINR(activeBookingFee) + " booking fee)"
                );
            }

            $(document).ready(function () {
                $(".st-btn-emi").on("click", function () {
                    activeEstCost = parseFloat($(this).attr("data-cost")) || 0;
                    activeBookingFee = parseFloat($(this).attr("data-fee")) || 0;
                    $("#emiTitle").text($(this).attr("data-title"));
                    $("#emiCostSubtitle").text("Estimated Cost: " + formatINR(activeEstCost) + " | Booking Fee: " + formatINR(activeBookingFee));
                    recalcEmi();
                    $("#emiModal").addClass("open");
                });

                $("#emiDownRange, #emiTenureRange, #emiRateRange").on("input", recalcEmi);
                $("#btnCloseEmi").on("click", function () { $("#emiModal").removeClass("open"); });
                $("#emiModal").on("click", function (e) { if (e.target === this) $(this).removeClass("open"); });

                // Scoped strictly to .js-add-cart so #btnCloseEmi never triggers checkout AJAX
                $(".js-add-cart").on("click", function () {
                    var $btn = $(this);
                    var projId = parseInt($btn.attr("data-project-id"), 10);
                    var $toast = $("#storeToast");

                    if (!projId || projId <= 0 || $btn.prop("disabled")) return;

                    $btn.prop("disabled", true).text("Adding...");

                    $.ajax({
                        type: "POST",
                        url: addCartUrl,
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        data: JSON.stringify({ projectId: projId }),
                        success: function (res) {
                            var data = res && res.d;
                            if (data && data.Success) {
                                $toast.removeClass("err").addClass("ok").empty()
                                    .append($("<span></span>").text(data.Message + " \u2014 "))
                                    .append($("<a></a>").attr("href", cartUrl)
                                        .css({ color: "#032f35", "text-decoration": "underline" })
                                        .text("Proceed to Cart & Checkout \u2192"));
                            } else {
                                $toast.removeClass("ok").addClass("err")
                                    .text((data && data.Message) || "Could not add to cart.");
                            }
                        },
                        error: function (xhr) {
                            $toast.removeClass("ok").addClass("err")
                                .text("Error (" + xhr.status + "): " + xhr.statusText);
                        },
                        complete: function () {
                            $btn.prop("disabled", false).text("Add Booking to Cart");
                        }
                    });
                });
            });
        })();
    </script>
</asp:Content>