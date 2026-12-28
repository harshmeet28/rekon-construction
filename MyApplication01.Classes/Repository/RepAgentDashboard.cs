using System;
using System.Collections.Generic;
using System.Data;

namespace MyApplication01.Classes.Repository
{
    public class AgentMembershipSnapshotDto
    {
        public bool HasActivePlan { get; set; }
        public string PlanName { get; set; } = "No Active Plan";
        public int BillingMonths { get; set; }
        public int UsedThisMonth { get; set; }
        public int MonthlyLeadLimit { get; set; }
        public int RemainingLeads { get; set; }
        public int UsagePercent { get; set; }
        public string ValidUntilDisplay { get; set; } = "-";
        public bool AutoRenew { get; set; }
        public bool CanClaim { get; set; }
    }

    public class LeadPipelineStageDto
    {
        public string StatusKey { get; set; }
        public string Label { get; set; }
        public int Count { get; set; }
        public int Percent { get; set; }
        public string PillClass { get; set; }
    }

    public class OpenLeadPreviewDto
    {
        public int LeadId { get; set; }
        public string ProjectTitle { get; set; }
        public string CategoryName { get; set; }
        public string Location { get; set; }
        public string AreaSpec { get; set; }
        public string EstimatedValueShort { get; set; }
        public string MaskedCustomerName { get; set; }
        public string PostedAt { get; set; }
    }

    public class ClaimedLeadPreviewDto
    {
        public int LeadId { get; set; }
        public string ProjectTitle { get; set; }
        public string CategoryName { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string Location { get; set; }
        public string EstimatedValueShort { get; set; }
        public string LeadStatus { get; set; }
        public string StatusPillClass { get; set; }
        public string AssignedAt { get; set; }
    }

    public class AgentDashboardViewDto
    {
        public AgentMembershipSnapshotDto Membership { get; set; } = new AgentMembershipSnapshotDto();
        public int OpenLeadsCount { get; set; }
        public int TotalClaimedLeads { get; set; }
        public int ConvertedLeadsCount { get; set; }
        public int ConversionPercent { get; set; }

        public List<LeadPipelineStageDto> LeadPipeline { get; set; } = new List<LeadPipelineStageDto>();
        public List<OpenLeadPreviewDto> OpenLeadPreview { get; set; } = new List<OpenLeadPreviewDto>();
        public List<ClaimedLeadPreviewDto> RecentClaimedLeads { get; set; } = new List<ClaimedLeadPreviewDto>();

        public PortalDashboardDto Bookings { get; set; } = new PortalDashboardDto();
    }

    public class RepAgentDashboard
    {
        private const string Filename = "RepAgentDashboard.cs";

        public static AgentDashboardViewDto GetAgentDashboard(int agentUserId, string userName, string role)
        {
            AgentDashboardViewDto dto = new AgentDashboardViewDto();

            try
            {
                // 1. Bookings & Cart (reuses RepPortal without extra ArchitectureStore query)
                dto.Bookings = RepPortal.GetPortalDashboard(agentUserId, userName, role, includeFeaturedProjects: false);

                // 2. Active Membership & Quota
                MembershipOverviewDto mem = RepMembership.GetOverview(agentUserId);
                LeadMarketplaceDto market = RepLead.GetMarketplace(agentUserId);

                if (mem.ActiveSubscription != null)
                {
                    ActiveSubscriptionDto sub = mem.ActiveSubscription;
                    dto.Membership = BuildMembershipSnapshot(
                        true,
                        sub.PlanName,
                        sub.BillingMonths,
                        sub.UsedThisMonth,
                        sub.MonthlyLeadLimit,
                        sub.ValidUntilDisplay,
                        sub.AutoRenew);
                }
                else if (market.Quota != null && market.Quota.HasActiveSubscription)
                {
                    dto.Membership = BuildMembershipSnapshot(
                        true,
                        market.Quota.PlanName,
                        0,
                        market.Quota.UsedThisMonth,
                        market.Quota.MonthlyLeadLimit,
                        "-",
                        false);
                }

                // 3. Open Marketplace Leads Count + Top 4 Preview
                LoadOpenLeadsPreview(market.OpenLeads, dto, 4);

                // 4. Claimed Leads Pipeline + Recent 5 Rows
                DataTable dtClaimed = RepLead.GetClaimedLeads(agentUserId);
                LoadClaimedLeadsSummary(dtClaimed, dto, 5);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetAgentDashboard", ex);
            }

            return dto;
        }

        private static AgentMembershipSnapshotDto BuildMembershipSnapshot(
            bool hasActive,
            string planName,
            int billingMonths,
            int used,
            int limit,
            string validUntil,
            bool autoRenew)
        {
            int safeUsed = Math.Max(0, used);
            int safeLimit = Math.Max(0, limit);
            int remaining = Math.Max(0, safeLimit - safeUsed);
            int pct = safeLimit > 0 ? Math.Min(100, (int)Math.Round((safeUsed * 100.0) / safeLimit)) : 0;

            return new AgentMembershipSnapshotDto
            {
                HasActivePlan = hasActive,
                PlanName = string.IsNullOrWhiteSpace(planName) ? "Active Plan" : planName,
                BillingMonths = billingMonths,
                UsedThisMonth = safeUsed,
                MonthlyLeadLimit = safeLimit,
                RemainingLeads = remaining,
                UsagePercent = pct,
                ValidUntilDisplay = string.IsNullOrWhiteSpace(validUntil) ? "-" : validUntil,
                AutoRenew = autoRenew,
                CanClaim = hasActive && safeUsed < safeLimit
            };
        }

        private static void LoadOpenLeadsPreview(DataTable dt, AgentDashboardViewDto dto, int maxItems)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            dto.OpenLeadsCount = dt.Rows.Count;

            bool hasId = dt.Columns.Contains("LeadId");
            bool hasTitle = dt.Columns.Contains("ProjectTitle");
            bool hasCat = dt.Columns.Contains("CategoryName");
            bool hasCity = dt.Columns.Contains("CustomerCity");
            bool hasState = dt.Columns.Contains("CustomerState");
            bool hasArea = dt.Columns.Contains("AreaSpec");
            bool hasEst = dt.Columns.Contains("EstimatedConstructionCostINR");
            bool hasMasked = dt.Columns.Contains("MaskedCustomerName");
            bool hasCreated = dt.Columns.Contains("CreatedAt");

            foreach (DataRow r in dt.Rows)
            {
                if (dto.OpenLeadPreview.Count >= maxItems)
                    break;

                string city = hasCity ? ReadStr(r, "CustomerCity") : string.Empty;
                string state = hasState ? ReadStr(r, "CustomerState") : string.Empty;

                dto.OpenLeadPreview.Add(new OpenLeadPreviewDto
                {
                    LeadId = hasId && r["LeadId"] != DBNull.Value ? Convert.ToInt32(r["LeadId"]) : 0,
                    ProjectTitle = hasTitle ? ReadStr(r, "ProjectTitle", "Untitled Project") : "Untitled Project",
                    CategoryName = hasCat ? ReadStr(r, "CategoryName", "General") : "General",
                    Location = JoinLocation(city, state),
                    AreaSpec = hasArea ? ReadStr(r, "AreaSpec", "-") : "-",
                    EstimatedValueShort = hasEst ? RepLead.FormatInrShort(r["EstimatedConstructionCostINR"]) : "-",
                    MaskedCustomerName = hasMasked ? ReadStr(r, "MaskedCustomerName", "Verified Customer") : "Verified Customer",
                    PostedAt = hasCreated && r["CreatedAt"] != DBNull.Value
                        ? Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy")
                        : "-"
                });
            }
        }

        private static void LoadClaimedLeadsSummary(DataTable dt, AgentDashboardViewDto dto, int maxItems)
        {
            Dictionary<string, int> counts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase)
            {
                { "Assigned", 0 },
                { "Contacted", 0 },
                { "SiteVisit", 0 },
                { "Converted", 0 },
                { "Closed", 0 }
            };

            if (dt != null && dt.Rows.Count > 0)
            {
                dto.TotalClaimedLeads = dt.Rows.Count;

                bool hasId = dt.Columns.Contains("LeadId");
                bool hasTitle = dt.Columns.Contains("ProjectTitle");
                bool hasCat = dt.Columns.Contains("CategoryName");
                bool hasCust = dt.Columns.Contains("CustomerName");
                bool hasPhone = dt.Columns.Contains("CustomerPhone");
                bool hasCity = dt.Columns.Contains("CustomerCity");
                bool hasState = dt.Columns.Contains("CustomerState");
                bool hasEst = dt.Columns.Contains("EstimatedConstructionCostINR");
                bool hasStatus = dt.Columns.Contains("LeadStatus");
                bool hasAssigned = dt.Columns.Contains("AssignedAt");

                foreach (DataRow r in dt.Rows)
                {
                    string status = hasStatus ? ReadStr(r, "LeadStatus", "Assigned") : "Assigned";
                    if (counts.ContainsKey(status))
                        counts[status]++;
                    else
                        counts["Assigned"]++;

                    if (status.Equals("Converted", StringComparison.OrdinalIgnoreCase))
                        dto.ConvertedLeadsCount++;

                    if (dto.RecentClaimedLeads.Count < maxItems)
                    {
                        string city = hasCity ? ReadStr(r, "CustomerCity") : string.Empty;
                        string state = hasState ? ReadStr(r, "CustomerState") : string.Empty;

                        dto.RecentClaimedLeads.Add(new ClaimedLeadPreviewDto
                        {
                            LeadId = hasId && r["LeadId"] != DBNull.Value ? Convert.ToInt32(r["LeadId"]) : 0,
                            ProjectTitle = hasTitle ? ReadStr(r, "ProjectTitle", "Untitled Project") : "Untitled Project",
                            CategoryName = hasCat ? ReadStr(r, "CategoryName", "-") : "-",
                            CustomerName = hasCust ? ReadStr(r, "CustomerName", "-") : "-",
                            CustomerPhone = hasPhone ? ReadStr(r, "CustomerPhone", "-") : "-",
                            Location = JoinLocation(city, state),
                            EstimatedValueShort = hasEst ? RepLead.FormatInrShort(r["EstimatedConstructionCostINR"]) : "-",
                            LeadStatus = status,
                            StatusPillClass = RepLead.GetStatusPillClass(status),
                            AssignedAt = hasAssigned && r["AssignedAt"] != DBNull.Value
                                ? Convert.ToDateTime(r["AssignedAt"]).ToString("dd MMM yyyy")
                                : "-"
                        });
                    }
                }

                dto.ConversionPercent = dto.TotalClaimedLeads > 0
                    ? (int)Math.Round((dto.ConvertedLeadsCount * 100.0) / dto.TotalClaimedLeads)
                    : 0;
            }

            string[][] stages =
            {
                new[] { "Assigned", "Assigned" },
                new[] { "Contacted", "Contacted" },
                new[] { "SiteVisit", "Site Visit Scheduled" },
                new[] { "Converted", "Converted" },
                new[] { "Closed", "Closed" }
            };

            foreach (string[] st in stages)
            {
                string key = st[0];
                int stageCount = counts[key];
                int stagePct = dto.TotalClaimedLeads > 0
                    ? (int)Math.Round((stageCount * 100.0) / dto.TotalClaimedLeads)
                    : 0;

                dto.LeadPipeline.Add(new LeadPipelineStageDto
                {
                    StatusKey = key,
                    Label = st[1],
                    Count = stageCount,
                    Percent = stagePct,
                    PillClass = RepLead.GetStatusPillClass(key)
                });
            }
        }

        private static string JoinLocation(string city, string state)
        {
            if (!string.IsNullOrWhiteSpace(city) && !string.IsNullOrWhiteSpace(state))
                return city + ", " + state;
            if (!string.IsNullOrWhiteSpace(city))
                return city;
            if (!string.IsNullOrWhiteSpace(state))
                return state;
            return "Location not set";
        }

        private static string ReadStr(DataRow r, string col, string fallback = "")
        {
            if (r[col] == DBNull.Value) return fallback;
            string s = Convert.ToString(r[col]);
            return string.IsNullOrWhiteSpace(s) ? fallback : s.Trim();
        }
    }
}