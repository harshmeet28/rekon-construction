<%@ Page Title="Broker Memberships" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Memberships.aspx.cs" Inherits="MyApplication01.Agent.Memberships" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ms-code {
            background: rgba(255, 255, 255, 0.18);
            padding: 2px 7px;
            border-radius: 5px;
            color: #fff;
            font-weight: 700;
        }
        .ms-active-box {
            background: #fff;
            border: 1px solid #6ee7b7;
            border-left: 5px solid #10b995;
            border-radius: 12px;
            padding: 20px 24px;
            margin-bottom: 22px;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            box-shadow: var(--rk-shadow);
        }
        .ms-active-box h3 { margin: 0 0 6px; color: #032f35; font-size: 18px; }
        .ms-meta { font-size: 13px; color: #475569; line-height: 1.65; }
        .ms-active-btns { display: flex; flex-wrap: wrap; gap: 10px; }
        .ms-btn-sm {
            padding: 9px 16px;
            border-radius: 8px;
            border: none;
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
        }
        .ms-btn-teal { background: #075b55; color: #fff; }
        .ms-btn-teal:hover { background: #10b995; color: #fff; }
        .ms-btn-light { background: #e2ece9; color: #032f35; }
        .ms-btn-amber { background: #fef3c7; color: #92400e; border: 1px solid #fcd34d; }
        .ms-controls {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 22px;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 14px;
        }
        .ms-cycle-group { display: flex; gap: 8px; flex-wrap: wrap; }
        .ms-cycle-btn {
            padding: 9px 18px;
            border-radius: 999px;
            border: 1px solid #cbd9d5;
            background: #fff;
            color: #183b3a;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }
        .ms-cycle-btn.active { background: #032f35; border-color: #032f35; color: #fff; }
        .ms-auto-label {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            font-weight: 700;
            color: #032f35;
            cursor: pointer;
        }
        .ms-toast {
            display: none;
            padding: 13px 16px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 18px;
        }
        .ms-toast.ok { display: block; background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .ms-toast.err { display: block; background: #fef2f2; border: 1px solid #fca5a5; color: #991b1b; }
        .ms-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 22px;
        }
        .ms-card {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 16px;
            padding: 28px 24px;
            display: flex;
            flex-direction: column;
            box-shadow: var(--rk-shadow);
            position: relative;
        }
        .ms-card.tier-ELITE {
            border: 2px solid #10b995;
            box-shadow: 0 12px 30px rgba(16, 185, 149, .14);
        }
        .ms-tier-tag {
            display: inline-block;
            align-self: flex-start;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: .8px;
            background: #ecfdf5;
            color: #065f46;
            margin-bottom: 12px;
        }
        .ms-card.tier-ELITE .ms-tier-tag { background: #032f35; color: #34d399; }
        .ms-card h3 { margin: 0 0 8px; color: #032f35; font-size: 22px; }
        .ms-quota { font-size: 14px; font-weight: 800; color: #057a55; margin-bottom: 16px; }
        .ms-price { font-size: 32px; font-weight: 900; color: #032f35; line-height: 1.1; }
        .ms-price-note { font-size: 12px; color: #64748b; margin: 4px 0 18px; }
        .ms-feat { font-size: 13.5px; color: #475569; line-height: 1.7; margin: 0 0 22px; flex: 1; }
        .ms-sub-btn {
            width: 100%;
            height: 44px;
            border: none;
            border-radius: 10px;
            background: #075b55;
            color: #fff;
            font-size: 14px;
            font-weight: 800;
            cursor: pointer;
        }
        .ms-sub-btn:hover:not(:disabled) { background: #10b995; }
        .ms-sub-btn:disabled { opacity: 0.65; cursor: not-allowed; }
        @media (max-width: 960px) { .ms-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Agent / Broker Portal &bull; SaaS Plans</div>
            <h1>Broker SaaS Memberships</h1>
            <p>Choose your monthly Click-to-Claim lead quota and billing cycle. Use coupon <code class="ms-code">AGENT15</code> at checkout for 15% off.</p>
            <div class="rk-hero-actions">
                <a href="<%= ResolveUrl("~/Cart.aspx") %>" class="rk-hero-btn">Go to Cart &rarr;</a>
                <a href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>" class="rk-hero-btn">Lead Marketplace</a>
                <a href="<%= ResolveUrl("~/Agent/Dashboard.aspx") %>" class="rk-hero-btn">Agent Dashboard</a>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlServerAlert" runat="server" Visible="false" CssClass="ms-toast ok">
        <asp:Label ID="lblServerAlert" runat="server" />
    </asp:Panel>

    <!-- ACTIVE SUBSCRIPTION STATUS -->
    <asp:Panel ID="pnlActiveSub" runat="server" Visible="false" CssClass="ms-active-box">
        <div>
            <h3>Active Plan: <asp:Label ID="lblActivePlan" runat="server" /></h3>
            <div class="ms-meta">
                Monthly Lead Clicks Used: <strong><asp:Label ID="lblQuotaUsage" runat="server" /></strong> &bull;
                Valid Until: <strong><asp:Label ID="lblValidUntil" runat="server" /></strong> &bull;
                Auto-Pay Renewal: <strong><asp:Label ID="lblAutoPayState" runat="server" /></strong>
            </div>
        </div>
        <div class="ms-active-btns">
            <a href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>" class="ms-btn-sm ms-btn-teal">Get Leads &rarr;</a>
            <asp:Button ID="btnToggleAutoPay" runat="server" CssClass="ms-btn-sm ms-btn-light" OnClick="btnToggleAutoPay_Click" />
            <asp:Button ID="btnSimulateRenewal" runat="server" Text="Simulate Auto-Pay Renewal (Dev)"
                CssClass="ms-btn-sm ms-btn-amber" OnClick="btnSimulateRenewal_Click"
                OnClientClick="return confirm('Simulate automatic Razorpay renewal and generate a fresh GST invoice?');" />
        </div>
    </asp:Panel>

    <!-- BILLING DURATION & AUTO-PAY CONTROLS -->
    <div class="ms-controls">
        <div class="ms-cycle-group" id="cycleSelector">
            <button type="button" class="ms-cycle-btn" data-months="3">3 Months</button>
            <button type="button" class="ms-cycle-btn" data-months="6">6 Months</button>
            <button type="button" class="ms-cycle-btn active" data-months="12">1 Year (Best Value)</button>
        </div>

        <label class="ms-auto-label">
            <input type="checkbox" id="chkAutoRenew" checked="checked" />
            Enable Razorpay Auto-Payment Renewal
        </label>
    </div>

    <div id="planToast" class="ms-toast"></div>

    <!-- PLAN CARDS -->
    <div class="ms-grid">
        <asp:Repeater ID="rptPlans" runat="server">
            <ItemTemplate>
                <article class='ms-card tier-<%# Server.HtmlEncode(Convert.ToString(Eval("PlanCode"))) %>'>
                    <span class="ms-tier-tag"><%# Server.HtmlEncode(Convert.ToString(Eval("PlanCode"))) %> TIER</span>
                    <h3><%# Server.HtmlEncode(Convert.ToString(Eval("PlanName"))) %></h3>
                    <div class="ms-quota">Up to <%# Eval("MonthlyLeadLimit") %> Lead Click(s) / Month</div>

                    <div class="ms-price"
                         data-p3='<%# Eval("Price3MonthsINR") %>'
                         data-p6='<%# Eval("Price6MonthsINR") %>'
                         data-p12='<%# Eval("Price1YearINR") %>'>
                        ₹<%# Convert.ToDecimal(Eval("Price1YearINR")).ToString("N0", new System.Globalization.CultureInfo("en-IN")) %>
                    </div>
                    <div class="ms-price-note">for <span class="cycle-label">1 Year</span> + 18% GST</div>

                    <p class="ms-feat"><%# Server.HtmlEncode(Convert.ToString(Eval("FeaturesSummary"))) %></p>

                    <button type="button"
                            class="ms-sub-btn"
                            data-plan-id='<%# Eval("PlanId") %>'>
                        Add Plan to Cart &rarr;
                    </button>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <script type="text/javascript">
        (function () {
            var selectedMonths = 12;
            var addPlanUrl = "<%= ResolveUrl("~/Agent/Memberships.aspx/AddPlanToCart") %>";
            var cartUrl = "<%= ResolveUrl("~/Cart.aspx") %>";

            function formatINR(num) {
                return "₹" + Math.round(Number(num || 0)).toLocaleString("en-IN");
            }

            function refreshDisplayedPrices() {
                var labelText = selectedMonths === 3 ? "3 Months" : (selectedMonths === 6 ? "6 Months" : "1 Year");
                $(".cycle-label").text(labelText);

                $(".ms-price").each(function () {
                    var $el = $(this);
                    var key = selectedMonths === 3 ? "data-p3" : (selectedMonths === 6 ? "data-p6" : "data-p12");
                    $el.text(formatINR($el.attr(key)));
                });
            }

            $(document).ready(function () {
                $("#cycleSelector .ms-cycle-btn").on("click", function () {
                    $("#cycleSelector .ms-cycle-btn").removeClass("active");
                    $(this).addClass("active");
                    selectedMonths = parseInt($(this).attr("data-months"), 10) || 12;
                    refreshDisplayedPrices();
                });

                $(".ms-sub-btn").on("click", function () {
                    var $btn = $(this);
                    var planId = parseInt($btn.attr("data-plan-id"), 10);
                    var autoRenew = $("#chkAutoRenew").is(":checked");
                    var $toast = $("#planToast");

                    $btn.prop("disabled", true).text("Adding to Cart...");

                    $.ajax({
                        type: "POST",
                        url: addPlanUrl,
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        data: JSON.stringify({
                            planId: planId,
                            billingMonths: selectedMonths,
                            autoRenew: autoRenew
                        }),
                        success: function (res) {
                            var data = res.d;
                            if (data && data.Success) {
                                window.location.href = cartUrl;
                            } else {
                                $toast.removeClass("ok").addClass("err").text(data ? data.Message : "Could not add membership to cart.");
                                $btn.prop("disabled", false).text("Add Plan to Cart \u2192");
                            }
                        },
                        error: function (xhr) {
                            $toast.removeClass("ok").addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                            $btn.prop("disabled", false).text("Add Plan to Cart \u2192");
                        }
                    });
                });
            });
        })();
    </script>
</asp:Content>