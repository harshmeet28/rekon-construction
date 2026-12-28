using System;
using System.Data;
using System.Globalization;
using System.Linq;

namespace MyApplication01.Classes.Repository
{
    public class LeadSubscriptionQuotaDto
    {
        public bool HasActiveSubscription { get; set; }
        public string PlanName { get; set; } = "No Active Plan";
        public int UsedThisMonth { get; set; }
        public int MonthlyLeadLimit { get; set; }
        public bool CanClaim { get; set; }
    }

    public class LeadMarketplaceDto
    {
        public LeadSubscriptionQuotaDto Quota { get; set; } = new LeadSubscriptionQuotaDto();
        public DataTable OpenLeads { get; set; } = new DataTable();
    }

    public class LeadClaimResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public int UsedThisMonth { get; set; }
        public int MonthlyLeadLimit { get; set; }
    }

    public class LeadActionResultDto
    {
        public bool Success { get; set; }
        public string Message { get; set; }
    }

    public class RepLead
    {
        private const string Filename = "RepLead.cs";
        private static readonly CultureInfo InrCulture = new CultureInfo("en-IN");

        public static readonly string[] AllowedStatuses =
        {
            "Assigned",
            "Contacted",
            "SiteVisit",
            "Converted",
            "Closed"
        };

        public static LeadMarketplaceDto GetMarketplace(int agentUserId)
        {
            LeadMarketplaceDto dto = new LeadMarketplaceDto();

            try
            {
                DataSet ds = new LeadData().GetLeadMarketplace(agentUserId);

                if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                {
                    DataRow sub = ds.Tables[0].Rows[0];
                    int used = sub.Table.Columns.Contains("UsedThisMonth") && sub["UsedThisMonth"] != DBNull.Value
                        ? Convert.ToInt32(sub["UsedThisMonth"])
                        : 0;
                    int limit = sub.Table.Columns.Contains("MonthlyLeadLimit") && sub["MonthlyLeadLimit"] != DBNull.Value
                        ? Convert.ToInt32(sub["MonthlyLeadLimit"])
                        : 0;
                    string planName = sub.Table.Columns.Contains("PlanName") && sub["PlanName"] != DBNull.Value
                        ? Convert.ToString(sub["PlanName"])
                        : "Active Plan";

                    dto.Quota = new LeadSubscriptionQuotaDto
                    {
                        HasActiveSubscription = true,
                        PlanName = planName,
                        UsedThisMonth = used,
                        MonthlyLeadLimit = limit,
                        CanClaim = used < limit
                    };
                }

                if (ds.Tables.Count > 1 && ds.Tables[1] != null)
                {
                    dto.OpenLeads = ds.Tables[1];
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetMarketplace", ex);
            }

            return dto;
        }

        public static LeadClaimResultDto ClaimLead(int agentUserId, string actorRole, int leadId)
        {
            if (leadId <= 0)
            {
                return new LeadClaimResultDto
                {
                    Success = false,
                    Message = "Invalid lead selected."
                };
            }

            try
            {
                DataTable dt = new LeadData().ClaimLead(agentUserId, leadId);
                if (dt == null || dt.Rows.Count == 0)
                {
                    return new LeadClaimResultDto
                    {
                        Success = false,
                        Message = "Unable to process claim."
                    };
                }

                DataRow r = dt.Rows[0];
                LeadClaimResultDto result = new LeadClaimResultDto
                {
                    Success = r["Success"] != DBNull.Value && Convert.ToBoolean(r["Success"]),
                    Message = r["Message"] == DBNull.Value ? "Claim processed." : Convert.ToString(r["Message"]),
                    UsedThisMonth = r["UsedThisMonth"] == DBNull.Value ? 0 : Convert.ToInt32(r["UsedThisMonth"]),
                    MonthlyLeadLimit = r["MonthlyLeadLimit"] == DBNull.Value ? 0 : Convert.ToInt32(r["MonthlyLeadLimit"])
                };

                if (result.Success)
                {
                    RepAudit.Log(
                        agentUserId,
                        actorRole,
                        "LEAD_CLAIMED",
                        "Leads",
                        leadId.ToString(),
                        $"Claimed lead #{leadId} ({result.UsedThisMonth}/{result.MonthlyLeadLimit} monthly quota used).");
                }

                return result;
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "ClaimLead", ex);
                return new LeadClaimResultDto
                {
                    Success = false,
                    Message = "Error while claiming lead. Check dbo.Errors for details."
                };
            }
        }

        public static DataTable GetClaimedLeads(int agentUserId)
        {
            try
            {
                return new LeadData().GetAgentClaimedLeads(agentUserId) ?? new DataTable();
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetClaimedLeads", ex);
                return new DataTable();
            }
        }

        public static LeadActionResultDto UpdateLeadStatus(
            int agentUserId,
            string actorRole,
            int leadId,
            string leadStatus,
            string agentNotes)
        {
            if (leadId <= 0)
                return new LeadActionResultDto { Success = false, Message = "Invalid lead ID." };

            string cleanStatus = (leadStatus ?? string.Empty).Trim();
            string matchedStatus = AllowedStatuses.FirstOrDefault(
                s => s.Equals(cleanStatus, StringComparison.OrdinalIgnoreCase));

            if (matchedStatus == null)
                return new LeadActionResultDto { Success = false, Message = "Invalid lead status selected." };

            string cleanNotes = (agentNotes ?? string.Empty).Trim();
            if (cleanNotes.Length > 600)
                cleanNotes = cleanNotes.Substring(0, 600);

            try
            {
                int rows = new LeadData().UpdateLeadStatus(leadId, agentUserId, matchedStatus, cleanNotes);
                if (rows == 0)
                {
                    return new LeadActionResultDto
                    {
                        Success = false,
                        Message = "Lead was not found or is not assigned to your account."
                    };
                }

                RepAudit.Log(
                    agentUserId,
                    actorRole,
                    "LEAD_STATUS_UPDATED",
                    "Leads",
                    leadId.ToString(),
                    $"Updated lead #{leadId} status to {matchedStatus}.",
                    null,
                    matchedStatus);

                return new LeadActionResultDto
                {
                    Success = true,
                    Message = $"Lead #{leadId} updated to {matchedStatus}."
                };
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "UpdateLeadStatus", ex);
                return new LeadActionResultDto
                {
                    Success = false,
                    Message = "Database error while updating lead. Check dbo.Errors for details."
                };
            }
        }

        public static string GetStatusPillClass(string status)
        {
            string s = (status ?? string.Empty).Trim().ToLowerInvariant();
            if (s == "converted") return "rk-pill-green";
            if (s == "sitevisit" || s == "contacted") return "rk-pill-amber";
            if (s == "assigned") return "rk-pill-blue";
            return "rk-pill-slate";
        }

        public static string FormatInrShort(object val)
        {
            decimal amt = val == null || val == DBNull.Value ? 0m : Convert.ToDecimal(val);
            if (amt >= 10000000m) return "₹" + (amt / 10000000m).ToString("0.##", InrCulture) + " Cr";
            if (amt >= 100000m) return "₹" + (amt / 100000m).ToString("0.##", InrCulture) + " L";
            return "₹" + amt.ToString("N0", InrCulture);
        }
    }
}