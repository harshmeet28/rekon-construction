<%@ Page Title="My Claimed Leads" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="MyLeads.aspx.cs" Inherits="MyApplication01.Agent.MyLeads" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ml-card {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 22px;
            margin-bottom: 16px;
            box-shadow: var(--rk-shadow);
        }
        .ml-top {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            padding-bottom: 12px;
            border-bottom: 1px solid #e5efec;
            margin-bottom: 14px;
        }
        .ml-top h3 { margin: 0 0 4px; color: var(--rk-side-bg); font-size: 17px; }
        .ml-info-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 12px;
            margin-bottom: 14px;
            font-size: 13px;
        }
        .ml-info-box {
            background: #f8fbfa;
            border: 1px solid #e2ece9;
            border-radius: 8px;
            padding: 10px 12px;
            line-height: 1.55;
        }
        .ml-info-box small { display: block; color: var(--rk-muted); font-size: 11px; font-weight: 700; margin-bottom: 3px; }
        .ml-controls {
            display: grid;
            grid-template-columns: 190px 1fr auto;
            gap: 10px;
            align-items: center;
        }
        .ml-input {
            height: 38px;
            padding: 0 11px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
        }
        .ml-input:focus { border-color: var(--rk-emerald); }
        .ml-alert {
            padding: 12px 16px;
            border-radius: 10px;
            background: #ecfdf5;
            border: 1px solid #6ee7b7;
            color: #065f46;
            font-weight: 700;
            font-size: 13.5px;
            margin-bottom: 16px;
        }
        .ml-alert.err {
            background: #fef2f2;
            border-color: #fca5a5;
            color: #991b1b;
        }
        @media (max-width: 820px) {
            .ml-info-grid, .ml-controls { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Agent / Broker Portal &bull; Follow-Ups</div>
            <h1>My Claimed Customer Leads</h1>
            <p>Access unlocked customer contacts, update follow-up progress, and record site-visit notes for each claimed booking.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/LeadMarketplace.aspx") %>">+ Claim More Leads</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/Memberships.aspx") %>">Memberships (SaaS)</a>
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Agent/Dashboard.aspx") %>">Agent Dashboard</a>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="ml-alert">
        <asp:Label ID="lblAlert" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="ml-card">
        <p style="margin:0;color:#64748b;">You haven't claimed any leads yet. Visit the Lead Marketplace to unlock customer inquiries.</p>
    </asp:Panel>

    <asp:Repeater ID="rptClaimedLeads" runat="server" OnItemDataBound="rptClaimedLeads_ItemDataBound" OnItemCommand="rptClaimedLeads_ItemCommand">
        <ItemTemplate>
            <div class="ml-card">
                <div class="ml-top">
                    <div>
                        <h3><%# Server.HtmlEncode(Convert.ToString(Eval("ProjectTitle"))) %> (<%# Server.HtmlEncode(Convert.ToString(Eval("CategoryName"))) %>)</h3>
                        <small style="color:#5b7672;">
                            Lead #<%# Eval("LeadId") %> &bull; Plan: <strong><%# Server.HtmlEncode(Convert.ToString(Eval("AssignedPlanCode"))) %></strong> &bull;
                            Claimed on <%# Eval("AssignedAt") == DBNull.Value ? "-" : Convert.ToDateTime(Eval("AssignedAt")).ToString("dd MMM yyyy") %>
                        </small>
                    </div>
                    <span class='rk-pill <%# GetStatusPillClass(Eval("LeadStatus")) %>'>
                        <%# Server.HtmlEncode(Convert.ToString(Eval("LeadStatus"))) %>
                    </span>
                </div>

                <div class="ml-info-grid">
                    <div class="ml-info-box">
                        <small>Customer Details (Unlocked)</small>
                        <strong><%# Server.HtmlEncode(Convert.ToString(Eval("CustomerName"))) %></strong><br />
                        <%# Server.HtmlEncode(Convert.ToString(Eval("CustomerCity"))) %>, <%# Server.HtmlEncode(Convert.ToString(Eval("CustomerState"))) %>
                    </div>
                    <div class="ml-info-box">
                        <small>Direct Contact</small>
                        Phone: <strong><%# Server.HtmlEncode(Convert.ToString(Eval("CustomerPhone"))) %></strong><br />
                        Email: <%# Server.HtmlEncode(Convert.ToString(Eval("CustomerEmail"))) %>
                    </div>
                    <div class="ml-info-box">
                        <small>Project Value &amp; Booking</small>
                        <strong><%# FormatInrShort(Eval("EstimatedConstructionCostINR")) %></strong><br />
                        Status: <%# Server.HtmlEncode(Convert.ToString(Eval("BookingStatus"))) %>
                    </div>
                </div>

                <div class="ml-controls">
                    <asp:DropDownList ID="ddlLeadStatus" runat="server" CssClass="ml-input">
                        <asp:ListItem Value="Assigned">Assigned</asp:ListItem>
                        <asp:ListItem Value="Contacted">Contacted</asp:ListItem>
                        <asp:ListItem Value="SiteVisit">Site Visit Scheduled</asp:ListItem>
                        <asp:ListItem Value="Converted">Converted</asp:ListItem>
                        <asp:ListItem Value="Closed">Closed</asp:ListItem>
                    </asp:DropDownList>

                    <asp:TextBox ID="txtNotes" runat="server" CssClass="ml-input" MaxLength="600"
                        Text='<%# Convert.ToString(Eval("AgentNotes")) %>'
                        placeholder="Add broker follow-up notes..." />

                    <asp:Button ID="btnSaveLead" runat="server" Text="Save Update" CssClass="rk-portal-btn"
                        CommandName="UpdateLead" CommandArgument='<%# Eval("LeadId") %>' />
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>

</asp:Content>