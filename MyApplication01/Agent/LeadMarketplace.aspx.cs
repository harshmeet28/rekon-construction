using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using MyApplication01.Classes;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Agent
{
    public partial class LeadMarketplace : Page
    {
        protected bool CanClaim { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!RoleSecurity.RequireRoles(this, "Agent", "Admin")) return;
            int userId = Convert.ToInt32(Session["LoginUserId"]);

            if (!IsPostBack)
            {
                BindMarketplace(userId);
            }
        }

        private void BindMarketplace(int agentUserId)
        {
            LeadMarketplaceDto data = RepLead.GetMarketplace(agentUserId);

            lblPlanBadge.Text = Server.HtmlEncode(data.Quota.PlanName);
            lblQuotaCount.Text = $"{data.Quota.UsedThisMonth} / {data.Quota.MonthlyLeadLimit}";
            CanClaim = data.Quota.CanClaim;
            pnlNoSubWarning.Visible = !data.Quota.HasActiveSubscription;

            bool hasLeads = data.OpenLeads != null && data.OpenLeads.Rows.Count > 0;
            pnlNoLeads.Visible = !hasLeads;

            rptOpenLeads.DataSource = data.OpenLeads;
            rptOpenLeads.DataBind();
        }

        [WebMethod(EnableSession = true)]
        public static LeadClaimResultDto ClaimLead(int leadId)
        {
            int agentUserId;
            try
            {
                agentUserId = RoleSecurity.RequireApiRoles("Agent", "Admin");
            }
            catch (HttpException ex)
            {
                return new LeadClaimResultDto
                {
                    Success = false,
                    Message = ex.Message
                };
            }

            string role = Convert.ToString(HttpContext.Current.Session["LoginRole"]);
            return RepLead.ClaimLead(agentUserId, role, leadId);
        }

        protected string FormatInrShort(object val)
        {
            return RepLead.FormatInrShort(val);
        }
    }
}