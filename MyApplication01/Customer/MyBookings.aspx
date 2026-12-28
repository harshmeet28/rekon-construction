<%@ Page Title="My Bookings & Refunds" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="MyBookings.aspx.cs" Inherits="MyApplication01.Customer.MyBookings" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .bk-card {
            background: var(--rk-surface);
            border: 1px solid var(--rk-border);
            border-radius: var(--rk-radius);
            padding: 24px;
            margin-bottom: 18px;
            box-shadow: var(--rk-shadow);
        }
        .bk-top {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            padding-bottom: 14px;
            border-bottom: 1px solid #e5efec;
            margin-bottom: 14px;
        }
        .bk-top h3 { margin: 0 0 4px; color: var(--rk-side-bg); font-size: 18px; }
        .bk-metrics {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 12px;
            margin-bottom: 16px;
        }
        .bk-m {
            background: #f8fbfa;
            border: 1px solid #e2ece9;
            border-radius: 10px;
            padding: 12px;
        }
        .bk-m small { display: block; color: var(--rk-muted); font-size: 11.5px; margin-bottom: 4px; }
        .bk-m strong { color: var(--rk-side-bg); font-size: 15px; }
        .bk-actions { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; }
        .bk-btn-cancel {
            height: 38px;
            padding: 0 16px;
            border-radius: 8px;
            background: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fca5a5;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }
        .bk-btn-cancel:hover { background: #dc2626; color: #fff; border-color: #dc2626; }
        .bk-alert {
            padding: 13px 16px;
            border-radius: 10px;
            background: #ecfdf5;
            border: 1px solid #6ee7b7;
            color: #065f46;
            font-weight: 700;
            font-size: 13.5px;
            margin-bottom: 18px;
        }
        .bk-alert.err {
            background: #fef2f2;
            border-color: #fca5a5;
            color: #991b1b;
        }
        @media (max-width: 820px) { .bk-metrics { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 500px) { .bk-metrics { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Project Bookings &amp; Refunds</div>
            <h1>My Project Bookings &amp; Refunds</h1>
            <p>Review paid booking fees, download GST invoices, proceed to construction with full fee adjustment, or cancel for a partial refund.</p>
            <div class="rk-hero-actions">
                <a href="<%= ResolveUrl("~/Customer/ArchitectureStore.aspx") %>" class="rk-hero-btn">+ Book Another Project</a>
                <a href="<%= ResolveUrl("~/Cart.aspx") %>" class="rk-hero-btn">Cart &amp; Checkout</a>
            </div>
        </div>
    </section>

    <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="bk-alert">
        <asp:Label ID="lblAlert" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="bk-card">
        <p style="margin:0;color:#64748b;">You have no project bookings yet. Visit the Architecture Store to book a design.</p>
    </asp:Panel>

    <asp:Repeater ID="rptBookings" runat="server" OnItemCommand="rptBookings_ItemCommand">
        <ItemTemplate>
            <div class="bk-card">
                <div class="bk-top">
                    <div>
                        <h3><%# Server.HtmlEncode(Convert.ToString(Eval("ProjectTitle"))) %></h3>
                        <small style="color:#5b7672;">
                            <%# Server.HtmlEncode(Convert.ToString(Eval("CategoryName"))) %> &bull; Booking #<%# Eval("BookingId") %> &bull;
                            Booked on <%# Eval("CreatedAt") == DBNull.Value ? "-" : Convert.ToDateTime(Eval("CreatedAt")).ToString("dd MMM yyyy") %>
                        </small>
                    </div>
                    <span class='rk-pill <%# GetStatusPillClass(Eval("BookingStatus")) %>'>
                        <%# Server.HtmlEncode(GetStatusLabel(Eval("BookingStatus"))) %>
                    </span>
                </div>

                <div class="bk-metrics">
                    <div class="bk-m">
                        <small>Estimated Construction Cost</small>
                        <strong><%# FormatInrShort(Eval("EstimatedCostSnapshotINR")) %></strong>
                    </div>
                    <div class="bk-m">
                        <small>Booking Fee Paid</small>
                        <strong style="color:#057a55;"><%# FormatInrExact(Eval("BookingFeePaidINR")) %></strong>
                    </div>
                    <div class="bk-m">
                        <small><%# string.Equals(Convert.ToString(Eval("BookingStatus")), "CancelledRefunded", StringComparison.OrdinalIgnoreCase) ? "Deduction Retained (" + Eval("DeductionPercent", "{0:0.##}") + "%)" : "Adjusted Into Construction" %></small>
                        <strong>
                            <%# string.Equals(Convert.ToString(Eval("BookingStatus")), "CancelledRefunded", StringComparison.OrdinalIgnoreCase)
                                ? FormatInrExact(Eval("DeductionAmountINR"))
                                : FormatInrExact(Eval("AdjustedAmountINR")) %>
                        </strong>
                    </div>
                    <div class="bk-m">
                        <small><%# string.Equals(Convert.ToString(Eval("BookingStatus")), "CancelledRefunded", StringComparison.OrdinalIgnoreCase) ? "Net Refund Issued" : "Balance Construction Cost" %></small>
                        <strong style="color:#075b55;">
                            <%# string.Equals(Convert.ToString(Eval("BookingStatus")), "CancelledRefunded", StringComparison.OrdinalIgnoreCase)
                                ? FormatInrExact(Eval("RefundAmountINR"))
                                : FormatInrExact(Eval("RemainingConstructionINR")) %>
                        </strong>
                    </div>
                </div>

                <div class="bk-actions">
                    <%# RenderInvoiceLink(Eval("InvoiceId")) %>

                    <asp:Button
                        ID="btnProceed"
                        runat="server"
                        Text="Proceed to Construction (Adjust Fee)"
                        CssClass="rk-portal-btn"
                        CommandName="Proceed"
                        CommandArgument='<%# Eval("BookingId") %>'
                        Visible='<%# string.Equals(Convert.ToString(Eval("BookingStatus")), "Booked", StringComparison.OrdinalIgnoreCase) %>'
                        OnClientClick="return confirm('Confirm construction? Your full booking fee will be adjusted against the final construction cost.');" />

                    <asp:Button
                        ID="btnCancel"
                        runat="server"
                        Text='<%# "Cancel & Refund (" + Eval("DeductionPercent", "{0:0.##}") + "% Deducted)" %>'
                        CssClass="bk-btn-cancel"
                        CommandName="Cancel"
                        CommandArgument='<%# Eval("BookingId") %>'
                        Visible='<%# string.Equals(Convert.ToString(Eval("BookingStatus")), "Booked", StringComparison.OrdinalIgnoreCase) %>'
                        OnClientClick='<%# "return confirmCancel(" + FormatPctForJs(Eval("DeductionPercent")) + ");" %>' />
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>

    <script type="text/javascript">
function confirmCancel(pct) {
    return confirm(
        "Cancel this booking? A " + pct +
        "% architectural processing deduction will apply and the remaining fee will be refunded."
    );
        }
    </script>
</asp:Content>