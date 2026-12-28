using System;
using System.Data;
using System.Linq;

namespace MyApplication01.Classes.Repository
{
    public class ActiveSubscriptionDto
    {
        public string PlanName { get; set; }
        public int BillingMonths { get; set; }
        public int UsedThisMonth { get; set; }
        public int MonthlyLeadLimit { get; set; }
        public string ValidUntilDisplay { get; set; }
        public bool AutoRenew { get; set; }
    }

    public class MembershipOverviewDto
    {
        public DataTable Plans { get; set; } = new DataTable();
        public ActiveSubscriptionDto ActiveSubscription { get; set; }
    }

    public class MembershipActionResultDto
    {
        public bool Success { get; set; }
        public int InvoiceId { get; set; }
        public string Message { get; set; }
    }

    public class RepMembership
    {
        private const string Filename = "RepMembership.cs";
        private static readonly int[] AllowedCycles = { 3, 6, 12 };

        public static MembershipOverviewDto GetOverview(int agentUserId)
        {
            MembershipOverviewDto overview = new MembershipOverviewDto();
            try
            {
                DataSet ds = new MembershipData().GetPlansAndSubscription(agentUserId);
                if (ds.Tables.Count > 0)
                    overview.Plans = ds.Tables[0];

                if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
                {
                    DataRow sub = ds.Tables[1].Rows[0];
                    overview.ActiveSubscription = new ActiveSubscriptionDto
                    {
                        PlanName = sub["PlanName"] == DBNull.Value ? string.Empty : Convert.ToString(sub["PlanName"]),
                        BillingMonths = sub["BillingMonths"] == DBNull.Value ? 0 : Convert.ToInt32(sub["BillingMonths"]),
                        UsedThisMonth = sub["UsedThisMonth"] == DBNull.Value ? 0 : Convert.ToInt32(sub["UsedThisMonth"]),
                        MonthlyLeadLimit = sub["MonthlyLeadLimit"] == DBNull.Value ? 0 : Convert.ToInt32(sub["MonthlyLeadLimit"]),
                        ValidUntilDisplay = sub["EndDate"] == DBNull.Value
                            ? "-"
                            : Convert.ToDateTime(sub["EndDate"]).ToString("dd MMM yyyy"),
                        AutoRenew = sub["AutoRenew"] != DBNull.Value && Convert.ToBoolean(sub["AutoRenew"])
                    };
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetOverview", ex);
            }

            return overview;
        }

        public static MembershipActionResultDto ToggleAutoRenew(int agentUserId, string actorRole, bool autoRenew)
        {
            try
            {
                new MembershipData().ToggleAutoRenew(agentUserId, autoRenew);
                RepAudit.Log(
                    agentUserId,
                    actorRole,
                    "MEMBERSHIP_AUTORENEW_TOGGLED",
                    "Payments",
                    agentUserId.ToString(),
                    autoRenew ? "Enabled auto-pay renewal." : "Disabled auto-pay renewal.",
                    autoRenew ? "OFF" : "ON",
                    autoRenew ? "ON" : "OFF");

                return new MembershipActionResultDto
                {
                    Success = true,
                    Message = autoRenew
                        ? "Auto-Pay Renewal enabled for your subscription."
                        : "Auto-Pay Renewal disabled. Your plan will not auto-charge on expiry."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ToggleAutoRenew", ex);
                return new MembershipActionResultDto
                {
                    Success = false,
                    Message = "Could not update Auto-Pay preference."
                };
            }
        }

        public static MembershipActionResultDto SimulateAutoRenewal(int agentUserId, string actorRole)
        {
            try
            {
                int invoiceId = new MembershipData().ProcessAutoRenewal(agentUserId, forceDemoSimulate: true);
                if (invoiceId <= 0)
                {
                    return new MembershipActionResultDto
                    {
                        Success = false,
                        Message = "Auto-renewal requires an active plan with Auto-Pay enabled."
                    };
                }

                RepAudit.Log(
                    agentUserId,
                    actorRole,
                    "MEMBERSHIP_RENEWED_DEV",
                    "Payments",
                    invoiceId.ToString(),
                    "Simulated agent subscription renewal invoice #" + invoiceId);

                return new MembershipActionResultDto
                {
                    Success = true,
                    InvoiceId = invoiceId,
                    Message = "Auto-renewal processed."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "SimulateAutoRenewal", ex);
                return new MembershipActionResultDto
                {
                    Success = false,
                    Message = "Auto-renewal failed: " + ex.Message
                };
            }
        }

        public static MembershipActionResultDto AddPlanToCart(
            int agentUserId,
            string actorRole,
            int planId,
            int billingMonths,
            bool autoRenew)
        {
            if (planId <= 0)
                return new MembershipActionResultDto { Success = false, Message = "Invalid membership plan selected." };

            if (!AllowedCycles.Contains(billingMonths))
                return new MembershipActionResultDto { Success = false, Message = "Select a valid billing cycle (3, 6, or 12 months)." };

            try
            {
                RepOrders.AddItemToCart(agentUserId, "Membership", null, planId, billingMonths, autoRenew);
                RepAudit.Log(
                    agentUserId,
                    actorRole,
                    "PLAN_ADDED_TO_CART",
                    "Payments",
                    planId.ToString(),
                    $"Added plan #{planId} ({billingMonths} months, AutoRenew={autoRenew}) to cart.");

                return new MembershipActionResultDto
                {
                    Success = true,
                    Message = "Membership added to cart."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "AddPlanToCart", ex);
                return new MembershipActionResultDto
                {
                    Success = false,
                    Message = ex.Message
                };
            }
        }
    }
}