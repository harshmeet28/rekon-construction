using System;
using System.Collections;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MyApplication01.Classes
{
    public class OrderData
    {
        private const string Filename = "OrderData.cs";

        private static string ConnStr
        {
            get { return ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString; }
        }

        public DataTable GetCartItems(int userId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "UserId", userId }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_GetCart", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetCartItems", ex);
                return new DataTable();
            }
        }

        public string GetBillingState(int userId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "BILLING_STATE" },
                    { "UserId", userId }
                };

                DataTable dt = db.GetDataFromStoredProcedure("dbo.sp_CartOperations", ht);
                if (dt != null && dt.Rows.Count > 0 && dt.Rows[0][0] != DBNull.Value)
                    return Convert.ToString(dt.Rows[0][0]).Trim();

                return string.Empty;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetBillingState", ex);
                return string.Empty;
            }
        }

        public bool RemoveCartItem(int userId, int cartItemId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "REMOVE_ITEM" },
                    { "UserId", userId },
                    { "CartItemId", cartItemId }
                };

                string raw = db.ExecuteProcedureGetReturnValue("dbo.sp_CartOperations", ht);
                int rows;
                return int.TryParse(raw, out rows) && rows > 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "RemoveCartItem", ex);
                return false;
            }
        }

        public DataTable GetCartSubtotalAndType(int userId)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Action", "SUBTOTAL" },
                    { "UserId", userId }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_CartOperations", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetCartSubtotalAndType", ex);
                return new DataTable();
            }
        }

        public DataTable ValidateCoupon(string code, decimal subtotalINR, string orderType)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Code", (code ?? string.Empty).Trim() },
                    { "SubtotalINR", subtotalINR },
                    { "OrderType", (orderType ?? "Project").Trim() }
                };
                return db.GetDataFromStoredProcedure("dbo.sp_ValidateCoupon", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ValidateCoupon", ex);
                return new DataTable();
            }
        }

        public DataTable CompleteDummyCheckout(
            int userId,
            string couponCode,
            string paymentMethod,
            string razorpayOrderId,
            string razorpayPaymentId,
            int emiTenureMonths,
            decimal emiDownPaymentPct,
            decimal estimatedMonthlyEmi)
                {
                    DataSet ds = new DataSet();

                    using (SqlConnection con = new SqlConnection(ConnStr))
                    using (SqlCommand cmd = new SqlCommand("dbo.sp_CompleteDummyCheckout", con))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        cmd.Parameters.Add("@CouponCode", SqlDbType.NVarChar, 40).Value =
                            string.IsNullOrWhiteSpace(couponCode) ? (object)DBNull.Value : couponCode.Trim();
                        cmd.Parameters.Add("@PaymentMethod", SqlDbType.NVarChar, 30).Value =
                            string.IsNullOrWhiteSpace(paymentMethod) ? "UPI" : paymentMethod.Trim();
                        cmd.Parameters.Add("@RazorpayOrderId", SqlDbType.NVarChar, 80).Value =
                            string.IsNullOrWhiteSpace(razorpayOrderId) ? string.Empty : razorpayOrderId.Trim();
                        cmd.Parameters.Add("@RazorpayPaymentId", SqlDbType.NVarChar, 80).Value =
                            string.IsNullOrWhiteSpace(razorpayPaymentId) ? string.Empty : razorpayPaymentId.Trim();
                        cmd.Parameters.Add("@EmiTenureMonths", SqlDbType.Int).Value =
                            emiTenureMonths > 0 ? (object)emiTenureMonths : DBNull.Value;

                        SqlParameter pDownPct = cmd.Parameters.Add("@EmiDownPaymentPct", SqlDbType.Decimal);
                        pDownPct.Precision = 5;
                        pDownPct.Scale = 2;
                        pDownPct.Value = emiDownPaymentPct > 0m ? (object)Math.Round(emiDownPaymentPct, 2) : DBNull.Value;

                        SqlParameter pEstEmi = cmd.Parameters.Add("@EstimatedMonthlyEmiINR", SqlDbType.Decimal);
                        pEstEmi.Precision = 18;
                        pEstEmi.Scale = 2;
                        pEstEmi.Value = estimatedMonthlyEmi > 0m ? (object)Math.Round(estimatedMonthlyEmi, 2) : DBNull.Value;

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            da.Fill(ds);
                        }
                    }

                    // Grab the final result set containing OrderId (skips extra result sets from sp_CreateOpenLead)
                    for (int i = ds.Tables.Count - 1; i >= 0; i--)
                    {
                        if (ds.Tables[i].Columns.Contains("OrderId") && ds.Tables[i].Rows.Count > 0)
                        {
                            return ds.Tables[i];
                        }
                    }

                    throw new InvalidOperationException(
                        "Checkout finished, but dbo.sp_CompleteDummyCheckout did not return a result set with OrderId.");
                }

        /// <summary>Returns 1 = logged new event, 2 = duplicate event, 0 = error.</summary>
        public int LogWebhookEvent(
            string provider,
            string eventId,
            string eventType,
            string razorpayOrderId,
            string razorpayPaymentId,
            decimal? amountINR,
            string currency,
            bool signatureValid,
            string processStatus,
            string rawPayload)
        {
            try
            {
                clsData db = new clsData();
                Hashtable ht = new Hashtable
                {
                    { "Provider", provider },
                    { "EventId", eventId },
                    { "EventType", eventType ?? "unknown" },
                    { "RazorpayOrderId", DbNullable(razorpayOrderId) },
                    { "RazorpayPaymentId", DbNullable(razorpayPaymentId) },
                    { "AmountINR", amountINR.HasValue ? (object)amountINR.Value : DBNull.Value },
                    { "Currency", DbNullable(currency) },
                    { "SignatureValid", signatureValid },
                    { "ProcessStatus", processStatus ?? "Received" },
                    { "RawPayload", rawPayload ?? string.Empty }
                };

                string raw = db.ExecuteProcedureGetReturnValue("dbo.sp_LogWebhookEvent", ht);
                int code;
                return int.TryParse(raw, out code) ? code : 0;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "LogWebhookEvent", ex);
                return 0;
            }
        }

        private static object DbNullable(string val)
        {
            return string.IsNullOrWhiteSpace(val) ? (object)DBNull.Value : val.Trim();
        }

        public DataSet GetInvoiceDetails(int invoiceId, int userId, bool isAdmin)
        {
            DataSet ds = new DataSet();
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetInvoiceDetails", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@InvoiceId", SqlDbType.Int).Value = invoiceId;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                cmd.Parameters.Add("@IsAdmin", SqlDbType.Bit).Value = isAdmin;

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(ds);
                }
            }
            return ds;
        }

        public void AddToCart(
            int userId,
            string itemType,
            int? projectId,
            int? planId,
            int? billingMonths,
            bool autoRenew)
        {
            using (SqlConnection con = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_AddToCart", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                cmd.Parameters.Add("@ItemType", SqlDbType.NVarChar, 20).Value = itemType;
                cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value = projectId.HasValue ? (object)projectId.Value : DBNull.Value;
                cmd.Parameters.Add("@PlanId", SqlDbType.Int).Value = planId.HasValue ? (object)planId.Value : DBNull.Value;
                cmd.Parameters.Add("@BillingMonths", SqlDbType.Int).Value = billingMonths.HasValue ? (object)billingMonths.Value : DBNull.Value;
                cmd.Parameters.Add("@AutoRenew", SqlDbType.Bit).Value = autoRenew;

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }
}