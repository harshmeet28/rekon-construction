using System;
using System.Collections.Generic;
using System.Data;
using System.Net;
using System.Text;
using Newtonsoft.Json.Linq;

namespace MyApplication01.Classes.Repository
{
    public class CartViewDto
    {
        public DataTable Items { get; set; } = new DataTable();
        public int CartCount { get; set; }
        public string CartOrderType { get; set; } = "Project";
        public string BillingState { get; set; } = RepCalculation.DefaultSellerState;
        public bool IsIntraState { get; set; } = true;
        public decimal SubtotalINR { get; set; }
        public decimal TotalEstimatedCostINR { get; set; }
    }

    public class CouponResultDto
    {
        public bool IsValid { get; set; }
        public string Message { get; set; }
        public decimal DiscountINR { get; set; }
    }

    public class CheckoutResultDto
    {
        public bool Success { get; set; }
        public int OrderId { get; set; }
        public string OrderNumber { get; set; }
        public int InvoiceId { get; set; }
        public string InvoiceNumber { get; set; }
        public string Message { get; set; }
    }

    public class WebhookProcessResultDto
    {
        public int HttpStatusCode { get; set; }
        public bool Accepted { get; set; }
        public bool Duplicate { get; set; }
        public string EventId { get; set; }
        public string EventType { get; set; }
        public string Message { get; set; }
    }

    public class InvoiceTemplateDataDto
    {
        public string InvoiceNumber { get; set; }
        public string InvoiceDate { get; set; }
        public string OrderNumber { get; set; }
        public string PaymentMethod { get; set; }
        public string PaymentRef { get; set; }
        public string CustomerName { get; set; }
        public string CustomerEmail { get; set; }
        public string CustomerPhone { get; set; }
        public string BillingState { get; set; }
        public string PlaceOfSupply { get; set; }
        public string LineItemsHtml { get; set; }
        public GstBreakdownDto Tax { get; set; }
    }

    public class InvoiceDetailDto
    {
        public int InvoiceId { get; set; }
        public int OrderId { get; set; }
        public string CompanyGSTIN { get; set; }
        public string InvoiceNumber { get; set; }
        public string OrderNumber { get; set; }
        public string OrderType { get; set; }
        public string IssuedAtDisplay { get; set; }
        public string BillingName { get; set; }
        public string BillingAddress { get; set; }
        public string BillingState { get; set; }
        public string CustomerEmail { get; set; }
        public string CustomerPhone { get; set; }
        public string CustomerGSTIN { get; set; }
        public string PaymentMethod { get; set; }
        public string RazorpayPaymentId { get; set; }
        public string RazorpayOrderId { get; set; }
        public string SacCode { get; set; }
        public decimal SubtotalINR { get; set; }
        public decimal DiscountINR { get; set; }
        public decimal TaxableAmountINR { get; set; }
        public decimal CgstINR { get; set; }
        public decimal SgstINR { get; set; }
        public decimal IgstINR { get; set; }
        public decimal GrandTotalINR { get; set; }
        public int? EmiTenureMonths { get; set; }
        public decimal? EmiDownPaymentPct { get; set; }
        public decimal? EstimatedMonthlyEmiINR { get; set; }
        public DataTable LineItems { get; set; } = new DataTable();
    }
    public class RepOrders
    {
        private const string Filename = "RepOrders.cs";

        public static CartViewDto GetCartView(int userId)
        {
            CartViewDto view = new CartViewDto();
            try
            {
                OrderData data = new OrderData();
                string st = data.GetBillingState(userId);
                view.BillingState = string.IsNullOrEmpty(st) ? RepCalculation.DefaultSellerState : st;
                view.IsIntraState = string.Equals(view.BillingState, RepCalculation.DefaultSellerState, StringComparison.OrdinalIgnoreCase);

                DataTable dt = data.GetCartItems(userId);
                view.Items = dt ?? new DataTable();
                view.CartCount = view.Items.Rows.Count;

                if (view.CartCount > 0)
                {
                    view.CartOrderType = Convert.ToString(view.Items.Rows[0]["ItemType"]);
                    bool hasEst = view.Items.Columns.Contains("EstimatedConstructionCostINR");

                    foreach (DataRow row in view.Items.Rows)
                    {
                        if (row["UnitPriceINR"] != DBNull.Value)
                            view.SubtotalINR += Convert.ToDecimal(row["UnitPriceINR"]);

                        if (hasEst && row["EstimatedConstructionCostINR"] != DBNull.Value)
                            view.TotalEstimatedCostINR += Convert.ToDecimal(row["EstimatedConstructionCostINR"]);
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetCartView", ex);
            }

            return view;
        }

        public static bool RemoveCartItem(int userId, int cartItemId)
        {
            return new OrderData().RemoveCartItem(userId, cartItemId);
        }

        public static CouponResultDto ApplyCoupon(int userId, string code)
        {
            string cleanCode = (code ?? string.Empty).Trim().ToUpperInvariant();
            if (string.IsNullOrWhiteSpace(cleanCode))
                return new CouponResultDto { IsValid = false, Message = "Enter a coupon code.", DiscountINR = 0m };

            try
            {
                OrderData data = new OrderData();
                DataTable dtCart = data.GetCartSubtotalAndType(userId);
                if (dtCart == null || dtCart.Rows.Count == 0)
                    return new CouponResultDto { IsValid = false, Message = "Cart is empty.", DiscountINR = 0m };

                string orderType = Convert.ToString(dtCart.Rows[0]["ItemType"]);
                decimal subtotal = dtCart.Rows[0]["SubtotalINR"] == DBNull.Value
                    ? 0m
                    : Convert.ToDecimal(dtCart.Rows[0]["SubtotalINR"]);

                if (subtotal <= 0m)
                    return new CouponResultDto { IsValid = false, Message = "Cart is empty.", DiscountINR = 0m };

                DataTable dtCoupon = data.ValidateCoupon(cleanCode, subtotal, orderType);
                if (dtCoupon != null && dtCoupon.Rows.Count > 0)
                {
                    DataRow r = dtCoupon.Rows[0];
                    return new CouponResultDto
                    {
                        IsValid = Convert.ToBoolean(r["IsValid"]),
                        Message = Convert.ToString(r["Message"]),
                        DiscountINR = r["DiscountINR"] == DBNull.Value ? 0m : Convert.ToDecimal(r["DiscountINR"])
                    };
                }

                return new CouponResultDto { IsValid = false, Message = "Unable to validate coupon.", DiscountINR = 0m };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ApplyCoupon", ex);
                return new CouponResultDto { IsValid = false, Message = "Coupon validation failed.", DiscountINR = 0m };
            }
        }

        public static CheckoutResultDto CompleteDummyCheckout(
            int userId,
            string couponCode,
            string paymentMethod,
            int emiTenureMonths,
            decimal emiDownPaymentPct,
            decimal estimatedMonthlyEmi)
        {
            string rzpOrderId = "order_RK_" + Guid.NewGuid().ToString("N").Substring(0, 12).ToUpperInvariant();
            string rzpPayId = "pay_RK_" + Guid.NewGuid().ToString("N").Substring(0, 12).ToUpperInvariant();

            try
            {
                OrderData data = new OrderData();
                DataTable dt = data.CompleteDummyCheckout(
                    userId,
                    couponCode,
                    paymentMethod,
                    rzpOrderId,
                    rzpPayId,
                    emiTenureMonths,
                    emiDownPaymentPct,
                    estimatedMonthlyEmi);

                if (dt != null && dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    return new CheckoutResultDto
                    {
                        Success = true,
                        OrderId = Convert.ToInt32(r["OrderId"]),
                        OrderNumber = Convert.ToString(r["OrderNumber"]),
                        InvoiceId = Convert.ToInt32(r["InvoiceId"]),
                        InvoiceNumber = Convert.ToString(r["InvoiceNumber"]),
                        Message = "Payment confirmed!"
                    };
                }

                return new CheckoutResultDto { Success = false, Message = "Checkout did not return an invoice." };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "CompleteDummyCheckout", ex);
                return new CheckoutResultDto { Success = false, Message = ex.Message };
            }
        }

        public static WebhookProcessResultDto ProcessRazorpayWebhook(
            byte[] rawBody,
            string signatureHeader,
            string eventIdHeader,
            string webhookSecret)
        {
            if (string.IsNullOrWhiteSpace(webhookSecret))
            {
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 500,
                    Accepted = false,
                    Message = "Webhook secret is not configured."
                };
            }

            if (rawBody == null || rawBody.Length == 0)
            {
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 400,
                    Accepted = false,
                    Message = "Empty webhook payload."
                };
            }

            string rawJson = Encoding.UTF8.GetString(rawBody);
            string eventId = string.IsNullOrWhiteSpace(eventIdHeader)
                ? "sha_" + RepCalculation.ComputeSha256Hex(rawBody)
                : eventIdHeader.Trim();

            bool sigValid = RepCalculation.VerifyRazorpaySignature(rawBody, signatureHeader, webhookSecret);
            OrderData data = new OrderData();

            if (!sigValid)
            {
                // Log rejected signature without running business updates
                data.LogWebhookEvent("Razorpay", "bad_" + eventId, "signature_invalid", null, null, null, null, false, "RejectedSignature", rawJson);
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 401,
                    Accepted = false,
                    EventId = eventId,
                    Message = "Invalid webhook signature."
                };
            }

            string eventType = "unknown";
            string rzpOrderId = null;
            string rzpPaymentId = null;
            decimal? amountINR = null;
            string currency = null;

            try
            {
                JObject root = JObject.Parse(rawJson);
                eventType = root["event"]?.ToString() ?? "unknown";

                JToken paymentEntity = root["payload"]?["payment"]?["entity"];
                if (paymentEntity != null)
                {
                    rzpPaymentId = paymentEntity["id"]?.ToString();
                    rzpOrderId = paymentEntity["order_id"]?.ToString();
                    currency = paymentEntity["currency"]?.ToString();

                    // Razorpay sends amounts in paise (smallest currency unit)
                    long amountPaise;
                    if (long.TryParse(paymentEntity["amount"]?.ToString(), out amountPaise))
                        amountINR = Math.Round(amountPaise / 100m, 2);
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ProcessRazorpayWebhook.Parse", ex);
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 400,
                    Accepted = false,
                    EventId = eventId,
                    Message = "Malformed webhook JSON."
                };
            }

            int logCode = data.LogWebhookEvent(
                "Razorpay", eventId, eventType, rzpOrderId, rzpPaymentId,
                amountINR, currency, true, "Received", rawJson);

            if (logCode == 2)
            {
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 200,
                    Accepted = true,
                    Duplicate = true,
                    EventId = eventId,
                    EventType = eventType,
                    Message = "Duplicate event ignored."
                };
            }

            if (logCode == 0)
            {
                return new WebhookProcessResultDto
                {
                    HttpStatusCode = 500,
                    Accepted = false,
                    EventId = eventId,
                    EventType = eventType,
                    Message = "Failed to persist webhook event."
                };
            }

            // Phase 5B: wire eventType == "payment.captured" / "refund.processed" reconciliation here
            // once dbo.Orders & dbo.Invoices definitions are confirmed.
            return new WebhookProcessResultDto
            {
                HttpStatusCode = 200,
                Accepted = true,
                Duplicate = false,
                EventId = eventId,
                EventType = eventType,
                Message = "Webhook verified and recorded."
            };
        }

        public static string RenderInvoiceHtml(string templateHtml, InvoiceTemplateDataDto dto)
        {
            if (string.IsNullOrEmpty(templateHtml) || dto == null || dto.Tax == null)
                return string.Empty;

            Dictionary<string, string> tokens = new Dictionary<string, string>
            {
                { "{{InvoiceNumber}}", WebUtility.HtmlEncode(dto.InvoiceNumber ?? "") },
                { "{{InvoiceDate}}", WebUtility.HtmlEncode(dto.InvoiceDate ?? "") },
                { "{{OrderNumber}}", WebUtility.HtmlEncode(dto.OrderNumber ?? "") },
                { "{{PaymentMethod}}", WebUtility.HtmlEncode(dto.PaymentMethod ?? "") },
                { "{{PaymentRef}}", WebUtility.HtmlEncode(dto.PaymentRef ?? "") },
                { "{{CustomerName}}", WebUtility.HtmlEncode(dto.CustomerName ?? "") },
                { "{{CustomerEmail}}", WebUtility.HtmlEncode(dto.CustomerEmail ?? "") },
                { "{{CustomerPhone}}", WebUtility.HtmlEncode(dto.CustomerPhone ?? "") },
                { "{{BillingState}}", WebUtility.HtmlEncode(dto.BillingState ?? "") },
                { "{{PlaceOfSupply}}", WebUtility.HtmlEncode(dto.PlaceOfSupply ?? "") },
                { "{{SACCode}}", WebUtility.HtmlEncode(dto.Tax.SacCode ?? RepCalculation.ArchitectureSacCode) },
                { "{{Subtotal}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.SubtotalINR)) },
                { "{{Discount}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.DiscountINR)) },
                { "{{TaxableAmount}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.TaxableAmountINR)) },
                { "{{CGST}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.CgstINR)) },
                { "{{SGST}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.SgstINR)) },
                { "{{IGST}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.IgstINR)) },
                { "{{GrandTotal}}", WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.GrandTotalINR)) },
                { "{{TaxRowsHtml}}", dto.Tax.IsIntraState
                    ? $"<tr><td>CGST (9%)</td><td class='amt'>{WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.CgstINR))}</td></tr>" +
                      $"<tr><td>SGST (9%)</td><td class='amt'>{WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.SgstINR))}</td></tr>"
                    : $"<tr><td>IGST (18%)</td><td class='amt'>{WebUtility.HtmlEncode(RepCalculation.FormatInr(dto.Tax.IgstINR))}</td></tr>" },
                { "{{LineItemsHtml}}", dto.LineItemsHtml ?? "" }
            };

            string output = templateHtml;
            foreach (KeyValuePair<string, string> pair in tokens)
            {
                output = output.Replace(pair.Key, pair.Value);
            }
            return output;
        }

        public static InvoiceDetailDto GetInvoiceDetail(int invoiceId, int userId, bool isAdmin)
        {
            if (invoiceId <= 0) return null;

            try
            {
                DataSet ds = new OrderData().GetInvoiceDetails(invoiceId, userId, isAdmin);
                if (ds == null || ds.Tables.Count == 0 || ds.Tables[0].Rows.Count == 0)
                    return null;

                DataRow r = ds.Tables[0].Rows[0];
                DateTime issued = r["IssuedAt"] == DBNull.Value ? DateTime.UtcNow : Convert.ToDateTime(r["IssuedAt"]);

                InvoiceDetailDto dto = new InvoiceDetailDto
                {
                    InvoiceId = invoiceId,
                    OrderId = r["OrderId"] == DBNull.Value ? 0 : Convert.ToInt32(r["OrderId"]),
                    CompanyGSTIN = ReadStr(r, "CompanyGSTIN"),
                    InvoiceNumber = ReadStr(r, "InvoiceNumber"),
                    OrderNumber = ReadStr(r, "OrderNumber"),
                    OrderType = ReadStr(r, "OrderType"),
                    IssuedAtDisplay = issued.ToString("dd MMM yyyy, hh:mm tt") + " UTC",
                    BillingName = ReadStr(r, "BillingName"),
                    BillingAddress = ReadStr(r, "BillingAddress"),
                    BillingState = ReadStr(r, "BillingState"),
                    CustomerEmail = r.Table.Columns.Contains("CustomerEmail") ? ReadStr(r, "CustomerEmail") : string.Empty,
                    CustomerPhone = r.Table.Columns.Contains("CustomerPhone") ? ReadStr(r, "CustomerPhone") : string.Empty,
                    CustomerGSTIN = r["CustomerGSTIN"] == DBNull.Value || string.IsNullOrWhiteSpace(Convert.ToString(r["CustomerGSTIN"]))
                        ? "Unregistered"
                        : Convert.ToString(r["CustomerGSTIN"]).Trim(),
                    PaymentMethod = ReadStr(r, "PaymentMethod"),
                    RazorpayPaymentId = ReadStr(r, "RazorpayPaymentId"),
                    RazorpayOrderId = ReadStr(r, "RazorpayOrderId"),
                    SacCode = ReadStr(r, "SACCode"),
                    SubtotalINR = ReadDec(r, "SubtotalINR"),
                    DiscountINR = ReadDec(r, "DiscountINR"),
                    TaxableAmountINR = ReadDec(r, "TaxableAmountINR"),
                    CgstINR = ReadDec(r, "CgstINR"),
                    SgstINR = ReadDec(r, "SgstINR"),
                    IgstINR = ReadDec(r, "IgstINR"),
                    GrandTotalINR = ReadDec(r, "GrandTotalINR"),
                    EmiTenureMonths = r["EmiTenureMonths"] == DBNull.Value ? (int?)null : Convert.ToInt32(r["EmiTenureMonths"]),
                    EmiDownPaymentPct = r["EmiDownPaymentPct"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["EmiDownPaymentPct"]),
                    EstimatedMonthlyEmiINR = r["EstimatedMonthlyEmiINR"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["EstimatedMonthlyEmiINR"]),
                    LineItems = ds.Tables.Count > 1 ? ds.Tables[1] : new DataTable()
                };

                return dto;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetInvoiceDetail", ex);
                return null;
            }
        }

        public static void AddItemToCart(
            int userId,
            string itemType,
            int? projectId,
            int? planId,
            int? billingMonths,
            bool autoRenew)
        {
            new OrderData().AddToCart(userId, itemType, projectId, planId, billingMonths, autoRenew);
        }

        private static string ReadStr(DataRow r, string col)
        {
            return r[col] == DBNull.Value ? string.Empty : Convert.ToString(r[col]);
        }

        private static decimal ReadDec(DataRow r, string col)
        {
            return r[col] == DBNull.Value ? 0m : Convert.ToDecimal(r[col]);
        }
    }
}