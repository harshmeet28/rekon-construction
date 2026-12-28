using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Agent
{
    public partial class Memberships : Page
    {
        private bool CurrentAutoRenew
        {
            get { return ViewState["CurrentAutoRenew"] != null && (bool)ViewState["CurrentAutoRenew"]; }
            set { ViewState["CurrentAutoRenew"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            if (!IsPostBack)
            {
                BindPlansAndSubscription(userId);
            }
        }

        private void BindPlansAndSubscription(int agentUserId)
        {
            MembershipOverviewDto overview = RepMembership.GetOverview(agentUserId);
            rptPlans.DataSource = overview.Plans;
            rptPlans.DataBind();

            if (overview.ActiveSubscription != null)
            {
                ActiveSubscriptionDto sub = overview.ActiveSubscription;
                pnlActiveSub.Visible = true;

                lblActivePlan.Text = Server.HtmlEncode($"{sub.PlanName} ({sub.BillingMonths} Months)");
                lblQuotaUsage.Text = Server.HtmlEncode($"{sub.UsedThisMonth} / {sub.MonthlyLeadLimit} this month");
                lblValidUntil.Text = Server.HtmlEncode(sub.ValidUntilDisplay);

                CurrentAutoRenew = sub.AutoRenew;
                lblAutoPayState.Text = sub.AutoRenew ? "ON (Auto-Debit)" : "OFF (Manual)";
                btnToggleAutoPay.Text = sub.AutoRenew ? "Disable Auto-Pay" : "Enable Auto-Pay";
                btnSimulateRenewal.Visible = sub.AutoRenew;
            }
            else
            {
                pnlActiveSub.Visible = false;
            }
        }

        protected void btnToggleAutoPay_Click(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);
            string role = Convert.ToString(Session["LoginRole"]);

            MembershipActionResultDto result = RepMembership.ToggleAutoRenew(userId, role, !CurrentAutoRenew);
            pnlServerAlert.Visible = true;
            pnlServerAlert.CssClass = result.Success ? "ms-toast ok" : "ms-toast err";
            lblServerAlert.Text = Server.HtmlEncode(result.Message);

            BindPlansAndSubscription(userId);
        }

        protected void btnSimulateRenewal_Click(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);
            string role = Convert.ToString(Session["LoginRole"]);

            MembershipActionResultDto result = RepMembership.SimulateAutoRenewal(userId, role);
            if (result.Success && result.InvoiceId > 0)
            {
                Response.Redirect("~/Invoice.aspx?id=" + result.InvoiceId, false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            pnlServerAlert.Visible = true;
            pnlServerAlert.CssClass = "ms-toast err";
            lblServerAlert.Text = Server.HtmlEncode(result.Message);
        }

        [WebMethod(EnableSession = true)]
        public static MembershipActionResultDto AddPlanToCart(int planId, int billingMonths, bool autoRenew)
        {
            int userId;
            try
            {
                userId = RoleSecurity.RequireApiRoles("Agent", "Admin");
            }
            catch (HttpException ex)
            {
                return new MembershipActionResultDto { Success = false, Message = ex.Message };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepMembership.AddPlanToCart(userId, role, planId, billingMonths, autoRenew);
        }
    }
}