<%@ Page Title="GST Tax Invoice" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Invoice.aspx.cs" Inherits="MyApplication01.Invoice" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .inv-actions {
            max-width: 880px;
            margin: 0 auto 16px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }
        .inv-actions-right { display: flex; flex-wrap: wrap; gap: 8px; }
        .inv-btn {
            padding: 10px 18px;
            border: none;
            border-radius: 8px;
            background: #075b55;
            color: #fff;
            font-weight: 700;
            font-size: 13px;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
        }
        .inv-btn:hover { background: #10b995; color: #fff; }
        .inv-btn-light { background: #e2ece9; color: #032f35; }
        .inv-btn-light:hover { background: #cfe0db; color: #032f35; }
        .inv-sheet {
            max-width: 880px;
            margin: 0 auto;
            background: #fff;
            border: 1px solid #cbd9d5;
            border-radius: 14px;
            padding: 36px;
            box-shadow: 0 10px 28px rgba(3, 47, 53, .07);
        }
        .inv-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 20px;
            padding-bottom: 22px;
            border-bottom: 2px solid #032f35;
            margin-bottom: 24px;
            flex-wrap: wrap;
        }
        .inv-brand { font-size: 28px; font-weight: 900; color: #032f35; letter-spacing: 1px; }
        .inv-brand span { color: #10b995; }
        .inv-paid-stamp {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 6px;
            background: #ecfdf5;
            color: #065f46;
            border: 1px solid #34d399;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1px;
        }
        .inv-meta-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 26px;
            font-size: 13px;
            line-height: 1.7;
        }
        .inv-meta-box {
            background: #f8fbfa;
            border: 1px solid #e2ece9;
            border-radius: 10px;
            padding: 16px;
        }
        .inv-meta-box h4 {
            margin: 0 0 8px;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #0d9478;
        }
        .inv-table { width: 100%; border-collapse: collapse; font-size: 13.5px; margin-bottom: 22px; }
        .inv-table th, .inv-table td {
            padding: 12px;
            border-bottom: 1px solid #e2ece9;
            text-align: left;
        }
        .inv-table th { background: #032f35; color: #fff; }
        .inv-table td.num, .inv-table th.num { text-align: right; white-space: nowrap; }
        .inv-totals {
            margin-left: auto;
            width: 340px;
            max-width: 100%;
            font-size: 13.5px;
        }
        .inv-trow {
            display: flex;
            justify-content: space-between;
            padding: 7px 0;
            border-bottom: 1px dashed #dbe7e3;
        }
        .inv-tgrand {
            display: flex;
            justify-content: space-between;
            padding: 12px 0 4px;
            font-size: 18px;
            font-weight: 800;
            color: #032f35;
        }
        .inv-note {
            margin-top: 26px;
            padding: 14px 16px;
            border-radius: 10px;
            background: #f0fdfa;
            border: 1px solid #ccfbf1;
            font-size: 12.5px;
            color: #183b3a;
            line-height: 1.65;
        }
        @media (max-width: 680px) {
            .inv-meta-grid { grid-template-columns: 1fr; }
            .inv-sheet { padding: 22px; }
        }
        @media print {
            .rk-sidebar, .rk-topbar, .rk-side-backdrop, .rk-loader-overlay, .inv-actions { display: none !important; }
            .rk-shell { display: block !important; }
            .rk-content { padding: 0 !important; max-width: 100% !important; }
            .inv-sheet { border: none; box-shadow: none; padding: 10px; max-width: 100%; }
            body { background: #fff !important; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlNotFound" runat="server" Visible="false" CssClass="inv-sheet">
        <h2>Invoice Not Found</h2>
        <p>You do not have permission to view this invoice or the invoice ID is invalid.</p>
    </asp:Panel>

    <asp:Panel ID="pnlInvoice" runat="server" Visible="false">
        <div class="inv-actions">
            <asp:HyperLink ID="lnkBackPortal" runat="server" CssClass="inv-btn inv-btn-light" Text="&larr; Back to Portal" />
            <div class="inv-actions-right">
                <button type="button" class="inv-btn inv-btn-light no-loader" onclick="downloadStandaloneInvoice();">Download HTML Copy</button>
                <button type="button" class="inv-btn no-loader" onclick="window.print();">Print / Save Tax Invoice (PDF)</button>
            </div>
        </div>

        <div class="inv-sheet">
            <div class="inv-top">
                <div>
                    <div class="inv-brand">REKON<span>.</span></div>
                    <div style="font-size:12.5px;color:#475569;margin-top:4px;line-height:1.6;">
                        <strong>REKON Construction Pvt. Ltd.</strong><br />
                        Plot 42, Sector 17-E, Chandigarh, Punjab 160017<br />
                        GSTIN: <strong><asp:Label ID="lblCompanyGstin" runat="server" /></strong>
                    </div>
                </div>
                <div style="text-align:right;">
                    <div style="font-size:20px;font-weight:800;color:#032f35;margin-bottom:6px;">TAX INVOICE</div>
                    <span class="inv-paid-stamp">PAYMENT CONFIRMED</span>
                    <div style="font-size:12.5px;color:#475569;margin-top:10px;line-height:1.6;">
                        Invoice #: <strong><asp:Label ID="lblInvoiceNo" runat="server" /></strong><br />
                        Order #: <strong><asp:Label ID="lblOrderNo" runat="server" /></strong><br />
                        Date: <strong><asp:Label ID="lblIssuedDate" runat="server" /></strong>
                    </div>
                </div>
            </div>

            <div class="inv-meta-grid">
                <div class="inv-meta-box">
                    <h4>Billed To</h4>
                    <strong><asp:Label ID="lblBillingName" runat="server" /></strong><br />
                    <asp:Label ID="lblBillingAddress" runat="server" /><br />
                    State: <strong><asp:Label ID="lblBillingState" runat="server" /></strong><br />
                    Customer GSTIN: <asp:Label ID="lblCustomerGstin" runat="server" />
                </div>
                <div class="inv-meta-box">
                    <h4>Payment Verification</h4>
                    Mode: <strong><asp:Label ID="lblPayMethod" runat="server" /></strong><br />
                    Razorpay Payment ID: <code><asp:Label ID="lblRzpPayId" runat="server" /></code><br />
                    Razorpay Order ID: <code><asp:Label ID="lblRzpOrderId" runat="server" /></code><br />
                    SAC Code: <strong><asp:Label ID="lblSacCode" runat="server" /></strong>
                </div>
            </div>

            <table class="inv-table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Description</th>
                        <th>Type</th>
                        <th class="num">Amount (INR)</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptItems" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td><%# Container.ItemIndex + 1 %></td>
                                <td>
                                    <strong><%# Server.HtmlEncode(Convert.ToString(Eval("ItemTitleSnapshot"))) %></strong>
                                    <%# RenderEstNote(Eval("EstimatedCostSnapshotINR")) %>
                                </td>
                                <td><%# Server.HtmlEncode(Convert.ToString(Eval("ItemType"))) %></td>
                                <td class="num"><strong><%# FormatInr(Eval("UnitFeeINR")) %></strong></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>

            <div class="inv-totals">
                <div class="inv-trow"><span>Subtotal</span><span><asp:Label ID="lblSubtotal" runat="server" /></span></div>
                <div class="inv-trow" style="color:#057a55;"><span>Coupon Discount</span><span>- <asp:Label ID="lblDiscount" runat="server" /></span></div>
                <div class="inv-trow"><span>Taxable Value</span><span><asp:Label ID="lblTaxable" runat="server" /></span></div>
                <asp:PlaceHolder ID="phIntraTax" runat="server" Visible="false">
                    <div class="inv-trow"><span>CGST (9%)</span><span><asp:Label ID="lblCgst" runat="server" /></span></div>
                    <div class="inv-trow"><span>SGST (9%)</span><span><asp:Label ID="lblSgst" runat="server" /></span></div>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="phInterTax" runat="server" Visible="false">
                    <div class="inv-trow"><span>IGST (18%)</span><span><asp:Label ID="lblIgst" runat="server" /></span></div>
                </asp:PlaceHolder>
                <div class="inv-tgrand"><span>Grand Total (INR)</span><span><asp:Label ID="lblGrandTotal" runat="server" /></span></div>
            </div>

            <div class="inv-note">
                <asp:Literal ID="litPolicyNote" runat="server" />
            </div>
        </div>
    </asp:Panel>

    <script type="text/javascript">
function downloadStandaloneInvoice() {
    var params = new URLSearchParams(window.location.search);
    if (!params.get("id")) return;
    params.set("download", "1");
    window.location.href = window.location.pathname + "?" + params.toString();
        }
    </script>
</asp:Content>