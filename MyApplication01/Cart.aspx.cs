using System;
using System.Globalization;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01
{
    public partial class Cart : Page
    {
        protected int CartCount { get; set; }
        protected string CartOrderType { get; set; } = "Project";
        protected string BillingState { get; set; } = RepCalculation.DefaultSellerState;
        protected bool IsIntraState { get; set; } = true;
        protected string CartSubtotalJson { get; set; } = "0";
        protected string TotalEstimatedCostJson { get; set; } = "0";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this)) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            if (!IsPostBack)
            {
                BindCart(userId);
            }
        }

        private void BindCart(int userId)
        {
            string role = Convert.ToString(Session["LoginRole"]);
            lnkBrowse.NavigateUrl = string.Equals(role, "Agent", StringComparison.OrdinalIgnoreCase)
                ? ResolveUrl("~/Agent/Memberships.aspx")
                : ResolveUrl("~/Customer/ArchitectureStore.aspx");

            CartViewDto view = RepOrders.GetCartView(userId);
            BillingState = view.BillingState;
            IsIntraState = view.IsIntraState;
            CartCount = view.CartCount;

            if (CartCount == 0)
            {
                pnlEmptyCart.Visible = true;
                pnlCartContent.Visible = false;
                return;
            }

            pnlEmptyCart.Visible = false;
            pnlCartContent.Visible = true;

            CartOrderType = view.CartOrderType;
            CartSubtotalJson = view.SubtotalINR.ToString("0.00", CultureInfo.InvariantCulture);
            TotalEstimatedCostJson = view.TotalEstimatedCostINR.ToString("0.00", CultureInfo.InvariantCulture);

            rptCart.DataSource = view.Items;
            rptCart.DataBind();
        }

        protected void rptCart_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "RemoveItem") return;

            if (!RoleSecurity.RequireRoles(this)) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            int cartItemId;
            if (int.TryParse(Convert.ToString(e.CommandArgument), out cartItemId) && cartItemId > 0)
            {
                RepOrders.RemoveCartItem(userId, cartItemId);
            }

            BindCart(userId);
        }

        [WebMethod(EnableSession = true)]
        public static CouponResultDto ApplyCoupon(string code)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles();
            }
            catch (HttpException ex)
            {
                return new CouponResultDto { IsValid = false, Message = ex.Message, DiscountINR = 0m };
            }

            return RepOrders.ApplyCoupon(userId, code);
        }

        [WebMethod(EnableSession = true)]
        public static CheckoutResultDto CompleteDummyPayment(
            string couponCode,
            string paymentMethod,
            int emiTenureMonths,
            decimal emiDownPaymentPct,
            decimal estimatedMonthlyEmi)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles();
            }
            catch (HttpException ex)
            {
                return new CheckoutResultDto { Success = false, Message = ex.Message };
            }

            return RepOrders.CompleteDummyCheckout(
                userId,
                couponCode,
                paymentMethod,
                emiTenureMonths,
                emiDownPaymentPct,
                estimatedMonthlyEmi);
        }

        protected string ResolveThumb(object urlObj, object typeObj)
        {
            string type = Convert.ToString(typeObj);
            if (type == "Membership")
                return "https://ui-avatars.com/api/?name=SaaS&background=032f35&color=34d399&size=128";

            string url = Convert.ToString(urlObj);
            if (string.IsNullOrWhiteSpace(url))
                return "https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=300&q=70";

            return url.StartsWith("~") ? ResolveUrl(url) : url;
        }

        protected string RenderItemExtra(object typeObj, object estObj, object deductObj, object autoRenewObj)
        {
            if (Convert.ToString(typeObj) == "Membership")
            {
                bool auto = autoRenewObj != DBNull.Value && Convert.ToBoolean(autoRenewObj);
                return auto ? "Auto-Pay Renewal: <strong>Enabled</strong>" : "Auto-Pay Renewal: Manual";
            }

            decimal est = estObj == DBNull.Value ? 0m : Convert.ToDecimal(estObj);
            decimal pct = deductObj == DBNull.Value ? 25m : Convert.ToDecimal(deductObj);
            string estStr = est >= 10000000m
                ? "₹" + (est / 10000000m).ToString("0.##", new CultureInfo("en-IN")) + " Cr"
                : FormatInr(est);

            return $"Est. Construction Cost: <strong>{estStr}</strong> &bull; Adjustable Fee ({pct:0.##}% cancel deduction)";
        }

        protected string FormatInr(object val)
        {
            decimal amt = val == DBNull.Value ? 0m : Convert.ToDecimal(val);
            return RepCalculation.FormatInr(amt, decimals: true);
        }
    }
}