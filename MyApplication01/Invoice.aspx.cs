using System;
using System.Data;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Invoice : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this)) return;

            int userId = Convert.ToInt32(Session["LoginUserId"]);
            string role = Convert.ToString(Session["LoginRole"]);
            bool isAdmin = string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase);

            int invoiceId;
            if (!int.TryParse(Request.QueryString["id"], out invoiceId) || invoiceId <= 0)
            {
                pnlNotFound.Visible = true;
                return;
            }

            InvoiceDetailDto detail = RepOrders.GetInvoiceDetail(invoiceId, userId, isAdmin);
            if (detail == null)
            {
                pnlNotFound.Visible = true;
                return;
            }

            if (string.Equals(Request.QueryString["download"], "1", StringComparison.OrdinalIgnoreCase))
            {
                if (TryStreamStandaloneHtml(detail))
                    return;
            }

            BindInvoice(detail);
        }

        private void BindInvoice(InvoiceDetailDto d)
        {
            lblCompanyGstin.Text = Server.HtmlEncode(d.CompanyGSTIN);
            lblInvoiceNo.Text = Server.HtmlEncode(d.InvoiceNumber);
            lblOrderNo.Text = Server.HtmlEncode(d.OrderNumber);
            lblIssuedDate.Text = Server.HtmlEncode(d.IssuedAtDisplay);

            lblBillingName.Text = Server.HtmlEncode(d.BillingName);
            lblBillingAddress.Text = Server.HtmlEncode(d.BillingAddress);
            lblBillingState.Text = Server.HtmlEncode(d.BillingState);
            lblCustomerGstin.Text = Server.HtmlEncode(d.CustomerGSTIN);

            lblPayMethod.Text = Server.HtmlEncode(d.PaymentMethod);
            lblRzpPayId.Text = Server.HtmlEncode(d.RazorpayPaymentId);
            lblRzpOrderId.Text = Server.HtmlEncode(d.RazorpayOrderId);
            lblSacCode.Text = Server.HtmlEncode(d.SacCode);

            lblSubtotal.Text = RepCalculation.FormatInr(d.SubtotalINR, decimals: true);
            lblDiscount.Text = RepCalculation.FormatInr(d.DiscountINR, decimals: true);
            lblTaxable.Text = RepCalculation.FormatInr(d.TaxableAmountINR, decimals: true);

            if (d.IgstINR > 0m)
            {
                phInterTax.Visible = true;
                lblIgst.Text = RepCalculation.FormatInr(d.IgstINR, decimals: true);
            }
            else
            {
                phIntraTax.Visible = true;
                lblCgst.Text = RepCalculation.FormatInr(d.CgstINR, decimals: true);
                lblSgst.Text = RepCalculation.FormatInr(d.SgstINR, decimals: true);
            }

            lblGrandTotal.Text = RepCalculation.FormatInr(d.GrandTotalINR, decimals: true);

            if (string.Equals(d.OrderType, "Project", StringComparison.OrdinalIgnoreCase))
            {
                lnkBackPortal.NavigateUrl = ResolveUrl("~/Customer/MyBookings.aspx");
                string emiText = !d.EstimatedMonthlyEmiINR.HasValue
                    ? string.Empty
                    : $"<br /><strong>Financing Preference Recorded:</strong> {Server.HtmlEncode(Convert.ToString(d.EmiDownPaymentPct))}% Down Payment | {Server.HtmlEncode(Convert.ToString(d.EmiTenureMonths))} Months | Est. EMI {RepCalculation.FormatInr(d.EstimatedMonthlyEmiINR.Value, decimals: true)}/mo.";

                litPolicyNote.Text =
                    "<strong>Booking Fee Adjustment &amp; Refund Terms:</strong> This architectural booking fee is adjustable against the final construction value when you proceed with construction via My Bookings. If cancelled prior to construction, 20%&ndash;30% of the booking fee is retained as architectural processing charges and the balance is refunded." +
                    emiText;
            }
            else
            {
                lnkBackPortal.NavigateUrl = ResolveUrl("~/Agent/Memberships.aspx");
                litPolicyNote.Text =
                    "<strong>Agent SaaS Membership Terms:</strong> Your subscription is active immediately. Monthly lead quotas reset on the 1st of each calendar month. Manage auto-pay renewal anytime from the Memberships page.";
            }

            rptItems.DataSource = d.LineItems;
            rptItems.DataBind();
            pnlInvoice.Visible = true;
        }

        private bool TryStreamStandaloneHtml(InvoiceDetailDto d)
        {
            string templatePath = Server.MapPath("~/Templates/InvoiceTemplate.html");
            if (!File.Exists(templatePath))
                return false;

            string templateHtml = File.ReadAllText(templatePath, Encoding.UTF8);

            StringBuilder itemsBuilder = new StringBuilder();
            foreach (DataRow row in d.LineItems.Rows)
            {
                string title = Server.HtmlEncode(Convert.ToString(row["ItemTitleSnapshot"]));
                string unitAmt = Server.HtmlEncode(FormatInr(row["UnitFeeINR"]));
                string estNote = RenderEstNote(row["EstimatedCostSnapshotINR"]);
                itemsBuilder.Append(
                    $"<tr><td><strong>{title}</strong>{estNote}</td>" +
                    $"<td>{Server.HtmlEncode(d.SacCode)}</td>" +
                    $"<td class='amt'>{unitAmt}</td></tr>");
            }

            // Preserve stored invoice tax figures rather than recalculating historical tax rates
            GstBreakdownDto storedTax = new GstBreakdownDto
            {
                SellerState = RepCalculation.DefaultSellerState,
                BuyerState = d.BillingState,
                IsIntraState = d.IgstINR <= 0m,
                SacCode = d.SacCode,
                SubtotalINR = d.SubtotalINR,
                DiscountINR = d.DiscountINR,
                TaxableAmountINR = d.TaxableAmountINR,
                CgstINR = d.CgstINR,
                SgstINR = d.SgstINR,
                IgstINR = d.IgstINR,
                TotalTaxINR = d.CgstINR + d.SgstINR + d.IgstINR,
                GrandTotalINR = d.GrandTotalINR
            };

            InvoiceTemplateDataDto tplDto = new InvoiceTemplateDataDto
            {
                InvoiceNumber = d.InvoiceNumber,
                InvoiceDate = d.IssuedAtDisplay,
                OrderNumber = d.OrderNumber,
                PaymentMethod = d.PaymentMethod,
                PaymentRef = d.RazorpayPaymentId,
                CustomerName = d.BillingName,
                CustomerEmail = d.CustomerEmail,
                CustomerPhone = d.CustomerPhone,
                BillingState = d.BillingState,
                PlaceOfSupply = d.BillingState,
                LineItemsHtml = itemsBuilder.ToString(),
                Tax = storedTax
            };

            string html = RepOrders.RenderInvoiceHtml(templateHtml, tplDto);
            string safeFile = Regex.Replace(d.InvoiceNumber ?? ("inv_" + d.InvoiceId), @"[^A-Za-z0-9_-]", "_");

            Response.Clear();
            Response.ContentType = "text/html; charset=utf-8";
            Response.AddHeader("Content-Disposition", $"attachment; filename=\"REKON-Invoice-{safeFile}.html\"");
            Response.Write(html);
            Context.ApplicationInstance.CompleteRequest();
            return true;
        }

        protected string RenderEstNote(object estObj)
        {
            if (estObj == null || estObj == DBNull.Value) return string.Empty;
            decimal est = Convert.ToDecimal(estObj);
            string formatted = est >= 10000000m
                ? "₹" + (est / 10000000m).ToString("0.##", new System.Globalization.CultureInfo("en-IN")) + " Cr"
                : FormatInr(est);
            return $"<br /><small style='color:#5b7672;'>Estimated Construction Cost: {Server.HtmlEncode(formatted)} (Booking Fee Adjustable)</small>";
        }

        protected string FormatInr(object val)
        {
            decimal amt = val == DBNull.Value ? 0m : Convert.ToDecimal(val);
            return RepCalculation.FormatInr(amt, decimals: true);
        }
    }
}