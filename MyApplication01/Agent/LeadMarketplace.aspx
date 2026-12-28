<%@ Page Title="Lead Marketplace" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="LeadMarketplace.aspx.cs" Inherits="MyApplication01.Agent.LeadMarketplace" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .lm-hero-flex {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 18px;
        }
        .lm-meter-pill {
            position: relative;
            z-index: 1;
            background: rgba(255, 255, 255, 0.13);
            border: 1px solid rgba(167, 243, 208, 0.45);
            border-radius: 14px;
            padding: 14px 22px;
            text-align: right;
            min-width: 195px;
        }
        .lm-meter-pill small { display: block; color: #a7f3d0; font-size: 11.5px; font-weight: 600; }
        .lm-meter-pill strong { display: block; font-size: 26px; color: #ffffff; line-height: 1.2; margin: 3px 0; }
        .lm-toast {
            display: none;
            padding: 13px 16px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 18px;
        }
        .lm-toast.ok { display: block; background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; }
        .lm-toast.err { display: block; background: #fef2f2; border: 1px solid #fca5a5; color: #991b1b; }
        .lm-warn {
            background: #fffbeb;
            border: 1px solid #fcd34d;
            color: #92400e;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            font-size: 13.5px;
        }
        .lm-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
        }
        .lm-card {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 22px;
            display: flex;
            flex-direction: column;
            box-shadow: var(--rk-shadow);
            transition: border-color 0.15s, transform 0.15s;
        }
        .lm-card:hover { border-color: var(--rk-emerald); transform: translateY(-2px); }
        .lm-cat {
            align-self: flex-start;
            padding: 4px 10px;
            border-radius: 6px;
            background: #ecfdf5;
            color: #065f46;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
            margin-bottom: 10px;
        }
        .lm-card h3 { margin: 0 0 8px; color: var(--rk-side-bg); font-size: 17px; }
        .lm-details {
            font-size: 13px;
            color: #475569;
            line-height: 1.75;
            margin-bottom: 16px;
            flex: 1;
        }
        .lm-locked {
            background: #f4faf8;
            border: 1px dashed #99f6e4;
            border-radius: 8px;
            padding: 9px 12px;
            font-size: 12px;
            color: #0f766e;
            margin-bottom: 14px;
        }
        .lm-claim-btn {
            width: 100%;
            height: 42px;
            border: none;
            border-radius: 8px;
            background: var(--rk-primary);
            color: #fff;
            font-size: 13.5px;
            font-weight: 800;
            cursor: pointer;
            transition: background 0.15s;
        }
        .lm-claim-btn:hover:not(:disabled) { background: var(--rk-emerald); }
        .lm-claim-btn:disabled { background: #94a3b8; cursor: not-allowed; }
        .lm-empty-box {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 32px;
            text-align: center;
            color: var(--rk-muted);
            font-size: 13.5px;
        }
        @media (max-width: 960px) { .lm-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @media (max-width: 640px) {
            .lm-grid { grid-template-columns: 1fr; }
            .lm-meter-pill { width: 100%; text-align: left; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="lm-hero-flex">
            <div class="rk-hero-inner">
                <div class="rk-kicker"><span class="rk-kicker-dot"></span> Agent / Broker Portal &bull; Live Leads</div>
                <h1>Click-to-Claim Lead Marketplace</h1>
                <p>Click <strong>Get Lead</strong> to lock an open customer booking to your account and unlock their direct phone and email.</p>
                <div class="rk-hero-actions">
                    <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/MyLeads.aspx") %>">My Claimed Leads</a>
                    <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>">Upgrade Plan</a>
                    <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/Dashboard.aspx") %>">Agent Dashboard</a>
                </div>
            </div>
            <div class="lm-meter-pill">
                <small><asp:Label ID="lblPlanBadge" runat="server" Text="No Active Plan" /></small>
                <strong id="quotaCounter"><asp:Label ID="lblQuotaCount" runat="server" Text="0 / 0" /></strong>
                <small>Monthly Lead Clicks Used</small>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlNoSubWarning" runat="server" Visible="false" CssClass="lm-warn">
        <div>
            <strong>Active Membership Required:</strong> Subscribe to Basic (1 lead/mo), Gold (10 leads/mo), or Elite (50 leads/mo) to claim leads.
        </div>
        <a href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>" class="rk-portal-btn">View Plans &rarr;</a>
    </asp:Panel>

    <div id="claimToast" class="lm-toast" role="status" aria-live="polite"></div>

    <asp:Panel ID="pnlNoLeads" runat="server" Visible="false" CssClass="lm-empty-box">
        No unassigned customer leads in the marketplace right now. New leads appear automatically when customers book projects.
    </asp:Panel>

    <div id="lmEmptyAfterClaim" class="lm-empty-box" style="display:none;">
        All open leads have been claimed. Check back later for new customer bookings or view your claimed leads.
    </div>

    <div class="lm-grid" id="leadMarketGrid">
        <asp:Repeater ID="rptOpenLeads" runat="server">
            <ItemTemplate>
                <article class="lm-card" id='leadCard_<%# Eval("LeadId") %>'>
                    <span class="lm-cat"><%# Server.HtmlEncode(Convert.ToString(Eval("CategoryName"))) %></span>
                    <h3><%# Server.HtmlEncode(Convert.ToString(Eval("ProjectTitle"))) %></h3>
                    <div class="lm-details">
                        <strong>Est. Project Value:</strong> <%# FormatInrShort(Eval("EstimatedConstructionCostINR")) %><br />
                        <strong>Area / Span:</strong> <%# Server.HtmlEncode(Convert.ToString(Eval("AreaSpec"))) %><br />
                        <strong>Location:</strong> <%# Server.HtmlEncode(Convert.ToString(Eval("CustomerCity"))) %><%# string.IsNullOrEmpty(Convert.ToString(Eval("CustomerState"))) ? "" : ", " + Server.HtmlEncode(Convert.ToString(Eval("CustomerState"))) %><br />
                        <strong>Posted:</strong> <%# Eval("CreatedAt") == DBNull.Value ? "-" : Convert.ToDateTime(Eval("CreatedAt")).ToString("dd MMM yyyy, hh:mm tt") %>
                    </div>
                    <div class="lm-locked">
                        Customer: <strong><%# Server.HtmlEncode(Convert.ToString(Eval("MaskedCustomerName"))) %></strong> &bull; Phone &amp; Email unlock after clicking Get Lead
                    </div>
                    <button type="button"
                            class="lm-claim-btn"
                            data-lead-id='<%# Eval("LeadId") %>'
                            <%# CanClaim ? "" : "disabled=\"disabled\"" %>>
                        <%# CanClaim ? "Get Lead (1 Click)" : "Upgrade / Subscribe to Claim" %>
                    </button>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <script type="text/javascript">
        $(document).ready(function () {
            var claimUrl = "<%= ResolveUrl("~/Agent/LeadMarketplace.aspx/ClaimLead") %>";
            var myLeadsUrl = "<%= ResolveUrl("~/Agent/MyLeads.aspx") %>";

            $("#leadMarketGrid").on("click", ".lm-claim-btn", function () {
                var $btn = $(this);
                var leadId = parseInt($btn.attr("data-lead-id"), 10);
                var $toast = $("#claimToast");

                if (!leadId || $btn.prop("disabled")) return;

                $btn.prop("disabled", true).text("Claiming...");

                $.ajax({
                    type: "POST",
                    url: claimUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ leadId: leadId }),
                    success: function (res) {
                        var data = res && res.d;
                        if (data && data.Success) {
                            $("#quotaCounter").text(data.UsedThisMonth + " / " + data.MonthlyLeadLimit);

                            $("#leadCard_" + leadId).fadeOut(250, function () {
                                $(this).remove();
                                if ($("#leadMarketGrid .lm-card").length === 0) {
                                    $("#lmEmptyAfterClaim").show();
                                }
                            });

                            $toast.removeClass("err").addClass("ok").empty()
                                .append($("<span></span>").text(data.Message + " \u2014 "))
                                .append($("<a></a>").attr("href", myLeadsUrl)
                                    .css({ color: "#032f35", "text-decoration": "underline" })
                                    .text("Open My Claimed Leads \u2192"));

                            if (data.MonthlyLeadLimit > 0 && data.UsedThisMonth >= data.MonthlyLeadLimit) {
                                $(".lm-claim-btn").prop("disabled", true).text("Monthly Limit Reached");
                            }
                        } else {
                            $toast.removeClass("ok").addClass("err").text((data && data.Message) || "Could not claim lead.");
                            $btn.prop("disabled", false).text("Get Lead (1 Click)");
                        }
                    },
                    error: function (xhr) {
                        $toast.removeClass("ok").addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                        $btn.prop("disabled", false).text("Get Lead (1 Click)");
                    }
                });
            });
        });
    </script>
</asp:Content>