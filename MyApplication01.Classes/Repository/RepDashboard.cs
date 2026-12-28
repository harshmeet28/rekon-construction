using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;

namespace MyApplication01.Classes.Repository
{
    public class DashboardViewDto
    {
        public int CurrentUserId { get; set; }

        // User KPIs
        public int TotalUsers { get; set; }
        public int TotalActive { get; set; }
        public int TotalCustomers { get; set; }
        public int TotalEmployees { get; set; }
        public int TotalAgents { get; set; }
        public int TotalAdmins { get; set; }
        public int NewUsersLast30Days { get; set; }

        // Project KPIs (from AddProject)
        public int TotalProjects { get; set; }
        public int ActiveProjects { get; set; }
        public int CompletedProjects { get; set; }
        public decimal TotalProjectBudget { get; set; }

        // Charts
        public List<RoleSliceDto> RoleDistribution { get; set; } = new List<RoleSliceDto>();
        public List<TrendPointDto> RegistrationTrend { get; set; } = new List<TrendPointDto>();

        // Live Project Site Cards
        public List<ProjectMilestoneDto> LiveProjects { get; set; } = new List<ProjectMilestoneDto>();

        // Paginated Users Table
        public int TotalRecords { get; set; }
        public int CurrentPage { get; set; }
        public int TotalPages { get; set; }
        public List<DashboardUserRowDto> Users { get; set; } = new List<DashboardUserRowDto>();
    }

    public class RoleSliceDto
    {
        public string RoleName { get; set; }
        public int Count { get; set; }
        public int Percent { get; set; }
    }

    public class TrendPointDto
    {
        public string Label { get; set; }
        public int NewUsers { get; set; }
    }

    public class ProjectMilestoneDto
    {
        public long Id { get; set; }
        public string ProjectName { get; set; }
        public string Location { get; set; }
        public string StatusText { get; set; }
        public string ImagePath { get; set; }
        public int ProgressPercent { get; set; }
        public decimal EstimatedBudget { get; set; }
    }

    public class DashboardUserRowDto
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Initials { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public string Role { get; set; }
        public bool IsActive { get; set; }
        public string CreatedAt { get; set; }
    }

    public class RepDashboard
    {
        private const string Filename = "RepDashboard.cs";

        public static DashboardViewDto GetAdminDashboard(
            int currentUserId,
            string search,
            string role,
            int status,
            int page,
            int pageSize = 10)
        {
            DashboardViewDto dto = new DashboardViewDto
            {
                CurrentUserId = currentUserId
            };

            string safeRole = RepUsers.IsAllowedRole(role) ? role : "All";
            int safeStatus = (status == 0 || status == 1) ? status : 2;
            int safePage = page < 1 ? 1 : page;
            int safePageSize = pageSize < 1 ? 10 : pageSize;

            try
            {
                AdminAnalytics analytics = new AdminAnalytics();

                // 1. Role Counts -> KPI Cards & Donut Chart
                LoadRoleCounts(analytics.GetRoleCounts(), dto);

                // 2. Last 30 Days Registration Trend -> Line Chart
                LoadRegistrationTrend(analytics.GetRegistrationTrend(), dto);

                // 3. Projects KPIs & Top 4 Active Sites (reuses existing AddProject)
                // Note: for very large portfolios (500+ projects), move aggregation into a SQL SUM/COUNT SP.
                LoadProjectSummary(dto);

                // 4. Filtered Users Count & Paged Table
                dto.TotalRecords = analytics.GetFilteredUserCount(search, safeRole, safeStatus);
                dto.TotalPages = Math.Max(1, (int)Math.Ceiling(dto.TotalRecords / (double)safePageSize));
                if (safePage > dto.TotalPages) safePage = dto.TotalPages;
                dto.CurrentPage = safePage;

                DataTable dtUsers = analytics.GetFilteredUsers(search, safeRole, safeStatus, safePage, safePageSize);
                if (dtUsers != null && dtUsers.Rows.Count > 0)
                {
                    foreach (DataRow r in dtUsers.Rows)
                    {
                        string fullName = r["FullName"] == DBNull.Value ? string.Empty : Convert.ToString(r["FullName"]);
                        dto.Users.Add(new DashboardUserRowDto
                        {
                            UserId = Convert.ToInt32(r["UserId"]),
                            FullName = fullName,
                            Initials = GetInitials(fullName),
                            Email = r["Email"] == DBNull.Value ? string.Empty : Convert.ToString(r["Email"]),
                            PhoneNumber = r["PhoneNumber"] == DBNull.Value ? string.Empty : Convert.ToString(r["PhoneNumber"]),
                            Role = r["Role"] == DBNull.Value ? string.Empty : Convert.ToString(r["Role"]),
                            IsActive = r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]),
                            CreatedAt = r["CreatedAt"] == DBNull.Value
                                ? string.Empty
                                : Convert.ToDateTime(r["CreatedAt"]).ToString("dd MMM yyyy")
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetAdminDashboard", ex);
            }

            return dto;
        }

        private static void LoadRoleCounts(DataTable dt, DashboardViewDto dto)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            foreach (DataRow r in dt.Rows)
            {
                string roleName = Convert.ToString(r["RoleName"]) ?? "Unknown";
                int count = r["TotalCount"] == DBNull.Value ? 0 : Convert.ToInt32(r["TotalCount"]);
                int active = r["ActiveCount"] == DBNull.Value ? 0 : Convert.ToInt32(r["ActiveCount"]);

                dto.TotalUsers += count;
                dto.TotalActive += active;

                if (roleName.Equals("Customer", StringComparison.OrdinalIgnoreCase)) dto.TotalCustomers += count;
                else if (roleName.Equals("Employee", StringComparison.OrdinalIgnoreCase)) dto.TotalEmployees += count;
                else if (roleName.Equals("Agent", StringComparison.OrdinalIgnoreCase)) dto.TotalAgents += count;
                else if (roleName.Equals("Admin", StringComparison.OrdinalIgnoreCase)) dto.TotalAdmins += count;

                dto.RoleDistribution.Add(new RoleSliceDto
                {
                    RoleName = roleName,
                    Count = count
                });
            }

            if (dto.TotalUsers > 0)
            {
                foreach (RoleSliceDto slice in dto.RoleDistribution)
                {
                    slice.Percent = (int)Math.Round((slice.Count * 100.0) / dto.TotalUsers);
                }
            }
        }

        private static void LoadRegistrationTrend(DataTable dt, DashboardViewDto dto)
        {
            if (dt == null || dt.Rows.Count == 0)
                return;

            int sum = 0;
            foreach (DataRow r in dt.Rows)
            {
                string rawDate = Convert.ToString(r["RegDate"]);
                int count = r["NewUsers"] == DBNull.Value ? 0 : Convert.ToInt32(r["NewUsers"]);
                sum += count;

                DateTime parsed;
                string label = DateTime.TryParseExact(rawDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out parsed)
                    ? parsed.ToString("dd MMM")
                    : rawDate;

                dto.RegistrationTrend.Add(new TrendPointDto
                {
                    Label = label,
                    NewUsers = count
                });
            }

            dto.NewUsersLast30Days = sum;
        }

        private static void LoadProjectSummary(DashboardViewDto dto)
        {
            try
            {
                AddProject proj = new AddProject
                {
                    CheckDelete = 0,
                    CheckActive = (int)clsData.BooleanValue.Both,
                    ProjectName = string.Empty,
                    ProjectType = 0,
                    ProjectStatus = 0,
                    Skip = 0,
                    Take = 200
                };

                dto.TotalProjects = Convert.ToInt32(proj.TotalDataCount(proj));
                DataTable dt = proj.GetList();
                if (dt == null || dt.Rows.Count == 0)
                    return;

                bool hasIsActive = dt.Columns.Contains("IsActive");
                bool hasStatus = dt.Columns.Contains("ProjectStatus");
                bool hasBudget = dt.Columns.Contains("EstimatedBudget");
                bool hasLocation = dt.Columns.Contains("Location");
                bool hasImage = dt.Columns.Contains("SiteImage");

                foreach (DataRow r in dt.Rows)
                {
                    bool isActive = !hasIsActive || (r["IsActive"] != DBNull.Value && Convert.ToBoolean(r["IsActive"]));
                    int statusVal = hasStatus && r["ProjectStatus"] != DBNull.Value ? Convert.ToInt32(r["ProjectStatus"]) : 0;
                    string statusText = Enum.GetName(typeof(AddProject.ProjectStatuses), statusVal)?.Replace("_", " ") ?? "Active";
                    decimal budget = hasBudget && r["EstimatedBudget"] != DBNull.Value ? Convert.ToDecimal(r["EstimatedBudget"]) : 0m;

                    if (isActive) dto.ActiveProjects++;
                    if (statusVal == (int)AddProject.ProjectStatuses.Completed) dto.CompletedProjects++;
                    dto.TotalProjectBudget += budget;

                    if (dto.LiveProjects.Count < 4)
                    {
                        string rawImg = hasImage && r["SiteImage"] != DBNull.Value ? Convert.ToString(r["SiteImage"]).Trim() : string.Empty;
                        dto.LiveProjects.Add(new ProjectMilestoneDto
                        {
                            Id = Convert.ToInt64(r["Id"]),
                            ProjectName = Convert.ToString(r["ProjectName"]) ?? "Untitled Project",
                            Location = hasLocation && r["Location"] != DBNull.Value ? Convert.ToString(r["Location"]) : string.Empty,
                            StatusText = statusText,
                            ImagePath = NormalizeProjectImageUrl(rawImg),
                            ProgressPercent = EstimateProgressPercent(statusVal, statusText),
                            EstimatedBudget = budget
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "LoadProjectSummary", ex);
            }
        }

        private static string NormalizeProjectImageUrl(string rawImg)
        {
            if (string.IsNullOrWhiteSpace(rawImg))
                return string.Empty;

            if (rawImg.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                rawImg.StartsWith("https://", StringComparison.OrdinalIgnoreCase) ||
                rawImg.StartsWith("/"))
                return rawImg;

            if (rawImg.Contains(":"))
                return string.Empty;

            return "/Admin/Images/ProjectImage/" + rawImg.TrimStart('/');
        }

        // Estimates progress from status until a dedicated ProgressPercent column is added to the table.
        private static int EstimateProgressPercent(int statusVal, string statusText)
        {
            if (statusVal == (int)AddProject.ProjectStatuses.Completed) return 100;
            if (statusVal == (int)AddProject.ProjectStatuses.On_Hold) return 35;

            string text = (statusText ?? string.Empty).ToLowerInvariant();
            if (text.Contains("finish") || text.Contains("review") || text.Contains("handover")) return 88;
            if (text.Contains("plan") || text.Contains("upcom") || text.Contains("pend") || text.Contains("new")) return 18;
            return 62;
        }

        private static string GetInitials(string name)
        {
            string[] parts = (name ?? string.Empty)
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Take(2)
                .ToArray();

            if (parts.Length == 0) return "U";
            if (parts.Length == 1) return parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpperInvariant();
            return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpperInvariant();
        }
    }
}